import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../assessments/assessment_models.dart';
import '../assessments/assessment_storage.dart';
import '../config/env.dart';
import 'api_errors.dart';
import 'profession.dart';
import 'profession_cache.dart';

/// Repository that talks to the local Node backend.
///
///  GET  {base}/api/professions          → swipe-deck list (generated only)
///  GET  {base}/api/professions/:slug    → full record (generated only)
///  POST {base}/api/interests            → matched professions for free text
///
/// Every public method funnels its HTTP call through [_run], which:
///   * applies a request timeout, and
///   * translates the raw transport exception (Socket / Timeout / Format /
///     Http) into the appropriate [ApiError] subclass — so UI code only ever
///     has to render typed errors via `ErrorView`.
class ProfessionRepository {
  ProfessionRepository._();
  static final ProfessionRepository instance = ProfessionRepository._();

  /// Default timeout for ordinary GETs. The match-interests endpoint runs an
  /// LLM and uses its own longer timeout (see [matchInterests]).
  ///
  /// Set generously because the Fly.io machine hosting the backend can scale
  /// to zero between sessions; cold-starting the container after ~10 min of
  /// inactivity routinely costs 15–25 s before the first byte arrives. A
  /// 30 s ceiling absorbs that without making genuinely-dead requests feel
  /// hopeless to the user.
  static const Duration _defaultTimeout = Duration(seconds: 30);

  String get _base => Env.apiBaseUrl;

  /// Returns the (lightly populated) profession list.
  ///
  /// When `shuffled` is true and the user has completed the RIASEC quiz,
  /// the list is biased toward their interest profile via a softmax-style
  /// weighted shuffle: high-fit professions surface first, but lower-fit
  /// ones still appear (so the deck stays exploratory, not deterministic).
  /// Without a stored RIASEC result, behaviour degrades to a plain shuffle.
  ///
  /// Offline behaviour: a successful response is mirrored into
  /// [ProfessionCache]; when the network leg throws a transport error
  /// (network / timeout / server) and the cache is fresh-enough, we silently
  /// degrade to the cached list instead of bubbling the error to the UI.
  /// Pass `forceRefresh: true` to bypass the cache fallback (used by
  /// pull-to-refresh affordances that *want* to show the error).
  Future<List<Profession>> listProfessions({
    bool shuffled = true,
    bool forceRefresh = false,
  }) {
    return _run(() async {
      try {
        final uri = Uri.parse('$_base/api/professions');
        final resp = await http.get(uri).timeout(_defaultTimeout);
        _ensureOk(resp);
        final body = jsonDecode(resp.body) as Map<String, dynamic>;
        final list = (body['professions'] as List)
            .map((e) => Profession.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        // Mirror to disk before any client-side reordering so the cache
        // always reflects the canonical server order.
        unawaited(ProfessionCache.instance.writeList(list));
        return _maybeShuffle(list, shuffled: shuffled);
      } on Object catch (e) {
        // Transport-level failures fall through to the cache when allowed.
        // Anything that's already an ApiError (e.g. a 4xx) is rethrown so
        // _run() can map it to the right typed error — we don't want to
        // mask a legitimate 404 with stale data.
        if (forceRefresh) rethrow;
        if (!_isTransportFailure(e)) rethrow;
        final cached = ProfessionCache.instance.readList();
        final fetchedAt = ProfessionCache.instance.listFetchedAt();
        if (cached == null || cached.isEmpty || fetchedAt == null) rethrow;
        if (DateTime.now().difference(fetchedAt) > ProfessionCache.maxStaleness) {
          rethrow;
        }
        // Degrade silently — UI gets a fresh-enough deck, no error banner.
        return _maybeShuffle(List<Profession>.from(cached), shuffled: shuffled);
      }
    });
  }

  /// Applies the RIASEC-weighted shuffle when requested. Pulled out of the
  /// network closure so the cache-fallback path can reuse it.
  List<Profession> _maybeShuffle(
    List<Profession> list, {
    required bool shuffled,
  }) {
    if (!shuffled) return list;
    final riasec = _riasecScores();
    if (riasec == null || riasec.isEmpty) {
      list.shuffle();
      return list;
    }
    // Weighted shuffle: each profession gets a Gumbel-perturbed key based on
    // its RIASEC fit score; sorting by that key produces a random draw
    // without replacement weighted by fit. (Efraimidis-Spirakis style.)
    final rand = math.Random();
    list.sort((a, b) {
      final wa = a.riasecScore(riasec);
      final wb = b.riasecScore(riasec);
      final ka = (wa + 1) * -math.log(rand.nextDouble() + 1e-9);
      final kb = (wb + 1) * -math.log(rand.nextDouble() + 1e-9);
      return kb.compareTo(ka);
    });
    return list;
  }

  /// True when [e] is the kind of error that should trip the offline
  /// fallback. We deliberately exclude 4xx (BadRequest / NotFound) and
  /// ParseError because cached data wouldn't help with those.
  ///
  /// Note: this runs inside the `op` closure of [_run], i.e. before raw
  /// exceptions are translated to [ApiError], so we match the underlying
  /// types directly. The typed-ApiError checks are kept for safety in case
  /// a future caller layers another `_run` on top.
  bool _isTransportFailure(Object e) {
    if (e is NetworkError || e is TimeoutError || e is ServerError) return true;
    if (e is SocketException) return true;
    if (e is TimeoutException) return true;
    if (e is http.ClientException) return true;
    if (e is _StatusException && e.statusCode >= 500 && e.statusCode < 600) {
      return true;
    }
    return false;
  }

  /// Reads the cached RIASEC scores from local storage. Returns null when
  /// the user has not yet completed the interest profile.
  Map<String, int>? _riasecScores() {
    final raw = AssessmentStorage.instance.peek(AssessmentKind.riasec);
    final scores = raw?['scores'];
    if (scores is! Map) return null;
    final out = <String, int>{};
    for (final e in scores.entries) {
      final v = e.value;
      if (v is num) out[e.key.toString()] = v.toInt();
    }
    return out.isEmpty ? null : out;
  }

  /// Returns full profession details from the backend cache.
  ///
  /// Mirrors successful responses into [ProfessionCache] and falls back to
  /// the cached blob (when fresh-enough) on transport failures, mirroring
  /// the [listProfessions] strategy. Pass `forceRefresh: true` to bypass.
  Future<Profession> getDetails(String slug, {bool forceRefresh = false}) {
    return _run(() async {
      try {
        final uri = Uri.parse('$_base/api/professions/$slug');
        final resp = await http.get(uri).timeout(_defaultTimeout);
        _ensureOk(resp);
        final body = jsonDecode(resp.body) as Map<String, dynamic>;
        final profession = Profession.fromJson(
          Map<String, dynamic>.from(body['profession']),
        );
        unawaited(ProfessionCache.instance.writeDetail(profession));
        return profession;
      } on Object catch (e) {
        if (forceRefresh) rethrow;
        if (!_isTransportFailure(e)) rethrow;
        final cached = ProfessionCache.instance.readDetail(slug);
        if (cached == null) rethrow;
        // Detail blobs don't carry a per-row fetched-at, so we treat the
        // list-cache timestamp as a coarse proxy. If the user has never
        // synced any list, we have no reference point and bail out.
        final fetchedAt = ProfessionCache.instance.listFetchedAt();
        if (fetchedAt == null ||
            DateTime.now().difference(fetchedAt) >
                ProfessionCache.maxStaleness) {
          rethrow;
        }
        return cached;
      }
    });
  }

  /// Sends a free-text interest description and returns matched professions
  /// (each annotated with `matchReason`).
  ///
  /// Uses a longer timeout than the simple GETs because this endpoint runs
  /// an LLM matching pass on the server (typically ~10s).
  Future<List<Profession>> matchInterests(String text) {
    return _run(() async {
      final uri = Uri.parse('$_base/api/interests');
      final resp = await http
          .post(uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'interests': text}))
          .timeout(const Duration(seconds: 60));
      _ensureOk(resp);
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      return (body['matches'] as List)
          .map((e) => Profession.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    });
  }

