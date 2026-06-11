// Custom Exceptions
class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Server error occurred']);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Cache error occurred']);
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'No internet connection']);
}

class AuthException implements Exception {
  final String message;
  AuthException([this.message = 'Authentication error']);
}

class ValidationException implements Exception {
  final String message;
  ValidationException(this.message);
}

class InsufficientBalanceException implements Exception {
  final String message;
  InsufficientBalanceException([this.message = 'Insufficient balance']);
}

class DailyLimitException implements Exception {
  final String message;
  DailyLimitException([this.message = 'Daily limit reached']);
}

class SessionExpiredException implements Exception {
  final String message;
  SessionExpiredException([this.message = 'Session expired']);
}

class AdLoadException implements Exception {
  final String message;
  AdLoadException([this.message = 'Failed to load ad']);
}