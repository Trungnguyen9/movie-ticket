import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../core/utils/role_utils.dart';
import '../../../data/datasources/auth_remote_datasource.dart';
import '../../../data/repositories/auth_repository.dart';

// Storage & Client Providers
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return DioClient(storage);
});

// Auth Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  final storage = ref.watch(secureStorageProvider);
  return AuthRepository(AuthRemoteDataSource(client), storage);
});

// Auth State
class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final bool isInitialized;
  final String? role;
  final String? error;
  final String? successMessage;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.isInitialized = false,
    this.role,
    this.error,
    this.successMessage,
  });

  bool get isAdmin => isAuthenticated && RoleUtils.isAdmin(role);
  bool get isUser => isAuthenticated && RoleUtils.isUser(role);

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    bool? isInitialized,
    String? role,
    bool clearRole = false,
    String? error,
    String? successMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isInitialized: isInitialized ?? this.isInitialized,
      role: clearRole ? null : (role ?? this.role),
      error: error,
      successMessage: successMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    final loggedIn = await _repository.isLoggedIn();
    if (!loggedIn) {
      state = const AuthState(
        isAuthenticated: false,
        isInitialized: true,
        role: null,
      );
      return;
    }

    final savedRole = await _repository.getSavedRole();
    state = AuthState(
      isAuthenticated: true,
      isInitialized: true,
      role: savedRole,
    );
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final role = await _repository.login(email, password);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        isInitialized: true,
        role: role,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiFailure.from(e, fallback: 'Không thể đăng nhập. Vui lòng kiểm tra email và mật khẩu.').message,
      );
      return false;
    }
  }

  Future<bool> signup(
      String name, String email, String password, String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final msg = await _repository.signup(name, email, password, phone);
      state = state.copyWith(isLoading: false, successMessage: msg);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiFailure.from(e, fallback: 'Không thể đăng ký. Vui lòng kiểm tra thông tin đã nhập.').message,
      );
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final msg = await _repository.forgotPassword(email);
      state = state.copyWith(isLoading: false, successMessage: msg);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiFailure.from(e, fallback: 'Không thể gửi mã xác nhận. Vui lòng thử lại.').message,
      );
      return false;
    }
  }

  Future<bool> resetPassword(
      String email, String otp, String newPassword) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final msg = await _repository.resetPassword(email, otp, newPassword);
      state = state.copyWith(isLoading: false, successMessage: msg);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ApiFailure.from(e, fallback: 'Không thể đặt lại mật khẩu. Vui lòng kiểm tra mã xác nhận.').message,
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(
      isAuthenticated: false,
      isInitialized: true,
      role: null,
    );
  }
}

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthNotifier(repo);
});
