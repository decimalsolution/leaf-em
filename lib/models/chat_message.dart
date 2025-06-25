// Adding new file for ChatMessage model
class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String receiverId;
  final DateTime createdAt;
  final bool isSentByCurrentUser;
  final bool isUnread;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.receiverId,
    required this.createdAt,
    required this.isSentByCurrentUser,
    this.isUnread = false,
  });

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    required String currentUserId,
  }) {
    return ChatMessage(
      id: (json['id'] ?? '').toString(),
      text: json['message'] ?? json['text'] ?? '',
      senderId: json['senderId'] ?? json['sender_id'] ?? '',
      receiverId: json['receiverId'] ?? json['receiver_id'] ?? '',
      createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
      isSentByCurrentUser:
          (json['senderId'] ?? json['sender_id']) == currentUserId,
      isUnread: json['isUnread'] ?? json['is_unread'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': text,
      'senderId': senderId,
      'receiverId': receiverId,
      'createdAt': createdAt.toIso8601String(),
      'isUnread': isUnread,
    };
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  String get formattedTime {
    final hour = createdAt.hour > 12 ? createdAt.hour - 12 : createdAt.hour;
    final ampm = createdAt.hour >= 12 ? 'PM' : 'AM';
    final min = createdAt.minute.toString().padLeft(2, '0');
    return '${hour == 0 ? 12 : hour}:$min $ampm';
  }

  bool get isMe => isSentByCurrentUser;
}
