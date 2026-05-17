/// Base exception class for the app
abstract class AppException implements Exception {
  final String message;
  final String? code;

  AppException({
    required this.message,
    this.code,
  });

  @override
  String toString() => message;
}

/// Authentication-related exceptions
class AuthException extends AppException {
  AuthException({
    required super.message,
    super.code,
  });
}

/// Network-related exceptions
class NetworkException extends AppException {
  NetworkException({
    required super.message,
    super.code,
  });
}

/// Validation exceptions
class ValidationException extends AppException {
  ValidationException({
    required super.message,
    super.code,
  });
}

/// Firestore-related exceptions
class FirestoreException extends AppException {
  FirestoreException({
    required super.message,
    super.code,
  });
}

/// Generic app exceptions
class AppError extends AppException {
  AppError({
    required super.message,
    super.code,
  });
}
