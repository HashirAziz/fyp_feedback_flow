class ChatMessage {
  final String sender;
  final String text;
  final DateTime timestamp;
  final bool isError;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isError = false,
  });

  Map<String, dynamic> toJson() {
    return {'sender': sender, 'message': text};
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      sender: json['sender'] ?? 'bot',
      text: json['text'] ?? '',
      timestamp: DateTime.now(),
    );
  }

  ChatMessage copyWith({
    String? sender,
    String? text,
    DateTime? timestamp,
    bool? isError,
  }) {
    return ChatMessage(
      sender: sender ?? this.sender,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isError: isError ?? this.isError,
    );
  }
}
