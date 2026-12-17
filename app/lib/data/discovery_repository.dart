import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/env.dart';
import 'api_errors.dart';
import 'profession.dart';

/// Repository for the Discovery feature (search + category browsing).
///
/// Mirrors the typed-error pattern in [ProfessionRepository]: every public
/// method funnels its HTTP call through [_run], which translates raw
/// transport exceptions into the [ApiError] hierarchy so screens only ever
/// render typed errors via `ErrorView`.
///
///   GET {base}/api/professions/search/q?q=`<text>`&category=`<optional>`
///   GET {base}/api/professions/categories/list
class DiscoveryRepository {
  DiscoveryRepository._();
  static final DiscoveryRepository instance = DiscoveryRepository._();

  // Generous ceiling so a Fly.io cold-start (15-25 s) doesn't make the first
  // search/category fetch of a session feel like it failed.
  static const Duration _timeout = Duration(seconds: 30);

  String get _base => Env.apiBaseUrl;

  /// Free-text search over name/category/short_hint/what_they_do/responsibilities.
  /// Backend handles case-insensitive matching. [category] optionally scopes
  /// the search to a single category.
  Future<List<Profession>> search({
    required String q,
    String? category,
  }) {
    return _run(() async {
      final params = <String, String>{'q': q};
      if (category != null && category.isNotEmpty) {
        params['category'] = category;
      }
      final uri = Uri.parse('$_base/api/professions/search/q')
          .replace(queryParameters: params);
      final resp = await http.get(uri).timeout(_timeout);
      _ensureOk(resp);
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      return (body['professions'] as List)
          .map((e) => Profession.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    });
  }

  /// Returns the full list of categories with profession counts, sorted by
  /// count descending (backend-controlled).
  Future<List<({String category, int count})>> categories() {
    return _run(() async {
      final uri = Uri.parse('$_base/api/professions/categories/list');
      final resp = await http.get(uri).timeout(_timeout);
      _ensureOk(resp);
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      final list = body['categories'] as List;
      return list.map<({String category, int count})>((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return (
          category: m['category']?.toString() ?? '',
          count: (m['n'] as num?)?.toInt() ?? 0,
        );
      }).where((e) => e.category.isNotEmpty).toList();
    });
  }

  /// Executes [op] and translates any low-level exception into an [ApiError].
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

class _StatusException implements Exception {
  _StatusException(this.statusCode, this.message);
  final int statusCode;
  final String message;
  @override
  String toString() => 'HTTP $statusCode: $message';
}
