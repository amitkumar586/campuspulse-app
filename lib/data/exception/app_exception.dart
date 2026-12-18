class AppException implements Exception {
  AppException([this.message, this.prefix]);

  final String? message;
  final String? prefix;

  /// Text that is safe to show to the user.
  String get displayMessage {
    final text = message;
    if (text != null && text.trim().isNotEmpty) return text;
    return prefix ?? 'Something went wrong';
  }

  @override
  String toString() => displayMessage;
}

class NoInternetException extends AppException {
  NoInternetException([String? message])
      : super(message, 'No internet connection. Check that the server is reachable.');
}

class RequestTimeoutException extends AppException {
  RequestTimeoutException([String? message])
      : super(message, 'The server took too long to respond. Please try again.');
}

/// The server answered with a non-2xx status.
class ApiException extends AppException {
  ApiException(
    String? message, {
    required this.statusCode,
    this.errors = const {},
  }) : super(message, 'Request failed ($statusCode)');

  final int statusCode;

  /// Field-level validation messages ({"email": "Enter a valid email address"}).
  final Map<String, String> errors;

  @override
  String get displayMessage {
    if (errors.isNotEmpty) return errors.values.join('\n');
    return super.displayMessage;
  }
}

/// 401: bad credentials, or the session could not be refreshed.
class UnauthorizedException extends ApiException {
  UnauthorizedException(super.message, {super.errors}) : super(statusCode: 401);
}
