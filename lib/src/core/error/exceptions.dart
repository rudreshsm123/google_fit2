import 'package:equatable/equatable.dart';

/// Base class for all application exceptions
abstract class AppException implements Exception {
  final String message;
  final StackTrace? stackTrace;

  const AppException(this.message, [this.stackTrace]);

  @override
  String toString() => 'AppException: $message';
}

/// Thrown when there's an error with the server
class ServerException extends AppException with EquatableMixin {
  final int? statusCode;
  
  const ServerException(String message, {this.statusCode, StackTrace? stackTrace}) 
      : super(message, stackTrace);

  @override
  List<Object?> get props => [message, statusCode, stackTrace];
}

/// Thrown when there's an error with the local cache
class CacheException extends AppException with EquatableMixin {
  const CacheException(super.message, [super.stackTrace]);

  @override
  List<Object?> get props => [message, stackTrace];
}

/// Thrown when there's a network connectivity issue
class NetworkException extends AppException with EquatableMixin {
  const NetworkException(super.message, [super.stackTrace]);

  @override
  List<Object?> get props => [message, stackTrace];
}

/// Thrown when there's an authentication error
class AuthenticationException extends AppException with EquatableMixin {
  const AuthenticationException(super.message, [super.stackTrace]);

  @override
  List<Object?> get props => [message, stackTrace];
}

/// Thrown when there's a permission error
class PermissionException extends AppException with EquatableMixin {
  const PermissionException(super.message, [super.stackTrace]);

  @override
  List<Object?> get props => [message, stackTrace];
}

/// Thrown when there's a validation error
class ValidationException extends AppException with EquatableMixin {
  final Map<String, dynamic> errors;

  const ValidationException(
    String message, {
    this.errors = const {},
    StackTrace? stackTrace,
  }) : super(message, stackTrace);

  @override
  List<Object?> get props => [message, errors, stackTrace];
}

/// Thrown when a requested resource is not found
class NotFoundException extends AppException with EquatableMixin {
  const NotFoundException(super.message, [super.stackTrace]);

  @override
  List<Object?> get props => [message, stackTrace];
}

/// Thrown when a request times out
class TimeoutException extends AppException with EquatableMixin {
  const TimeoutException(super.message, [super.stackTrace]);

  @override
  List<Object?> get props => [message, stackTrace];
}
