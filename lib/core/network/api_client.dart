import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../errors/app_exception.dart';
import '../storage/token_storage.dart';
import 'api_endpoints.dart';

abstract interface class ApiRequester {
  Future<Response<dynamic>> get(String path);
  Future<Response<dynamic>> post(String path, {Object? data});
  Future<Response<dynamic>> put(String path, {Object? data});
  Future<Response<dynamic>> patch(String path, {Object? data});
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
      ),
    );
  }

  final Dio _dio;

  static String _withTrailingSlash(String value) {
    return value.endsWith('/') ? value : '$value/';
  }

  @override
  Future<Response<dynamic>> get(String path) {
    return _send(() => _dio.get<dynamic>(path));
  }

  @override
  Future<Response<dynamic>> post(String path, {Object? data}) {
    return _send(() => _dio.post<dynamic>(path, data: data));
  }

  @override
  Future<Response<dynamic>> put(String path, {Object? data}) {
    return _send(() => _dio.put<dynamic>(path, data: data));
  }

  @override
  Future<Response<dynamic>> patch(String path, {Object? data}) {
    return _send(() => _dio.patch<dynamic>(path, data: data));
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
