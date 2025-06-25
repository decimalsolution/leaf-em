abstract class ChatEvent {}

class FetchChatList extends ChatEvent {}

class RefreshChatList extends ChatEvent {}

class UpdateLastMessage extends ChatEvent {
  final String appointmentId;
  final String lastMessage;
  final DateTime timestamp;

  UpdateLastMessage({
    required this.appointmentId,
    required this.lastMessage,
    required this.timestamp,
  });
}

class AddNewMessage extends ChatEvent {
  final String appointmentId;
  final String message;
  final String senderId;
  final DateTime timestamp;

  AddNewMessage({
    required this.appointmentId,
    required this.message,
    required this.senderId,
    required this.timestamp,
  });
}

class LoadChatMessages extends ChatEvent {
  final String appointmentId;
  final String senderId;
  final String receiverId;

  LoadChatMessages({
    required this.appointmentId,
    required this.senderId,
    required this.receiverId,
  });
}

class AddChatMessage extends ChatEvent {
  final String appointmentId;
  final Map<String, dynamic> message;

  AddChatMessage({required this.appointmentId, required this.message});
}

class InitializeGlobalSocketListener extends ChatEvent {
  final String currentUserId;

  InitializeGlobalSocketListener({required this.currentUserId});
}

class ReceivedSocketMessage extends ChatEvent {
  final Map<String, dynamic> messageData;

  ReceivedSocketMessage({required this.messageData});
}

class MarkMessagesAsRead extends ChatEvent {
  final String appointmentId;

  MarkMessagesAsRead({required this.appointmentId});
}

class UpdateUnreadStatus extends ChatEvent {
  final String appointmentId;
  final bool hasUnreadMessages;

  UpdateUnreadStatus({
    required this.appointmentId,
    required this.hasUnreadMessages,
  });
}

class ClearChatList extends ChatEvent {}
