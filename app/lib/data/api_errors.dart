/// Typed error hierarchy for everything the app fetches from the backend.
///
/// Repository code catches raw HTTP / SocketException and rethrows one of
/// these so UI code can render a friendly message + the right recovery
/// action (Retry / Open settings / Try again later).
///
/// The Agent that builds error UI consumes [ApiError.userMessage] and
/// [ApiError.canRetry] — never `.toString()` of the raw error.
sealed class ApiError implements Exception {
  const ApiError(this.userMessage, {this.cause});

  /// Friendly one-line message safe to show to the user.
  final String userMessage;

  /// Original underlying error (Dio/SocketException/HttpException/etc).
  /// Use for debug logging only — never display to the user.
  final Object? cause;

  /// Whether the UI should show a Retry affordance for this error.
  bool get canRetry;

  @override
  String toString() => '$runtimeType($userMessage)${cause == null ? '' : ' caused by $cause'}';
}

/// Phone is offline / DNS failure / connection refused.
class NetworkError extends ApiError {
  const NetworkError({Object? cause})
      : super(
          "You're offline. Check your connection and try again.",
          cause: cause,
        );

  @override
  bool get canRetry => true;
}

/// Request timed out (slow network / cold-start backend).
class TimeoutError extends ApiError {
  const TimeoutError({Object? cause})
      : super(
          'The server is taking a while to respond. Tap retry.',
          cause: cause,
        );

  @override
  bool get canRetry => true;
}

/// 5xx response — backend is alive but broken.
class ServerError extends ApiError {
  const ServerError({this.statusCode, Object? cause})
      : super(
          "Our servers hiccuped. We're on it — please try again in a minute.",
          cause: cause,
        );

  final int? statusCode;

  @override
  bool get canRetry => true;
}

/// 4xx response (other than 404).
class BadRequestError extends ApiError {
  const BadRequestError({this.statusCode, String? message, Object? cause})
      : super(
          message ?? "Something didn't add up with that request.",
          cause: cause,
        );

  final int? statusCode;

  @override
  bool get canRetry => false;
}

/// 404 — resource doesn't exist.
class NotFoundError extends ApiError {
  const NotFoundError({String? message, Object? cause})
      : super(
          message ?? "We couldn't find what you were looking for.",
          cause: cause,
        );

  @override
  bool get canRetry => false;
}

/// JSON decode failure or schema mismatch.
class ParseError extends ApiError {
  const ParseError({Object? cause})
      : super(
          "The app got an unexpected response. We've been notified.",
          cause: cause,
        );

  @override
  bool get canRetry => true;
}

/// Catch-all for anything that doesn't map cleanly above.
class UnknownApiError extends ApiError {
  const UnknownApiError({Object? cause})
      : super(
          'Something went wrong. Please try again.',
          cause: cause,
        );

  @override
  bool get canRetry => true;
}
