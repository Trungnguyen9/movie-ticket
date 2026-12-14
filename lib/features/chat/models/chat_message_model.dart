class ChatMessageModel {
  final String role;
  final String content;
  final DateTime? timestamp;

  const ChatMessageModel({
    required this.role,
    required this.content,
    this.timestamp,
  });

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}
