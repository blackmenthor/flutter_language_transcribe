class ConversationMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? audioPath;

  ConversationMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.audioPath,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'audioPath': audioPath,
    };
  }

  static ConversationMessage fromJson(Map<String, dynamic> json) {
    return ConversationMessage(
      id: json['id'],
      text: json['text'],
      isUser: json['isUser'],
      timestamp: DateTime.parse(json['timestamp']),
      audioPath: json['audioPath'],
    );
  }
}

class ConversationSession {
  final String id;
  final String languageCode;
  final List<ConversationMessage> messages;
  final DateTime startTime;
  DateTime? endTime;

  ConversationSession({
    required this.id,
    required this.languageCode,
    required this.messages,
    required this.startTime,
    this.endTime,
  });

  void addMessage(ConversationMessage message) {
    messages.add(message);
  }

  void endSession() {
    endTime = DateTime.now();
  }

  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'languageCode': languageCode,
      'messages': messages.map((m) => m.toJson()).toList(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }

  static ConversationSession fromJson(Map<String, dynamic> json) {
    return ConversationSession(
      id: json['id'],
      languageCode: json['languageCode'],
      messages: (json['messages'] as List)
          .map((m) => ConversationMessage.fromJson(m))
          .toList(),
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    );
  }
}