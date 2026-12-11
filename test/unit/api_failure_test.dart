import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_ticket_flutter/core/network/api_failure.dart';
import 'package:movie_ticket_flutter/core/network/auth_interceptor.dart';
import 'package:movie_ticket_flutter/core/storage/secure_storage_service.dart';

class _TokenStorage extends SecureStorageService {
  final String? token;

  _TokenStorage(this.token);

  @override
  Future<String?> getToken() async => token;
}

void main() {
  final expiredClaims = base64Url.encode(utf8.encode('{"exp":1}'));
  for (final token in [null, 'header.$expiredClaims.signature']) {
    test('Protected request prompts login with ${token == null ? 'no token' : 'an expired token'}', () async {
      final dio = Dio()..interceptors.add(AuthInterceptor(_TokenStorage(token)));
      addTearDown(dio.close);
      var requestReachedNetwork = false;
      dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
        requestReachedNetwork = true;
        handler.resolve(Response<void>(requestOptions: options));
      }));

      await expectLater(
        dio.get<void>('/user/seat/get'),
        throwsA(isA<DioException>().having(
          (error) => ApiFailure.from(error).requiresLogin,
          'requires login',
          isTrue,
        )),
      );
      expect(requestReachedNetwork, isFalse);
      await dio.get<void>('/public/movies');
      expect(requestReachedNetwork, isTrue);
    });
  }

  test('Protected HTTP 401 prompts login and HTTP 403 reports access denied', () {
    final request = RequestOptions(path: '/user/seat/get');
    ApiFailure failure(int status) => ApiFailure.from(DioException.badResponse(
          statusCode: status,
          requestOptions: request,
          response: Response<void>(requestOptions: request, statusCode: status),
        ));

    expect(failure(401).requiresLogin, isTrue);
    expect(failure(403).requiresLogin, isFalse);
    expect(failure(403).message, 'Bạn không có quyền thực hiện thao tác này.');
  });
}
