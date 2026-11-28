import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

class AuthRemoteDataSource {
  final DioClient _client;

  AuthRemoteDataSource(this._client);

  Future<String> login(String email, String password) async {
    final response = await _client.dio.post(
      ApiConstants.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final token = response.data['token'] as String?;
      if (token != null && token.isNotEmpty) {
        return token;
      }
    }
    throw Exception('Đăng nhập không thành công, vui lòng kiểm tra lại');
  }

  Future<String> signup(String name, String email, String password, String phone) async {
    final response = await _client.dio.post(
      ApiConstants.signup,
      data: {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return response.data?.toString() ?? 'Đăng ký thành công! Vui lòng kiểm tra email nhận OTP.';
    }
    throw Exception('Đăng ký thất bại: ${response.data}');
  }

  Future<String> forgotPassword(String email) async {
    final response = await _client.dio.post(
      ApiConstants.forgotPassword,
      data: {'email': email},
    );

    if (response.statusCode == 200) {
      return response.data?.toString() ?? 'Đã gửi mã xác nhận OTP qua email';
    }
    throw Exception('Không tìm thấy tài khoản với email này');
  }

  Future<String> resetPassword(String email, String otp, String newPassword) async {
    final response = await _client.dio.post(
      ApiConstants.resetPassword,
      data: {
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
      },
    );

    if (response.statusCode == 200) {
      return response.data?.toString() ?? 'Đổi mật khẩu thành công!';
    }
    throw Exception('Mã OTP không hợp lệ hoặc đã hết hạn');
  }
}
