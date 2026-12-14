import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_failure.dart';
import '../../auth/providers/auth_provider.dart';
import '../datasources/chat_remote_datasource.dart';
import '../models/chat_message_model.dart';
import '../repositories/chat_repository.dart';

class ChatState {
  final bool isOpen;
  final bool isSending;
  final List<ChatMessageModel> messages;
  final String draft;
  final String? error;
  final String? retryText;

  const ChatState({
    this.isOpen = false,
    this.isSending = false,
    this.messages = const [],
    this.draft = '',
    this.error,
    this.retryText,
  });

  ChatState copyWith({
    bool? isOpen,
    bool? isSending,
    List<ChatMessageModel>? messages,
    String? draft,
    String? error,
    bool clearError = false,
    String? retryText,
    bool clearRetry = false,
  }) {
    return ChatState(
      isOpen: isOpen ?? this.isOpen,
      isSending: isSending ?? this.isSending,
      messages: messages ?? this.messages,
      draft: draft ?? this.draft,
      error: clearError ? null : (error ?? this.error),
      retryText: clearRetry ? null : (retryText ?? this.retryText),
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ChatRepository _repository;

  ChatNotifier(this._repository) : super(const ChatState(messages: []));

  void open() => state = state.copyWith(isOpen: true);
  void close() => state = state.copyWith(isOpen: false);
  void setDraft(String value) => state = state.copyWith(draft: value);

  void clearConversation() {
    state = const ChatState(isOpen: true);
  }

  Future<void> send([String? text]) async {
    if (state.isSending) return;

    final content = (text ?? state.draft).trim();
    if (content.isEmpty) return;

    final userMessage = ChatMessageModel(role: 'user', content: content, timestamp: DateTime.now());
    state = state.copyWith(
      isSending: true,
      draft: '',
      messages: [...state.messages, userMessage],
      clearError: true,
      clearRetry: true,
    );

    try {
      final reply = await _repository.send(state.messages);
      state = state.copyWith(
        isSending: false,
        messages: [...state.messages, ChatMessageModel(role: 'assistant', content: reply, timestamp: DateTime.now())],
      );
    } catch (error) {
      final failure = ApiFailure.from(
        error,
        fallback: 'Không thể gửi tin nhắn. Vui lòng thử lại.',
      );
      state = state.copyWith(
        isSending: false,
        error: failure.message,
        retryText: content,
      );
    }
  }

  Future<void> retry() async {
    final text = state.retryText;
    if (text == null || text.isEmpty) return;
    await send(text);
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final client = ref.watch(dioClientProvider);
  return ChatRepository(ChatRemoteDataSource(client));
});

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref.watch(chatRepositoryProvider));
});
