import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../errors/app_exception.dart';
import '../storage/token_storage.dart';
import 'api_endpoints.dart';

abstract interface class ApiRequester {
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query});
  Future<Response<dynamic>> post(String path, {Object? data});
  Future<Response<dynamic>> upload(
    String path,
    FormData data, {
    ProgressCallback? onSendProgress,
  });
  Future<Response<dynamic>> download(
    String path, {
    required String savePath,
    ProgressCallback? onReceiveProgress,
  });
  Future<Response<dynamic>> put(String path, {Object? data});
  Future<Response<dynamic>> patch(String path, {Object? data});
  Future<Response<dynamic>> delete(String path);
}

class ApiClient implements ApiRequester {
  ApiClient({required TokenStorage tokenStorage, String? baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: _withTrailingSlash(baseUrl ?? ApiConfig.baseUrl),
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 15),
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
          headers: const {'Accept': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final isPublicEndpoint =
                options.uri.path.endsWith('/${ApiEndpoints.login}') ||
                options.uri.path == ApiEndpoints.healthCheck;
            final token = isPublicEndpoint
                ? null
                : await tokenStorage.readToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          } on StorageException catch (exception) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: exception,
                message: exception.message,
              ),
            );
          }
        },
        onResponse: (response, handler) {
          _logUserManagementResponse(
            response.requestOptions,
            statusCode: response.statusCode,
            responseData: response.data,
          );
          handler.next(response);
        },
        onError: (exception, handler) {
          _logUserManagementResponse(
            exception.requestOptions,
            statusCode: exception.response?.statusCode,
            responseData: exception.response?.data,
            exceptionType:
                exception.error?.runtimeType ?? exception.runtimeType,
            exceptionMessage:
                exception.message ??
                exception.error?.toString() ??
                'No message',
          );
          handler.next(exception);
        },
      ),
    );
  }

  final Dio _dio;

  static String _withTrailingSlash(String value) {
    return value.endsWith('/') ? value : '$value/';
  }

  static void _logUserManagementResponse(
    RequestOptions requestOptions, {
    required int? statusCode,
    required Object? responseData,
    Object? exceptionType,
    String? exceptionMessage,
  }) {
    if (!kDebugMode || requestOptions.method.toUpperCase() != 'GET') {
      return;
    }

    final path = requestOptions.uri.path;
    const endpoints = {'users', 'roles', 'departments'};
    final pathSegments = requestOptions.uri.pathSegments;
    if (pathSegments.length < 2 ||
        pathSegments[pathSegments.length - 2] != 'api' ||
        !endpoints.contains(pathSegments.last)) {
      return;
    }

    final responseMap = responseData is Map ? responseData : null;
    final containsData = responseMap?.containsKey('data') ?? false;
    final dataValue = containsData ? responseMap!['data'] : null;
    final topLevelKeys = responseMap == null
        ? '<not-map>'
        : responseMap.keys.join(', ');
    final dataValueType = containsData ? dataValue.runtimeType : '<absent>';

    final diagnostic = StringBuffer(
      '[UserManagementDiagnostics] GET $path '
      'status=${statusCode ?? '<none>'} '
      'responseType=${responseData.runtimeType} '
      'topLevelKeys=[$topLevelKeys] '
      'containsData=$containsData '
      'dataValueType=$dataValueType',
    );
    if (exceptionMessage != null) {
      diagnostic
        ..write(' exceptionType=$exceptionType')
        ..write(' exceptionMessage=$exceptionMessage');
    }
    debugPrint(diagnostic.toString());
  }

  @override
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query}) {
    return _send(() => _dio.get<dynamic>(path, queryParameters: query));
  }

  @override
  Future<Response<dynamic>> post(String path, {Object? data}) {
    return _send(() => _dio.post<dynamic>(path, data: data));
  }

  @override
  Future<Response<dynamic>> upload(
    String path,
    FormData data, {
    ProgressCallback? onSendProgress,
  }) {
    return _send(
      () => _dio.post<dynamic>(
        path,
        data: data,
        options: Options(contentType: Headers.multipartFormDataContentType),
        onSendProgress: onSendProgress,
      ),
    );
  }

  @override
  Future<Response<dynamic>> download(
    String path, {
    required String savePath,
    ProgressCallback? onReceiveProgress,
  }) {
    return _send(
      () => _dio.download(
        path,
        savePath,
        options: Options(responseType: ResponseType.bytes),
        onReceiveProgress: onReceiveProgress,
      ),
    );
  }

  @override
  Future<Response<dynamic>> put(String path, {Object? data}) {
    return _send(() => _dio.put<dynamic>(path, data: data));
  }

  @override
  Future<Response<dynamic>> patch(String path, {Object? data}) {
    return _send(() => _dio.patch<dynamic>(path, data: data));
  }

  @override
  Future<Response<dynamic>> delete(String path) {
    return _send(() => _dio.delete<dynamic>(path));
  }

  Future<void> checkBackendConnectivity() async {
    final healthUri = Uri.parse(_dio.options.baseUrl)
        .replace(path: ApiEndpoints.healthCheck, query: '', fragment: '');
    final response = await _send(
      () => _dio.getUri<dynamic>(
        healthUri,
        options: Options(
          responseType: ResponseType.plain,
          headers: const {'Accept': 'text/plain'},
        ),
      ),
    );
    if (response.statusCode != 200) {
      throw ApiException(
        'The backend health check returned an unexpected status.',
        statusCode: response.statusCode,
      );
    }
  }

  Future<Response<dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (exception) {
      if (exception.error is StorageException) {
        throw exception.error! as StorageException;
      }
      throw ApiException.fromDio(exception);
    }
  }
}
