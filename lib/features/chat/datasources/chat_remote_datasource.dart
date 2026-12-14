import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../models/chat_message_model.dart';

class ChatRemoteDataSource {
  final DioClient _client;

  ChatRemoteDataSource(this._client);

  Future<String> send(List<ChatMessageModel> messages) async {
    final recentMessages = messages.where((message) => message.role != 'error').toList();
    final payload = recentMessages.length > 20
        ? recentMessages.sublist(recentMessages.length - 20)
        : recentMessages;

    final response = await _client.dio.post(
      ApiConstants.chat,
      data: {'messages': payload.map((message) => message.toJson()).toList()},
    );

    final reply = response.data is Map ? response.data['reply'] : null;
    if (reply is! String || reply.trim().isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        error: 'AI Provider trả về dữ liệu không hợp lệ.',
      );
    }
    return reply.trim();
  }
}
