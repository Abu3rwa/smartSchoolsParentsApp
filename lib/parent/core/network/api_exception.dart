class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.isSessionExpired = false,
    this.isTimeout = false,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final bool isSessionExpired;
  final bool isTimeout;

  factory ApiException.timeout() => const ApiException(
        message: 'Request timed out. Please check your connection and try again.',
        isTimeout: true,
      );

  factory ApiException.sessionExpired([String message = 'Session expired. Please sign in again.']) =>
      ApiException(
        message: message,
        statusCode: 401,
        isSessionExpired: true,
      );

  @override
  String toString() => message;
}

