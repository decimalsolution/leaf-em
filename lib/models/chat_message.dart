// Adding new file for ChatMessage model
import 'package:leaf_em/utils/content_filter.dart';

class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String receiverId;
  final DateTime createdAt;
  final bool isSentByCurrentUser;
  final bool isUnread;
  final bool isDeleted;
  final DateTime? reportedAt; // When the message was reported
  final String? reportReason; // Optional reason for reporting

  ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.receiverId,
    required this.createdAt,
    required this.isSentByCurrentUser,
    this.isUnread = false,
    this.isDeleted = false,
    this.reportedAt,
    this.reportReason,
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
      createdAt:
          _parseDateTime(json['createdAt'] ?? json['created_at']).toLocal(),
      isSentByCurrentUser:
          (json['senderId'] ?? json['sender_id']) == currentUserId,
      isUnread: json['isUnread'] ?? json['is_unread'] ?? false,
      isDeleted: json['isDeleted'] ?? (json['deleted_at'] != null),
      reportedAt:
          json['reportedAt'] != null || json['reported_at'] != null
              ? _parseDateTime(
                json['reportedAt'] ?? json['reported_at'],
              ).toLocal()
              : null,
      reportReason: json['reportReason'] ?? json['report_reason'],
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
      'isDeleted': isDeleted,
      'reportedAt': reportedAt?.toIso8601String(),
      'reportReason': reportReason,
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

  // Lazily computed & cached filtered text for performant UI rebuilding.
  late final String _censoredText = ContentFilter.filter(text);

  String get censoredText => _censoredText;

  // Helper to check if message is reported
  bool get isReported => reportedAt != null;
}
