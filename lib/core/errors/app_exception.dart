import 'package:dio/dio.dart';

class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiException extends AppException {
  const ApiException(
    super.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  factory ApiException.fromDio(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final body = exception.response?.data;
    final responseMessage = body is Map ? body['message']?.toString() : null;
    final fieldErrors = _readFieldErrors(body);

    if (statusCode == 422) {
      final validationMessages = fieldErrors.values.expand((messages) => messages);
      final validationMessage = validationMessages.isEmpty ? null : validationMessages.first;
      return ApiException(
        validationMessage ?? responseMessage ?? 'Please check the information you entered.',
        statusCode: statusCode,
        fieldErrors: fieldErrors,
      );
    }

    final message = switch (statusCode) {
      401 => responseMessage ?? 'Your session has expired. Please sign in again.',
      403 => responseMessage ?? 'You do not have permission to perform this action.',
      404 => responseMessage ?? 'The requested resource could not be found.',
      429 => responseMessage ?? 'Too many attempts. Please wait a moment and try again.',
      500 => responseMessage ?? 'The server encountered an error. Please try again later.',
      _ => _connectionMessage(exception) ?? responseMessage ?? 'The request could not be completed.',
    };

    return ApiException(message, statusCode: statusCode, fieldErrors: fieldErrors);
  }

  static String? _connectionMessage(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'The request timed out. Check your connection and try again.',
      DioExceptionType.connectionError =>
        'Could not connect to the server. Check the API URL and your connection.',
      _ => null,
    };
  }

  static Map<String, List<String>> _readFieldErrors(Object? body) {
    if (body is! Map || body['errors'] is! Map) {
      return const {};
    }

    final errors = <String, List<String>>{};
    (body['errors'] as Map).forEach((key, value) {
      if (value is List) {
        errors[key.toString()] = value.map((message) => message.toString()).toList();
      } else if (value != null) {
        errors[key.toString()] = [value.toString()];
      }
    });
    return errors;
  }
}

class StorageException extends AppException {
  const StorageException(super.message);
}
