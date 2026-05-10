sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'A network error occurred.']);
}

final class ServerException extends AppException {
  const ServerException([super.message = 'A server error occurred.']);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'A local storage error occurred.']);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized.']);
}
