import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

class DioClient {
  late final Dio dio;
  final SecureStorageService storageService;

  DioClient(this.storageService) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        responseType: ResponseType.json,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(AuthInterceptor(storageService));
  }

  Future<void> updateBaseUrl(String newBaseUrl) async {
    ApiConstants.baseUrl = newBaseUrl;
    dio.options.baseUrl = newBaseUrl;
    await storageService.saveBaseUrl(newBaseUrl);
  }
}

