import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import 'ai_chat_overlay.dart';

class AiChatHost extends ConsumerWidget {
  final Widget child;

  const AiChatHost({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final chat = ref.watch(chatProvider);

    if (!auth.isInitialized || !auth.isUser) {
      return child;
    }

    final media = MediaQuery.of(context);
    final keyboardHeight = media.viewInsets.bottom;
    final screenWidth = media.size.width;
    final screenHeight = media.size.height;
    final overlayWidth = (screenWidth - 24).clamp(280.0, 390.0);
    final overlayHeight = (screenHeight - (keyboardHeight > 0 ? keyboardHeight : 0) - 130)
        .clamp(360.0, 520.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (chat.isOpen)
          Positioned(
            right: 12,
            bottom: keyboardHeight > 0 ? keyboardHeight + 12 : 96,
            width: overlayWidth,
            height: overlayHeight,
            child: const AiChatOverlay(),
          ),
        if (!chat.isOpen)
          Positioned(
            right: 16,
            bottom: 96,
            child: SafeArea(
              top: false,
              child: Semantics(
                label: 'Cinema AI Assistant',
                button: true,
                child: FloatingActionButton(
                  heroTag: 'cinema_ai_chat_button',
                  backgroundColor: CinemaColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 6,
                  onPressed: () => ref.read(chatProvider.notifier).open(),
                  child: const Icon(Icons.smart_toy_rounded),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
