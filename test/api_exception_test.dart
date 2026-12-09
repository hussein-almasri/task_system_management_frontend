import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';

void main() {
  test('maps common API status codes to user-readable errors', () {
    for (final statusCode in [401, 403, 404, 429, 500]) {
      final requestOptions = RequestOptions(path: '/api/resource');
      final error = ApiException.fromDio(
        DioException(
          requestOptions: requestOptions,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: statusCode,
            data: {'message': 'Server message'},
          ),
        ),
      );

      expect(error.statusCode, statusCode);
      expect(error.message, 'Server message');
    }
  });

  test('uses the first Laravel validation error for status 422', () {
    final requestOptions = RequestOptions(path: '/api/login');
    final error = ApiException.fromDio(
      DioException(
        requestOptions: requestOptions,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 422,
          data: {
            'message': 'The given data was invalid.',
            'errors': {
              'email': ['The provided credentials are incorrect.'],
            },
          },
        ),
      ),
    );

    expect(error.message, 'The provided credentials are incorrect.');
    expect(error.fieldErrors['email'], [
      'The provided credentials are incorrect.',
    ]);
  });
}
