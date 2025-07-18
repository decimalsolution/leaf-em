import 'package:flutter/material.dart';

class AppNotification {
  final String id;
  final String subject;
  final String message;
  final String type;
  final String? typeId;
  final String? senderId;
  final String? receiverId;
  final DateTime dateTime;
  final bool isRead;
  final String notificationPath;
  final Map<String, dynamic>? data;

  AppNotification({
    required this.id,
    required this.subject,
    required this.message,
    required this.type,
    this.typeId,
    this.senderId,
    this.receiverId,
    required this.dateTime,
    required this.isRead,
    required this.notificationPath,
    this.data,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id']?.toString() ?? '',
      subject: json['subject'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      typeId: json['type_id']?.toString(),
      senderId: json['sender_id']?.toString(),
      receiverId: json['receiver_id']?.toString(),
      dateTime:
          DateTime.tryParse(json['date_time'] ?? '')?.toLocal() ??
          DateTime.now(),
      isRead: json['is_read'] ?? false,
      data: json['data'] is Map<String, dynamic> ? json['data'] : null,
      notificationPath: json['notification_path'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject': subject,
      'message': message,
      'type': type,
      'type_id': typeId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'date_time': dateTime.toIso8601String(),
      'is_read': isRead,
      'data': data,
      'notification_path': notificationPath,
    };
  }

  AppNotification copyWith({
    String? id,
    String? subject,
    String? message,
    String? type,
    String? typeId,
    String? senderId,
    String? receiverId,
    DateTime? dateTime,
    bool? isRead,
    Map<String, dynamic>? data,
    String? notificationPath,
  }) {
    return AppNotification(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      message: message ?? this.message,
      type: type ?? this.type,
      typeId: typeId ?? this.typeId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      dateTime: dateTime ?? this.dateTime,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
      notificationPath: notificationPath ?? this.notificationPath,
    );
  }

  /// Get the appropriate icon based on notification type
  IconData get icon {
    switch (type.toLowerCase()) {
      case 'booking':
      case 'appointment':
        return Icons.event;
      case 'chat':
      case 'message':
        return Icons.chat;
      case 'payment':
        return Icons.payment;
      case 'review':
        return Icons.star;
      case 'system':
        return Icons.notifications;
      case 'profile':
        return Icons.person;
      default:
        return Icons.notifications;
    }
  }

  /// Get the appropriate color based on notification type
  Color get iconColor {
    switch (type.toLowerCase()) {
      case 'booking':
      case 'appointment':
        return Colors.blue;
      case 'chat':
      case 'message':
        return Colors.green;
      case 'payment':
        return Colors.amber;
      case 'review':
        return Colors.orange;
      case 'system':
        return Colors.purple;
      case 'profile':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  /// Get formatted time string
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      // Today
      final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
      final ampm = dateTime.hour >= 12 ? 'PM' : 'AM';
      final min = dateTime.minute.toString().padLeft(2, '0');
      return '${hour == 0 ? 12 : hour}:$min $ampm';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week
      return '${difference.inDays} days ago';
    } else {
      // Older
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  /// Check if notification is from today
  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  /// Check if notification is from yesterday
  bool get isYesterday {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    return dateTime.year == yesterday.year &&
        dateTime.month == yesterday.month &&
        dateTime.day == yesterday.day;
  }
}
