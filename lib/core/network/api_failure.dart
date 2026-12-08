import 'package:dio/dio.dart';

bool requiresSession(String path) =>
    !path.startsWith('/auth/') && !path.startsWith('/public/');

class ApiFailure implements Exception {
  final String message;
  final bool requiresLogin;

  const ApiFailure(this.message) : requiresLogin = false;

  const ApiFailure.signIn()
      : message = 'Vui lòng đăng nhập để tiếp tục.',
        requiresLogin = true;

  factory ApiFailure.from(
    Object error, {
    String fallback = 'Không thể tải dữ liệu. Vui lòng thử lại.',
  }) {
    if (error is ApiFailure) return error;
    if (error is DioException) {
      final cause = error.error;
      if (cause is ApiFailure) return cause;
      final status = error.response?.statusCode;
      if (status == 401 && requiresSession(error.requestOptions.path)) {
        return const ApiFailure.signIn();
      }
      if (status == 403) {
        return const ApiFailure('Bạn không có quyền thực hiện thao tác này.');
      }
      if (status == null && error.type != DioExceptionType.cancel) {
        return const ApiFailure('Không thể kết nối. Vui lòng thử lại.');
      }
    }
    return ApiFailure(fallback);
  }
}
