import '../datasources/chat_remote_datasource.dart';
import '../models/chat_message_model.dart';

class ChatRepository {
  final ChatRemoteDataSource _dataSource;

  ChatRepository(this._dataSource);

  Future<String> send(List<ChatMessageModel> messages) => _dataSource.send(messages);
}
