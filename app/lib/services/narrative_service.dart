// Gemini-backed AI narrative generator.
//
// Talks to the Career Browser backend's /api/narrative endpoint:
//   POST {base}/api/narrative
//   body: { "scores": <ProfileSynthesis.rawScoresForLlm>, "locale": "en" }
//   200 : { "narrative": "<~400 words>", "model": "gemini-…", "generatedAt": … }
//
// The narrative is the most expensive call in the app, so we cache the
// last successful response in [SharedPreferences] under `narrative_v1`.
// The UI shows the cached copy on subsequent visits and offers a
// "Regenerate" affordance to force a fresh request.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/env.dart';
import '../data/api_errors.dart';
import '../data/profile_synthesis.dart';

class NarrativeService {
  NarrativeService._();

  static const String _kText = 'narrative_v1';
  static const String _kGeneratedAt = 'narrative_v1_generated_at';
  static const String _kModel = 'narrative_v1_model';

  /// Gemini calls take a while — give the backend a 60s grace window.
  static const Duration _timeout = Duration(seconds: 60);

  /// Returns the most recently generated narrative, or null if none has
  /// ever been cached.
  static Future<String?> cached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString(_kText);
      if (s == null || s.trim().isEmpty) return null;
      return s;
    } catch (_) {
      return null;
    }
  }

  /// Returns the timestamp (ISO-8601) the cached narrative was generated.
  static Future<DateTime?> cachedAt() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString(_kGeneratedAt);
      if (s == null) return null;
      return DateTime.tryParse(s);
    } catch (_) {
      return null;
    }
  }

  /// Generates a fresh narrative from the current [buildSynthesis] payload
  /// and persists it. Throws an [ApiError] subclass on failure so the UI
  /// can render `ErrorView` with the typed message.
  static Future<String> generate({String locale = 'en'}) async {
    return _run(() async {
      final synthesis = buildSynthesis();
      final body = jsonEncode({
        'scores': synthesis.rawScoresForLlm,
        'locale': locale,
      });
      final uri = Uri.parse('${Env.apiBaseUrl}/api/narrative');
      final resp = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(_timeout);
      _ensureOk(resp);
      final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
      final text = (decoded['narrative'] as String?)?.trim() ?? '';
      if (text.isEmpty) {
        throw const ParseError();
      }
      final model = (decoded['model'] as String?) ?? '';
      final generatedAt = (decoded['generatedAt'] as String?) ??
          DateTime.now().toUtc().toIso8601String();

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kText, text);
        await prefs.setString(_kGeneratedAt, generatedAt);
        if (model.isNotEmpty) await prefs.setString(_kModel, model);
      } catch (_) {
        // Caching is best-effort — fall through with the in-memory text.
      }

      return text;
    });
  }

  /// Drops every cached field. Used when the user retakes assessments and
  /// wants the next visit to surface the "Generate" CTA again.
  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kText);
      await prefs.remove(_kGeneratedAt);
      await prefs.remove(_kModel);
    } catch (_) {}
  }

  // ── Error mapping (mirrors ProfessionRepository._run) ────────────────

  static Future<T> _run<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on ApiError {
      rethrow;
    } on SocketException catch (e) {
      throw NetworkError(cause: e);
    } on TimeoutException catch (e) {
      throw TimeoutError(cause: e);
    } on http.ClientException catch (e) {
      throw NetworkError(cause: e);
    } on HttpException catch (e) {
      throw UnknownApiError(cause: e);
    } on _StatusException catch (e) {
      throw _mapStatus(e.statusCode, e.message, e);
    } on FormatException catch (e) {
      throw ParseError(cause: e);
    } catch (e) {
      throw UnknownApiError(cause: e);
    }
  }

  static ApiError _mapStatus(int code, String message, Object cause) {
    if (code == 404) return NotFoundError(cause: cause);
    if (code >= 400 && code < 500) {
      return BadRequestError(statusCode: code, message: message, cause: cause);
    }
    if (code >= 500 && code < 600) {
      return ServerError(statusCode: code, cause: cause);
    }
    return UnknownApiError(cause: cause);
  }

  static void _ensureOk(http.Response resp) {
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

class _StatusException implements Exception {
  _StatusException(this.statusCode, this.message);
  final int statusCode;
  final String message;
  @override
  String toString() => 'HTTP $statusCode: $message';
}
