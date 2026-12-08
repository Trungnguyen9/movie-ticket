import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:movie_ticket_flutter/core/network/dio_client.dart';
import 'package:movie_ticket_flutter/core/storage/secure_storage_service.dart';
import 'package:movie_ticket_flutter/data/datasources/seat_realtime_data_source.dart';

class _TokenStorage extends SecureStorageService {
  @override
  Future<String?> getToken() async => 'test-token';
}

void main() {
  test('subscribes over SockJS and accepts updates for the selected showtime',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final update = Completer<void>();
    final handshake = Completer<List<String?>>();

    server.listen((request) async {
      handshake.complete([
        request.uri.path,
        request.headers.value(HttpHeaders.authorizationHeader),
      ]);
      final socket = await WebSocketTransformer.upgrade(request);
      socket.add('o');
      socket.listen((message) {
        final frame = (jsonDecode(message as String) as List).single as String;
        void send(String data) => socket.add('a${jsonEncode([data])}');

        if (frame.startsWith('CONNECT')) {
          send('CONNECTED\nversion:1.2\nheart-beat:0,0\n\n\u0000');
        } else if (frame.startsWith('SUBSCRIBE') &&
            frame.contains('destination:/topic/seats67')) {
          final subscription = RegExp(r'^id:(.+)$', multiLine: true)
              .firstMatch(frame)!
              .group(1);
          for (final showtimeId in [68, 67]) {
            send('MESSAGE\nsubscription:$subscription\nmessage-id:$showtimeId\n'
                'destination:/topic/seats67\ncontent-type:application/json\n\n'
                '{"seatId":141,"showtimeId":$showtimeId,"state":1,"userId":31}\u0000');
          }
        }
      });
    });

    final client = DioClient(_TokenStorage());
    addTearDown(client.dio.close);
    client.dio.options.baseUrl = 'http://127.0.0.1:${server.port}/api/';
    var updates = 0;
    final connection = await SeatRealtimeDataSource(client).connect(67, () {
      updates++;
      if (updates == 2) update.complete();
    });
    addTearDown(connection!.deactivate);
    connection.activate();

    final [path, authorization] =
        await handshake.future.timeout(const Duration(seconds: 3));
    expect(path, matches(r'^/api/ws/\d{3}/[^/]+/websocket$'));
    expect(authorization, 'Bearer test-token');
    await update.future.timeout(const Duration(seconds: 3));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(updates, 2); // One initial sync and one matching event.
  });
}
