import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';
import 'api_failure.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorageService _storageService;

  AuthInterceptor(this._storageService);

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    if (!requiresSession(options.path)) return handler.next(options);

    try {
      final token = await _storageService.getToken();
      if (token == null ||
          token.trim().isEmpty ||
          _storageService.isTokenExpired(token)) {
        return handler.reject(DioException(
          requestOptions: options,
          error: const ApiFailure.signIn(),
        ));
      }
      options.headers['Authorization'] = 'Bearer $token';
      return handler.next(options);
    } catch (error, stackTrace) {
      return handler.reject(DioException(
        requestOptions: options,
        error: error,
        stackTrace: stackTrace,
      ));
    }
  }
}

