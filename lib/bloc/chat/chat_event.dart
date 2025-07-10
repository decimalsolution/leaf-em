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
  final String appointmentSlotId;
  final String senderId;
  final String receiverId;

  LoadChatMessages({
    required this.appointmentId,
    required this.appointmentSlotId,
    required this.senderId,
    required this.receiverId,
  });
}

class LoadChatMessagesByReceiver extends ChatEvent {
  final String senderId;
  final String receiverId;

  LoadChatMessagesByReceiver({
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

/// Fired when a socket event notifies that a message has been deleted.
class ChatMessageDeleted extends ChatEvent {
  final String appointmentId;
  final String messageId;

  ChatMessageDeleted({required this.appointmentId, required this.messageId});
}

/// Fired when a socket event notifies that a message has been updated/edited.
class ChatMessageUpdated extends ChatEvent {
  final String appointmentId;
  final String messageId;
  final String updatedContent;

  ChatMessageUpdated({
    required this.appointmentId,
    required this.messageId,
    required this.updatedContent,
  });
}

class ArchiveChat extends ChatEvent {
  final String appointmentId;
  ArchiveChat({required this.appointmentId});
}

class UnarchiveChat extends ChatEvent {
  final String appointmentId;
  UnarchiveChat({required this.appointmentId});
}
