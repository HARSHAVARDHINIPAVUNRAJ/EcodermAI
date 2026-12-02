enum MessageType { text, image, error, suggestion }

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final MessageType messageType;
  final String? imageUrl;
  final List<String>? suggestions;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.messageType = MessageType.text,
    this.imageUrl,
    this.suggestions,
  });
}
