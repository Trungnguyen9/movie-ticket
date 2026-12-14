import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';

class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final bool isSending;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  const ChatInput({
    super.key,
    required this.controller,
    required this.isSending,
    required this.onChanged,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: CinemaColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: true,
              onChanged: onChanged,
              onSubmitted: (_) => onSend(),
              maxLines: 3,
              minLines: 1,
              textInputAction: TextInputAction.send,
              style: const TextStyle(color: CinemaColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Nhập câu hỏi...',
                hintStyle: const TextStyle(color: CinemaColors.textMuted),
                filled: true,
                fillColor: CinemaColors.surfaceElevated,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: isSending ? null : onSend,
            style: IconButton.styleFrom(
              backgroundColor: CinemaColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: CinemaColors.disabled,
            ),
            icon: isSending
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}
