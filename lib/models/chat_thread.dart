import 'package:leaf_em/models/user.dart';
import 'chat_message.dart';

class ChatThread {
  final String appointmentId;
  final String? appointmentSlotId;
  final User chatPartner;
  final User currentUser;
  final String status; // appointment status
  final DateTime lastActivityDate;
  final ChatMessage? lastMessage;
  final bool canChat;
  final int unreadMessageCount;

  const ChatThread({
    required this.appointmentId,
    this.appointmentSlotId,
    required this.chatPartner,
    required this.currentUser,
    required this.status,
    required this.lastActivityDate,
    required this.canChat,
    this.lastMessage,
    this.unreadMessageCount = 0,
  });

  bool get hasUnreadMessage => unreadMessageCount > 0;

  factory ChatThread.fromJson(
    Map<String, dynamic> json, {
    required User currentUser,
  }) {
    // Parse last message (if any)
    final lastMsgJson = json['lastMessage'] ?? json['lastMessageData'];
    ChatMessage? lastMsg;
    if (lastMsgJson != null) {
      lastMsg = ChatMessage.fromJson(
        lastMsgJson,
        currentUserId: currentUser.id,
      );
    }

    final chatPartnerJson = json['chatPartner'] ?? {};
    final user = User(
      id: chatPartnerJson['id'] ?? '',
      firstName: chatPartnerJson['firstName'],
      lastName: chatPartnerJson['lastName'],
      profileImageId: null,
      password: '',
      role: chatPartnerJson['role'] ?? 'plant_parent',
      status: 'active',
      isActive: true,
      isVerified: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isOnboarded: true,
      tosAccepted: true,
      isCheckerStatus: false,
      currentStep: 'completed',
    );

    return ChatThread(
      appointmentId: json['appointmentId'] ?? '',
      appointmentSlotId: json['appointmentSlotId'],
      chatPartner: user,
      currentUser: currentUser,
      status: json['appointment']?['status'] ?? 'unknown',
      lastActivityDate:
          DateTime.tryParse(json['chatContext']?['lastActivityDate'] ?? '') ??
          DateTime.now(),
      canChat: json['chatContext']?['canChat'] ?? false,
      lastMessage: lastMsg,
      unreadMessageCount:
          json['unreadMessageCount'] ??
          (lastMsg != null && (lastMsg.isUnread) ? 1 : 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appointmentId': appointmentId,
      'appointmentSlotId': appointmentSlotId,
      'chatPartner': chatPartner,
      'currentUser': currentUser,
      'status': status,
      'lastActivityDate': lastActivityDate.toIso8601String(),
      'canChat': canChat,
      'lastMessageData': lastMessage?.toJson(),
      'unreadMessageCount': unreadMessageCount,
    };
  }
}
