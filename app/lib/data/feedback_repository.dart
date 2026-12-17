import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../config/env.dart';
import 'api_errors.dart';

/// Posts user feedback to `${Env.apiBaseUrl}/api/feedback`.
///
/// Funnels every call through [_run] to translate raw transport errors into
/// the typed [ApiError] hierarchy — same pattern as [ProfessionRepository].
class FeedbackRepository {
  FeedbackRepository._();
  static final FeedbackRepository instance = FeedbackRepository._();

  static const Duration _timeout = Duration(seconds: 15);

  String get _base => Env.apiBaseUrl;

  /// Send the user's feedback. [kind] must be one of:
  ///   `bug` | `idea` | `career-request` | `other`.
  /// [contact] is optional; pass null/empty when the user didn't supply one.
  Future<void> send({
    required String kind,
    required String body,
    String? contact,
  }) {
    return _run(() async {
      final meta = await collectDeviceMeta();
      final payload = <String, dynamic>{
        'kind': kind,
        'body': body,
        'contact': (contact == null || contact.trim().isEmpty)
            ? null
            : contact.trim(),
        'deviceMeta': meta,
      };
      final uri = Uri.parse('$_base/api/feedback');
      final resp = await http
          .post(uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload))
          .timeout(_timeout);
      _ensureOk(resp);
    });
  }

  /// Gather a small map describing the running app + OS. Best-effort; any
  /// individual lookup that fails is silently dropped — we never block the
  /// feedback submission on metadata.
  Future<Map<String, dynamic>> collectDeviceMeta() async {
    final meta = <String, dynamic>{};
    try {
      final info = await PackageInfo.fromPlatform();
      meta['appVersion'] = info.version;
      meta['buildNumber'] = info.buildNumber;
      meta['package'] = info.packageName;
    } catch (_) {/* package_info unavailable on this platform — fine */}
    try {
      meta['os'] = Platform.operatingSystem;
      meta['osVersion'] = Platform.operatingSystemVersion;
    } catch (_) {/* not on a dart:io platform (web) — fine */}
    return meta;
  }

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