  /// Executes [op] and translates any low-level exception into an
  /// [ApiError]. Repository callers therefore only ever see the typed
  /// hierarchy — never raw [SocketException]s or [HttpException]s.
  Future<T> _run<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on ApiError {
      rethrow;
    } on SocketException catch (e) {
      throw NetworkError(cause: e);
    } on TimeoutException catch (e) {
      throw TimeoutError(cause: e);
    } on http.ClientException catch (e) {
      // Thrown by package:http for connection refused / DNS failures /
      // socket-level errors that don't surface as a SocketException.
      throw NetworkError(cause: e);
    } on HttpException catch (e) {
      throw _mapHttpException(e);
    } on _StatusException catch (e) {
      throw _mapStatus(e.statusCode, e.message, e);
    } on FormatException catch (e) {
      throw ParseError(cause: e);
    } catch (e) {
      throw UnknownApiError(cause: e);
    }
  }

  ApiError _mapHttpException(HttpException e) {
    // dart:io's HttpException doesn't carry a status code field, so we
    // default to a generic UnknownApiError unless the message embeds one.
    return UnknownApiError(cause: e);
  }

  ApiError _mapStatus(int code, String message, Object cause) {
    if (code == 404) return NotFoundError(cause: cause);
    if (code >= 400 && code < 500) {
      return BadRequestError(statusCode: code, message: message, cause: cause);
    }
    if (code >= 500 && code < 600) {
      return ServerError(statusCode: code, cause: cause);
    }
    return UnknownApiError(cause: cause);
  }

  /// Throws if [resp] is not 2xx. The thrown [_StatusException] is caught by
  /// [_run] and translated to a typed [ApiError] (NotFound / BadRequest /
  /// Server / Unknown) based on the status code.
  void _ensureOk(http.Response resp) {
    if (resp.statusCode >= 200 && resp.statusCode < 300) return;
    String message = 'HTTP ${resp.statusCode}';
    try {
      final body = jsonDecode(resp.body);
      if (body is Map && body['error'] != null) {
        message = body['error'].toString();
      }
    } catch (_) {}
    throw _StatusException(resp.statusCode, message);
  }
}

/// Internal sentinel used to bubble a non-2xx HTTP response out of the
/// per-operation closure into [ProfessionRepository._run], where it gets
/// converted into the appropriate public [ApiError].
class _StatusException implements Exception {
  _StatusException(this.statusCode, this.message);
  final int statusCode;
  final String message;
  @override
  String toString() => 'HTTP $statusCode: $message';
}
