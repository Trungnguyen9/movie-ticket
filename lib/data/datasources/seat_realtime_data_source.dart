import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../../core/network/dio_client.dart';

class SeatRealtimeDataSource {
  final DioClient _client;

  SeatRealtimeDataSource(this._client);

  Future<StompClient?> connect(
    int showtimeId,
    VoidCallback onSeatsChanged,
  ) async {
    final token = await _client.storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final base = Uri.parse(_client.dio.options.baseUrl);
    final uri = base.replace(
      pathSegments: [...base.pathSegments.where((part) => part.isNotEmpty), 'ws'],
    );
    final authorization = {'Authorization': 'Bearer $token'};
    late final StompClient connection;
    connection = StompClient(
      config: StompConfig.sockJS(
        url: uri.toString(),
        stompConnectHeaders: authorization,
        webSocketConnectHeaders: authorization,
        connectionTimeout: const Duration(seconds: 10),
        onConnect: (_) {
          connection.subscribe(
            destination: '/topic/seats$showtimeId',
            callback: (frame) {
              final body = frame.body;
              if (body == null) return;
              try {
                final event = jsonDecode(body);
                if (event is Map<String, dynamic> &&
                    event['showtimeId'] == showtimeId &&
                    event['seatId'] is int &&
                    event['state'] is int) {
                  onSeatsChanged();
                }
              } on FormatException {
                // Ignore malformed events. REST remains the source of seat state.
              }
            },
          );
          onSeatsChanged();
        },
        onWebSocketError: (_) {
          if (kDebugMode) debugPrint('Không thể kết nối WebSocket sơ đồ ghế.');
        },
        onStompError: (_) {
          if (kDebugMode) debugPrint('Máy chủ từ chối phiên STOMP sơ đồ ghế.');
        },
      ),
    );
    return connection;
  }
}
