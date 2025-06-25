abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<Map<String, dynamic>> chatList;
  final List<Map<String, dynamic>> archivedChats;
  final Map<String, List<Map<String, dynamic>>>
  messages; // appointmentId -> messages

  ChatLoaded({
    required this.chatList,
    this.archivedChats = const [],
    this.messages = const {},
  });

  ChatLoaded copyWith({
    List<Map<String, dynamic>>? chatList,
    List<Map<String, dynamic>>? archivedChats,
    Map<String, List<Map<String, dynamic>>>? messages,
  }) {
    return ChatLoaded(
      chatList: chatList ?? this.chatList,
      archivedChats: archivedChats ?? this.archivedChats,
      messages: messages ?? this.messages,
    );
  }
}

class ChatError extends ChatState {
  final String message;
  ChatError(this.message);
}
