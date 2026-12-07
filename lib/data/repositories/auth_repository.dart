import '../datasources/auth_remote_datasource.dart';
import '../../core/storage/secure_storage_service.dart';

class AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _storageService;

  AuthRepository(this._remoteDataSource, this._storageService);

  Future<String> login(String email, String password) async {
    final result = await _remoteDataSource.login(email, password);
    await _storageService.saveToken(result.token);
    await _storageService.saveUserId(result.userId);
    await _storageService.saveUserRole(result.role);
    await _storageService.saveUserEmail(email);
    return result.token;
  }

  Future<String> signup(
      String name, String email, String password, String phone) async {
    return await _remoteDataSource.signup(name, email, password, phone);
  }

  Future<String> forgotPassword(String email) async {
    return await _remoteDataSource.forgotPassword(email);
  }

  Future<String> resetPassword(
      String email, String otp, String newPassword) async {
    return await _remoteDataSource.resetPassword(email, otp, newPassword);
  }

  Future<bool> isLoggedIn() async {
    final token = await _storageService.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await _storageService.clearAll();
  }
}
