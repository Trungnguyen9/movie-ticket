import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

class LoginResponseData {
  final String token;
  final int userId;
  final String role;

  const LoginResponseData({
    required this.token,
    required this.userId,
    required this.role,
  });
}

class AuthRemoteDataSource {
  final DioClient _client;

  AuthRemoteDataSource(this._client);

  String _extractErrorMessage(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    if (data is String && data.isNotEmpty) {
      return data;
    }
    return fallback;
  }

  Future<LoginResponseData> login(String email, String password) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 && response.data is Map) {
        final token = response.data['token'] as String?;
        final userId = (response.data['userId'] as num?)?.toInt();
        final role = response.data['role'] as String? ?? 'USER';
        if (token != null && token.isNotEmpty && userId != null) {
          return LoginResponseData(token: token, userId: userId, role: role);
        }
      }
      throw Exception('Đăng nhập không thành công, vui lòng kiểm tra lại');
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(
          e, 'Không thể kết nối máy chủ hoặc sai thông tin đăng nhập'));
    }
  }

  Future<String> signup(
      String name, String email, String password, String phone) async {
    try {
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
        if (response.data is Map && response.data['message'] != null) {
          return response.data['message'].toString();
        }
        return response.data?.toString() ??
            'Đăng ký thành công! Vui lòng kiểm tra email xác thực.';
      }
      throw Exception('Đăng ký thất bại: ${response.data}');
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e, 'Đăng ký thất bại'));
    }
  }

  Future<String> forgotPassword(String email) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.forgotPassword,
        data: {'email': email},
      );

      if (response.statusCode == 200) {
        return response.data?.toString() ?? 'Đã gửi mã xác nhận OTP qua email';
      }
      throw Exception('Không tìm thấy tài khoản với email này');
    } on DioException catch (e) {
      throw Exception(
          _extractErrorMessage(e, 'Không tìm thấy tài khoản với email này'));
    }
  }

  Future<String> resetPassword(
      String email, String otp, String newPassword) async {
    try {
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
    } on DioException catch (e) {
      throw Exception(
          _extractErrorMessage(e, 'Mã OTP không hợp lệ hoặc đã hết hạn'));
    }
  }
}
