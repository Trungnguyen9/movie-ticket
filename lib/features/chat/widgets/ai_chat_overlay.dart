import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../models/chat_message_model.dart';
import '../providers/chat_provider.dart';
import 'chat_input.dart';
import 'chat_message_bubble.dart';

class AiChatOverlay extends ConsumerStatefulWidget {
  const AiChatOverlay({super.key});

  @override
  ConsumerState<AiChatOverlay> createState() => _AiChatOverlayState();
}

class _AiChatOverlayState extends ConsumerState<AiChatOverlay> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  static const quickQuestions = <String>[
    'Ứng dụng đặt vé hoạt động thế nào?',
    'Làm sao để chọn ghế?',
    'Làm sao xem vé đã đặt?',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send(String? text) {
    final value = (text ?? _controller.text).trim();
    if (value.isEmpty) return;
    _controller.clear();
    ref.read(chatProvider.notifier).send(value).then((_) => _scrollToEnd());
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(chatProvider);
    if (_controller.text != chat.draft) {
      _controller.text = chat.draft;
      _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
    }

    if (chat.messages.isNotEmpty) _scrollToEnd();

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: CinemaColors.surface,
          borderRadius: CinemaRadius.lgAll,
          border: Border.all(color: CinemaColors.border),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24, offset: Offset(0, 8))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: const BoxDecoration(
                color: CinemaColors.surfaceElevated,
                border: Border(bottom: BorderSide(color: CinemaColors.border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(color: CinemaColors.primaryPale, shape: BoxShape.circle),
                    child: const Icon(Icons.smart_toy_rounded, color: CinemaColors.primary, size: 21),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cinema AI Assistant', style: TextStyle(color: CinemaColors.textPrimary, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.circle, size: 7, color: chat.isSending ? CinemaColors.warning : CinemaColors.success),
                            const SizedBox(width: 5),
                            Text(chat.isSending ? 'Đang xử lý' : 'Sẵn sàng hỗ trợ', style: const TextStyle(color: CinemaColors.textSecondary, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    label: 'Xóa cuộc trò chuyện',
                    button: true,
                    child: IconButton(
                      onPressed: chat.isSending ? null : () => ref.read(chatProvider.notifier).clearConversation(),
                      icon: const Icon(Icons.delete_outline_rounded, color: CinemaColors.textSecondary),
                    ),
                  ),
                  Semantics(
                    label: 'Thu gọn',
                    button: true,
                    child: IconButton(
                      onPressed: () => ref.read(chatProvider.notifier).close(),
                      icon: const Icon(Icons.close_rounded, color: CinemaColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                children: [
                  const ChatMessageBubble(message: ChatMessageModel(role: 'assistant', content: 'Xin chào! Mình là Cinema AI Assistant. Mình có thể hỗ trợ bạn về phim ảnh và cách sử dụng ứng dụng đặt vé.')),
                  if (chat.messages.isEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: quickQuestions.map((question) => ActionChip(
                        label: Text(question, style: const TextStyle(fontSize: 12, color: CinemaColors.textPrimary)),
                        backgroundColor: CinemaColors.surfaceElevated,
                        side: const BorderSide(color: CinemaColors.border),
                        onPressed: chat.isSending ? null : () => _send(question),
                      )).toList(),
                    ),
                  ],
                  for (final message in chat.messages) ChatMessageBubble(message: message),
                  if (chat.isSending)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: CinemaColors.surfaceElevated, borderRadius: BorderRadius.circular(14)),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: CinemaColors.primary)),
                            SizedBox(width: 8),
                            Text('AI đang suy nghĩ...', style: TextStyle(color: CinemaColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  if (chat.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: CinemaColors.errorPale, borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: CinemaColors.error, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(chat.error!, style: const TextStyle(color: CinemaColors.textPrimary, fontSize: 12))),
                            TextButton(onPressed: chat.isSending ? null : () => ref.read(chatProvider.notifier).retry(), child: const Text('Thử lại')),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            ChatInput(
              controller: _controller,
              isSending: chat.isSending,
              onChanged: (value) => ref.read(chatProvider.notifier).setDraft(value),
              onSend: () => _send(null),
            ),
          ],
        ),
      ),
    );
  }
}
