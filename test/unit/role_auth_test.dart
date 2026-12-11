import 'package:flutter_test/flutter_test.dart';
import 'package:movie_ticket_flutter/core/constants/api_constants.dart';
import 'package:movie_ticket_flutter/core/network/dio_client.dart';
import 'package:movie_ticket_flutter/core/storage/secure_storage_service.dart';
import 'package:movie_ticket_flutter/core/utils/role_utils.dart';
import 'package:movie_ticket_flutter/data/datasources/auth_remote_datasource.dart';
import 'package:movie_ticket_flutter/data/repositories/auth_repository.dart';
import 'package:movie_ticket_flutter/features/auth/providers/auth_provider.dart';

class _FakeStorage extends SecureStorageService {
  String? _token;
  int? _userId;
  String? _email;
  String? _role;
  String? _baseUrl;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<String?> getToken() async => _token;

  @override
  Future<void> saveUserId(int userId) async => _userId = userId;

  @override
  Future<int?> getUserId() async => _userId;

  @override
  Future<void> saveUserEmail(String email) async => _email = email;

  @override
  Future<String?> getUserEmail() async => _email;

  @override
  Future<void> saveUserRole(String role) async => _role = role;

  @override
  Future<String?> getUserRole() async => _role;

  @override
  Future<void> saveBaseUrl(String url) async => _baseUrl = url;

  @override
  Future<String?> getBaseUrl() async => _baseUrl;

  @override
  Future<void> clearAll() async {
    _token = null;
    _userId = null;
    _email = null;
    _role = null;
  }
}

class _FakeAuthRemoteDataSource extends AuthRemoteDataSource {
  final Map<String, LoginResponseData> users;

  _FakeAuthRemoteDataSource(super.client, this.users);

  @override
  Future<LoginResponseData> login(String email, String password) async {
    final data = users[email];
    if (data == null) throw Exception('Invalid credentials');
    return data;
  }
}

void main() {
  group('RoleUtils Tests', () {
    test('normalizes ADMIN, ROLE_ADMIN, USER, ROLE_USER', () {
      expect(RoleUtils.normalize('ADMIN'), 'ADMIN');
      expect(RoleUtils.normalize('ROLE_ADMIN'), 'ADMIN');
      expect(RoleUtils.normalize('  role_admin '), 'ADMIN');
      expect(RoleUtils.normalize('USER'), 'USER');
      expect(RoleUtils.normalize('ROLE_USER'), 'USER');
      expect(RoleUtils.isAdmin('ROLE_ADMIN'), isTrue);
      expect(RoleUtils.isAdmin('ADMIN'), isTrue);
      expect(RoleUtils.isAdmin('USER'), isFalse);
    });

    test('missing or unknown role never grants admin privileges', () {
      expect(RoleUtils.normalize(null), '');
      expect(RoleUtils.normalize(''), '');
      expect(RoleUtils.normalize('SUPERUSER'), '');
      expect(RoleUtils.isAdmin(null), isFalse);
      expect(RoleUtils.isAdmin(''), isFalse);
      expect(RoleUtils.isAdmin('GUEST'), isFalse);
    });
  });

  group('AuthNotifier Role & Session Tests', () {
    late _FakeStorage storage;
    late AuthRepository repo;

    setUp(() {
      storage = _FakeStorage();
      final client = DioClient(storage);
      final remote = _FakeAuthRemoteDataSource(client, {
        'admin@test.com': const LoginResponseData(
          token: 'jwt-admin',
          userId: 1,
          role: 'ADMIN',
        ),
        'user@test.com': const LoginResponseData(
          token: 'jwt-user',
          userId: 2,
          role: 'USER',
        ),
        'unknown@test.com': const LoginResponseData(
          token: 'jwt-unknown',
          userId: 3,
          role: 'MODERATOR',
        ),
      });
      repo = AuthRepository(remote, storage);
    });

    test('Login with ADMIN sets isAdmin=true and stores role', () async {
      final notifier = AuthNotifier(repo);
      final ok = await notifier.login('admin@test.com', 'pass');
      expect(ok, isTrue);
      expect(notifier.state.isAuthenticated, isTrue);
      expect(notifier.state.isAdmin, isTrue);
      expect(notifier.state.role, 'ADMIN');
      expect(await storage.getUserRole(), 'ADMIN');
    });

    test('Logout from ADMIN preserves baseUrl and clears auth session',
        () async {
      await storage.saveBaseUrl('http://192.168.1.50:8080');
      final notifier = AuthNotifier(repo);
      await notifier.login('admin@test.com', 'pass');
      expect(notifier.state.isAdmin, isTrue);

      await notifier.logout();
      expect(notifier.state.isAuthenticated, isFalse);
      expect(notifier.state.isAdmin, isFalse);
      expect(notifier.state.role, isNull);
      expect(await storage.getToken(), isNull);
      expect(await storage.getUserRole(), isNull);
      expect(await storage.getBaseUrl(), 'http://192.168.1.50:8080');

      await notifier.login('user@test.com', 'pass');
      expect(notifier.state.isAuthenticated, isTrue);
      expect(notifier.state.isAdmin, isFalse);
      expect(notifier.state.isUser, isTrue);
      expect(notifier.state.role, 'USER');
    });

    test('Restart application restores saved ADMIN role', () async {
      await storage.saveToken('jwt-admin');
      await storage.saveUserRole('ROLE_ADMIN');

      final notifier = AuthNotifier(repo);
      await notifier.checkAuthStatus();

      expect(notifier.state.isInitialized, isTrue);
      expect(notifier.state.isAuthenticated, isTrue);
      expect(notifier.state.isAdmin, isTrue);
      expect(notifier.state.role, 'ADMIN');
    });

    test('Unknown role receives no Admin privileges', () async {
      final notifier = AuthNotifier(repo);
      await notifier.login('unknown@test.com', 'pass');

      expect(notifier.state.isAuthenticated, isTrue);
      expect(notifier.state.isAdmin, isFalse);
      expect(notifier.state.role, '');
    });
  });

  group('ApiConstants WebSocket URL Tests', () {
    test('wsUrl converts http and https baseUrl to SockJS websocket endpoint',
        () {
      ApiConstants.baseUrl = 'http://10.0.2.2:8080';
      expect(ApiConstants.wsUrl, 'ws://10.0.2.2:8080/ws/websocket');
      ApiConstants.baseUrl = 'https://cinema.example.com/';
      expect(ApiConstants.wsUrl, 'wss://cinema.example.com/ws/websocket');
      ApiConstants.baseUrl = ApiConstants.defaultBaseUrl;
    });
  });
}

