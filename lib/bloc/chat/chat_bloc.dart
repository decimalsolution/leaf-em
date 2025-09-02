import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/services/chat_service.dart';
import 'package:leaf_em/services/socket_service.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatService _chatService = ChatService();
  final SocketService _socketService = SocketService();
  String? _currentUserId;
  bool _socketListenerInitialized = false;

  ChatBloc() : super(ChatInitial()) {
    on<FetchChatList>(_onFetchChatList);
    on<RefreshChatList>(_onRefreshChatList);
    on<UpdateLastMessage>(_onUpdateLastMessage);
    on<AddNewMessage>(_onAddNewMessage);
    on<LoadChatMessages>(_onLoadChatMessages);
    on<AddChatMessage>(_onAddChatMessage);
    on<InitializeGlobalSocketListener>(_onInitializeGlobalSocketListener);
    on<ReceivedSocketMessage>(_onReceivedSocketMessage);
    on<MarkMessagesAsRead>(_onMarkMessagesAsRead);
    on<UpdateUnreadStatus>(_onUpdateUnreadStatus);
    on<ClearChatList>(_onClearChatList);
    on<ChatMessageDeleted>(_onChatMessageDeleted);
    on<ChatMessageUpdated>(_onChatMessageUpdated);
    // Archive / Unarchive
    on<ArchiveChat>(_onArchiveChat);
    on<UnarchiveChat>(_onUnarchiveChat);
    on<LoadChatMessagesByReceiver>(_onLoadChatMessagesByReceiver);
    // Report message
    on<ReportMessage>(_onReportMessage);
    on<MessageReported>(_onMessageReported);
  }

  void _onInitializeGlobalSocketListener(
    InitializeGlobalSocketListener event,
    Emitter<ChatState> emit,
  ) {
    if (_socketListenerInitialized) return;

    _currentUserId = event.currentUserId;
    _socketService.connect();

    if (_socketService.socket != null) {
      _socketService.socket!.on('message', (data) {
        print('Received message: $data');
        add(ReceivedSocketMessage(messageData: data));
      });

      // Listen for message deletion events
      _socketService.socket!.on('messageDeleted', (data) {
        try {
          final appointmentId = data['appointmentId'];
          final messageId = data['messageId'] ?? data['_id'] ?? '';
          final senderId = data['senderId'];
          final messageKey = appointmentId ?? senderId;

          if (messageKey != null && messageId.isNotEmpty) {
            add(
              ChatMessageDeleted(
                appointmentId: messageKey,
                messageId: messageId,
              ),
            );
          }
        } catch (e) {
          print('Error processing messageDeleted socket event: $e');
        }
      });

      // Listen for message update (edit) events
      _socketService.socket!.on('messageUpdated', (data) {
        try {
          final appointmentId = data['appointmentId'];
          final messageId = data['messageId'] ?? data['_id'] ?? '';
          final updatedContent =
              data['updatedContent'] ?? data['message'] ?? '';
          final senderId = data['senderId'];
          final messageKey = appointmentId ?? senderId;

          if (messageKey != null && messageId.isNotEmpty) {
            add(
              ChatMessageUpdated(
                appointmentId: messageKey,
                messageId: messageId,
                updatedContent: updatedContent,
              ),
            );
          }
        } catch (e) {
          print('Error processing messageUpdated socket event: $e');
        }
      });

      // Listen for message report events
      _socketService.socket!.on('messageReported', (data) {
        try {
          final messageId = data['messageId'] ?? data['_id'] ?? '';
          if (messageId.isNotEmpty) {
            add(MessageReported(messageId: messageId));
          }
        } catch (e) {
          print('Error processing messageReported socket event: $e');
        }
      });

      _socketListenerInitialized = true;
      print('Global socket listener initialized');
    }
  }

  /// Force reinitialize socket listener (useful after hot reload)
  void forceReinitializeSocketListener(String currentUserId) {
    print('Force reinitializing chat socket listener');
    _socketListenerInitialized = false;
    _currentUserId = currentUserId;
    _socketService.forceReinitialize();

    // Wait a bit for connection to establish, then set up listener
    Future.delayed(Duration(milliseconds: 500), () {
      if (_socketService.socket != null) {
        _socketService.socket!.on('message', (data) {
          print('Received message: $data');
          add(ReceivedSocketMessage(messageData: data));
        });

        // Listen for message deletion events
        _socketService.socket!.on('messageDeleted', (data) {
          try {
            final appointmentId = data['appointmentId'];
            final messageId = data['messageId'] ?? data['_id'] ?? '';
            final senderId = data['senderId'];
            final messageKey = appointmentId ?? senderId;

            if (messageKey != null && messageId.isNotEmpty) {
              add(
                ChatMessageDeleted(
                  appointmentId: messageKey,
                  messageId: messageId,
                ),
              );
            }
          } catch (e) {
            print('Error processing messageDeleted socket event: $e');
          }
        });

        // Listen for message update (edit) events
        _socketService.socket!.on('messageUpdated', (data) {
          try {
            final appointmentId = data['appointmentId'];
            final messageId = data['messageId'] ?? data['_id'] ?? '';
            final updatedContent =
                data['updatedContent'] ?? data['message'] ?? '';
            final senderId = data['senderId'];
            final messageKey = appointmentId ?? senderId;

            if (messageKey != null && messageId.isNotEmpty) {
              add(
                ChatMessageUpdated(
                  appointmentId: messageKey,
                  messageId: messageId,
                  updatedContent: updatedContent,
                ),
              );
            }
          } catch (e) {
            print('Error processing messageUpdated socket event: $e');
          }
        });

        // Listen for message report events
        _socketService.socket!.on('messageReported', (data) {
          try {
            final messageId = data['messageId'] ?? data['_id'] ?? '';
            if (messageId.isNotEmpty) {
              add(MessageReported(messageId: messageId));
            }
          } catch (e) {
            print('Error processing messageReported socket event: $e');
          }
        });

        _socketListenerInitialized = true;
        print('Chat socket listener reinitialized');
      }
    });
  }

  void _onReceivedSocketMessage(
    ReceivedSocketMessage event,
    Emitter<ChatState> emit,
  ) {
    final data = event.messageData;
    final appointmentId = data['appointmentId'];
    final receiverId = data['receiverId'];
    final message = data['message'] ?? '';
    final timestamp = data['timestamp'];
    final senderId = data['senderId'];

    // Check if this message is for the current user
    if (receiverId == _currentUserId) {
      // Format the timestamp
      String formattedTime = '';
      if (timestamp != null) {
        try {
          final dt = DateTime.parse(timestamp).toLocal();
          final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
          final ampm = dt.hour >= 12 ? 'PM' : 'AM';
          final min = dt.minute.toString().padLeft(2, '0');
          formattedTime = '${hour == 0 ? 12 : hour}:$min $ampm';
        } catch (_) {
          formattedTime = DateTime.now().toString();
        }
      } else {
        formattedTime = DateTime.now().toString();
      }

      final messageKey = appointmentId ?? senderId;
      if (messageKey == null) return;

      final senderName =
          appointmentId != null
              ? _getSenderNameFromChatList(appointmentId, senderId)
              : 'Support';

      // Create message object
      final newMessage = {
        'id': data['id'] ?? '', // Include message ID from socket data
        'sender': senderName,
        'text': message,
        'time': formattedTime,
        'isMe': false,
        'sender_id': senderId,
        'receiver_id': receiverId,
        'created_at': timestamp ?? DateTime.now().toIso8601String(),
        'isDeleted': false,
      };

      // Add chat message to messages map
      add(AddChatMessage(appointmentId: messageKey, message: newMessage));

      if (appointmentId != null) {
        final bool chatExists =
            state is ChatLoaded &&
            (state as ChatLoaded).chatList.any(
              (c) => c['appointmentId'] == appointmentId,
            );

        // If chat already exists in chat list, update unread counter & last message
        if (chatExists) {
          add(
            AddNewMessage(
              appointmentId: appointmentId,
              message: message,
              senderId: senderId,
              timestamp: DateTime.now(),
            ),
          );
        } else {
          // Chat not present: refresh chat list to pull latest data which includes unread counts
          add(RefreshChatList());
        }
      }
    }
  }

  String _getSenderNameFromChatList(String appointmentId, String senderId) {
    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      final chat = currentState.chatList.firstWhere(
        (chat) => chat['appointmentId'] == appointmentId,
        orElse: () => {},
      );

      if (chat.isNotEmpty) {
        final chatPartner = chat['chatPartner'];
        if (chatPartner != null && chatPartner['id'] == senderId) {
          return chatPartner['firstName'] ?? 'Unknown';
        }
      }
    }
    return 'Unknown';
  }

  Future<void> _onLoadChatMessages(
    LoadChatMessages event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // Check if messages are already loaded and we don't need to force refresh
    if (!event.forceRefresh &&
        currentState.messages.containsKey(event.appointmentId)) {
      return; // Use cached messages
    }

    final result = await _chatService.fetchMessages(
      appointmentSlotId: event.appointmentSlotId,
    );

    if (result['success'] == true && result['data'] is List) {
      final List<Map<String, dynamic>> messages = [];
      for (final msg in result['data']) {
        // Determine if the message was deleted on the backend
        final bool isDeleted = (msg['deleted_at'] != null);
        final String messageContent =
            isDeleted ? 'This message was deleted' : (msg['message'] ?? '');

        messages.add({
          'id':
              msg['id'] ??
              msg['_id'] ??
              '', // Handle both 'id' and '_id' from backend
          'sender':
              msg['sender_id'] == event.senderId
                  ? 'Me'
                  : _getSenderNameFromChatList(
                    event.appointmentId,
                    msg['sender_id'],
                  ),
          'text': messageContent,
          'message':
              messageContent, // keep compatibility with models using 'message'
          'time':
              msg['created_at'] != null ? _formatTime(msg['created_at']) : '',
          'isMe': msg['sender_id'] == event.senderId,
          'sender_id': msg['sender_id'],
          'receiver_id': msg['receiver_id'],
          'created_at': msg['created_at'],
          'isDeleted': isDeleted,
        });
      }

      final updatedMessages = Map<String, List<Map<String, dynamic>>>.from(
        currentState.messages,
      );
      updatedMessages[event.appointmentId] = messages;

      emit(currentState.copyWith(messages: updatedMessages));
    }
  }

  Future<void> _onLoadChatMessagesByReceiver(
    LoadChatMessagesByReceiver event,
    Emitter<ChatState> emit,
  ) async {
    final currentState =
        state is ChatLoaded ? state as ChatLoaded : ChatLoaded(chatList: []);

    // Use receiverId as the key for storing messages.
    final messageKey = event.receiverId;

    // Check if messages are already loaded and we don't need to force refresh
    if (!event.forceRefresh && currentState.messages.containsKey(messageKey)) {
      return; // Use cached messages
    }

    final result = await _chatService.fetchMessagesByReceiver(
      receiverId: event.receiverId,
    );

    if (result['success'] == true && result['data'] is List) {
      print(result['data']);

      final List<Map<String, dynamic>> messages = [];
      for (final msg in result['data']) {
        final bool isDeleted = (msg['deleted_at'] != null);
        final String messageContent =
            isDeleted ? 'This message was deleted' : (msg['message'] ?? '');

        messages.add({
          'id': msg['id'] ?? msg['_id'] ?? '',
          'sender':
              msg['sender_id'] == event.senderId
                  ? 'Me'
                  : 'Support', // Or fetch sender name
          'text': messageContent,
          'message': messageContent,
          'time':
              msg['created_at'] != null ? _formatTime(msg['created_at']) : '',
          'isMe': msg['sender_id'] == event.senderId,
          'sender_id': msg['sender_id'],
          'receiver_id': msg['receiver_id'],
          'created_at': msg['created_at'],
          'isDeleted': isDeleted,
        });
      }

      final updatedMessages = Map<String, List<Map<String, dynamic>>>.from(
        currentState.messages,
      );
      updatedMessages[messageKey] = messages;

      emit(currentState.copyWith(messages: updatedMessages));
    } else {
      // Optionally emit an error state
      // emit(ChatError("Failed to load messages"));
    }
  }

  void _onAddChatMessage(AddChatMessage event, Emitter<ChatState> emit) {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;
    final updatedMessages = Map<String, List<Map<String, dynamic>>>.from(
      currentState.messages,
    );

    // Get existing messages or create new list
    final existingMessages = List<Map<String, dynamic>>.from(
      updatedMessages[event.appointmentId] ?? [],
    );

    // Add new message
    existingMessages.add(event.message);
    updatedMessages[event.appointmentId] = existingMessages;

    emit(currentState.copyWith(messages: updatedMessages));
  }

  String _formatTime(String isoString) {
    try {
      final dt = DateTime.parse(isoString).toLocal();
      final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      final min = dt.minute.toString().padLeft(2, '0');
      return '${hour == 0 ? 12 : hour}:$min $ampm';
    } catch (_) {
      return '';
    }
  }

  Future<void> _onFetchChatList(
    FetchChatList event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      final result = await _chatService.fetchChatList();
      if (result['success'] == true && result['data'] != null) {
        final List<dynamic> data = result['data'];
        final chatList = data.cast<Map<String, dynamic>>();

        // The chat service already processes lastMessage data properly
        // Just ensure each chat has the required fields for global context
        final processedChatList =
            chatList.map((chat) {
              // Add any missing fields for backwards compatibility
              if (!chat.containsKey('lastMessageText')) {
                chat['lastMessageText'] =
                    chat['lastMessage'] is Map
                        ? chat['lastMessage']['message'] ?? 'No message content'
                        : 'Tap to start chatting';
              }
              if (!chat.containsKey('lastMessageTime')) {
                chat['lastMessageTime'] =
                    chat['lastMessage'] is Map
                        ? chat['lastMessage']['createdAt'] ??
                            DateTime.now().toIso8601String()
                        : chat['chatContext']?['lastActivityDate'] ??
                            DateTime.now().toIso8601String();
              }
              if (!chat.containsKey('hasUnreadMessage')) {
                chat['hasUnreadMessage'] =
                    chat['lastMessage'] is Map
                        ? chat['lastMessage']['isUnread'] ?? false
                        : false;
              }

              // Ensure unreadMessageCount exists for each chat for UI badge support
              if (!chat.containsKey('unreadMessageCount')) {
                chat['unreadMessageCount'] =
                    (chat['hasUnreadMessage'] == true) ? 1 : 0;
              }

              // Align hasUnreadMessage with unreadMessageCount
              chat['hasUnreadMessage'] =
                  (int.tryParse(chat['unreadMessageCount'].toString()) ?? 0) >
                  0;

              return chat;
            }).toList();

        emit(ChatLoaded(chatList: processedChatList));
      } else {
        emit(ChatError(result['message'] ?? 'Failed to fetch chat list'));
      }
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onRefreshChatList(
    RefreshChatList event,
    Emitter<ChatState> emit,
  ) async {
    // Don't show loading for refresh, just update the data
    try {
      final result = await _chatService.fetchChatList();
      if (result['success'] == true && result['data'] != null) {
        final List<dynamic> data = result['data'];
        final chatList = data.cast<Map<String, dynamic>>();

        // The chat service already processes lastMessage data properly
        final processedChatList =
            chatList.map((chat) {
              // Add any missing fields for backwards compatibility
              if (!chat.containsKey('lastMessageText')) {
                chat['lastMessageText'] =
                    chat['lastMessage'] is Map
                        ? chat['lastMessage']['message'] ?? 'No message content'
                        : 'Tap to start chatting';
              }
              if (!chat.containsKey('lastMessageTime')) {
                chat['lastMessageTime'] =
                    chat['lastMessage'] is Map
                        ? chat['lastMessage']['createdAt'] ??
                            DateTime.now().toIso8601String()
                        : chat['chatContext']?['lastActivityDate'] ??
                            DateTime.now().toIso8601String();
              }
              if (!chat.containsKey('hasUnreadMessage')) {
                chat['hasUnreadMessage'] =
                    chat['lastMessage'] is Map
                        ? chat['lastMessage']['isUnread'] ?? false
                        : false;
              }

              // Ensure unreadMessageCount exists for each chat for UI badge support
              if (!chat.containsKey('unreadMessageCount')) {
                chat['unreadMessageCount'] =
                    (chat['hasUnreadMessage'] == true) ? 1 : 0;
              }

              // Align hasUnreadMessage with unreadMessageCount
              chat['hasUnreadMessage'] =
                  (int.tryParse(chat['unreadMessageCount'].toString()) ?? 0) >
                  0;

              return chat;
            }).toList();

        if (state is ChatLoaded) {
          final currentState = state as ChatLoaded;
          emit(currentState.copyWith(chatList: processedChatList));
        } else {
          emit(ChatLoaded(chatList: processedChatList));
        }
      }
    } catch (e) {
      // Silent fail for refresh, don't emit error state
      print('Error refreshing chat list: $e');
    }
  }

  void _onUpdateLastMessage(UpdateLastMessage event, Emitter<ChatState> emit) {
    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      final updatedChatList =
          currentState.chatList.map((chat) {
            if (chat['appointmentId'] == event.appointmentId) {
              // Update both the legacy lastMessage format and new structure
              final newLastMessage = {
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
                'message': event.lastMessage,
                'senderId': chat['currentUser']['id'],
                'receiverId': chat['chatPartner']['id'],
                'isRead': false,
                'createdAt': event.timestamp.toIso8601String(),
                'sender': chat['currentUser'],
                'isSentByCurrentUser': true,
                'isUnread': false,
              };

              return {
                ...chat,
                'lastMessage': newLastMessage,
                'lastMessageData': newLastMessage,
                'lastMessageText': event.lastMessage,
                'lastMessageTime': event.timestamp.toIso8601String(),
                'hasUnreadMessage': false,
                'unreadMessageCount': 0,
                'lastMessageSender': chat['currentUser'],
                'chatContext': {
                  ...chat['chatContext'],
                  'lastActivityDate': event.timestamp.toIso8601String(),
                  'hasMessages': true,
                },
              };
            }
            return chat;
          }).toList();

      // Sort chats by last activity time (most recent first)
      updatedChatList.sort((a, b) {
        final timeA =
            DateTime.tryParse(a['lastMessageTime'] ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final timeB =
            DateTime.tryParse(b['lastMessageTime'] ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return timeB.compareTo(timeA);
      });

      emit(currentState.copyWith(chatList: updatedChatList));
    }
  }

  void _onAddNewMessage(AddNewMessage event, Emitter<ChatState> emit) {
    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      final updatedChatList =
          currentState.chatList.map((chat) {
            if (chat['appointmentId'] == event.appointmentId) {
              // Create new message object with full structure
              final newLastMessage = {
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
                'message': event.message,
                'senderId': event.senderId,
                'receiverId':
                    event.senderId == chat['currentUser']['id']
                        ? chat['chatPartner']['id']
                        : chat['currentUser']['id'],
                'isRead': false,
                'createdAt': event.timestamp.toIso8601String(),
                'sender':
                    event.senderId == chat['currentUser']['id']
                        ? chat['currentUser']
                        : chat['chatPartner'],
                'isSentByCurrentUser':
                    event.senderId == chat['currentUser']['id'],
                'isUnread': event.senderId != chat['currentUser']['id'],
              };

              // Update unread message count
              final bool isIncoming =
                  event.senderId != chat['currentUser']['id'];
              final int currentUnreadCount =
                  int.tryParse(chat['unreadMessageCount']?.toString() ?? '0') ??
                  0;
              final int updatedUnreadCount =
                  isIncoming ? currentUnreadCount + 1 : currentUnreadCount;

              return {
                ...chat,
                'lastMessage': newLastMessage,
                'lastMessageData': newLastMessage,
                'lastMessageText': event.message,
                'lastMessageTime': event.timestamp.toIso8601String(),
                'hasUnreadMessage': updatedUnreadCount > 0,
                'unreadMessageCount': updatedUnreadCount,
                'lastMessageSender': newLastMessage['sender'],
                'chatContext': {
                  ...chat['chatContext'],
                  'lastActivityDate': event.timestamp.toIso8601String(),
                  'hasMessages': true,
                },
              };
            }
            return chat;
          }).toList();

      // Sort chats by last activity time (most recent first)
      updatedChatList.sort((a, b) {
        final timeA =
            DateTime.tryParse(a['lastMessageTime'] ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final timeB =
            DateTime.tryParse(b['lastMessageTime'] ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return timeB.compareTo(timeA);
      });

      emit(currentState.copyWith(chatList: updatedChatList));
    }
  }

  void _onMarkMessagesAsRead(
    MarkMessagesAsRead event,
    Emitter<ChatState> emit,
  ) {
    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      final updatedChatList =
          currentState.chatList.map((chat) {
            if (chat['appointmentId'] == event.appointmentId) {
              // Mark all messages as read for this chat
              final updatedLastMessage =
                  chat['lastMessageData'] != null
                      ? {
                        ...chat['lastMessageData'],
                        'isRead': true,
                        'isUnread': false,
                      }
                      : null;

              return {
                ...chat,
                'lastMessage': updatedLastMessage,
                'lastMessageData': updatedLastMessage,
                'hasUnreadMessage': false,
                'unreadMessageCount': 0,
              };
            }
            return chat;
          }).toList();

      emit(currentState.copyWith(chatList: updatedChatList));
    }
  }

  void _onUpdateUnreadStatus(
    UpdateUnreadStatus event,
    Emitter<ChatState> emit,
  ) {
    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      final updatedChatList =
          currentState.chatList.map((chat) {
            if (chat['appointmentId'] == event.appointmentId) {
              return {...chat, 'hasUnreadMessage': event.hasUnreadMessages};
            }
            return chat;
          }).toList();

      emit(currentState.copyWith(chatList: updatedChatList));
    }
  }

  void _onClearChatList(ClearChatList event, Emitter<ChatState> emit) {
    // Reset state to initial so UI can rebuild accordingly
    emit(ChatInitial());

    // Ensure any existing socket connection is closed
    _socketService.disconnect();

    // Allow socket listener to be re-initialized after clearing chats (e.g. when switching roles)
    _socketListenerInitialized = false;
    _currentUserId = null;
  }

  void _onChatMessageDeleted(
    ChatMessageDeleted event,
    Emitter<ChatState> emit,
  ) {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // Clone current messages map
    final updatedMessages = Map<String, List<Map<String, dynamic>>>.from(
      currentState.messages,
    );

    final messagesForAppointment = List<Map<String, dynamic>>.from(
      updatedMessages[event.appointmentId] ?? [],
    );

    // Find message by id
    final int index = messagesForAppointment.indexWhere((m) {
      final id = m['id'] ?? m['_id'] ?? '';
      return id.toString() == event.messageId.toString();
    });

    if (index != -1) {
      // Check if this was the last message (most recent)
      final isLastMessage = index == messagesForAppointment.length - 1;

      // Replace content with placeholder text indicating deletion
      final updatedMsg = {
        ...messagesForAppointment[index],
        'text': 'This message was deleted',
        'message': 'This message was deleted',
        'isDeleted': true,
      };
      messagesForAppointment[index] = updatedMsg;

      updatedMessages[event.appointmentId] = messagesForAppointment;

      // Update chat list - always update if this affects the last message display
      List<Map<String, dynamic>> updatedChatList = currentState.chatList;

      updatedChatList =
          currentState.chatList.map((chat) {
            if (chat['appointmentId'] == event.appointmentId) {
              // Find the last message to display in the chat list
              String lastMessageText = 'Tap to start chatting';
              Map<String, dynamic>? updatedLastMessage =
                  chat['lastMessageData'];

              if (messagesForAppointment.isNotEmpty) {
                // Get the actual last message (which might be the deleted one we just updated)
                final lastMessage = messagesForAppointment.last;
                lastMessageText =
                    lastMessage['text'] ??
                    lastMessage['message'] ??
                    'This message was deleted';

                updatedLastMessage =
                    chat['lastMessageData'] != null
                        ? {
                          ...chat['lastMessageData'],
                          'message': lastMessageText,
                        }
                        : null;
              }

              return {
                ...chat,
                'lastMessage': updatedLastMessage,
                'lastMessageData': updatedLastMessage,
                'lastMessageText': lastMessageText,
              };
            }
            return chat;
          }).toList();

      emit(
        currentState.copyWith(
          messages: updatedMessages,
          chatList: updatedChatList,
        ),
      );
    }
  }

  void _onChatMessageUpdated(
    ChatMessageUpdated event,
    Emitter<ChatState> emit,
  ) {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // Clone current messages map
    final updatedMessages = Map<String, List<Map<String, dynamic>>>.from(
      currentState.messages,
    );

    final messagesForAppointment = List<Map<String, dynamic>>.from(
      updatedMessages[event.appointmentId] ?? [],
    );

    // Find message by id
    final int index = messagesForAppointment.indexWhere((m) {
      final id = m['id'] ?? m['_id'] ?? '';
      return id.toString() == event.messageId.toString();
    });

    if (index != -1) {
      // Check if this was the last message (most recent)
      final isLastMessage = index == messagesForAppointment.length - 1;

      final updatedMsg = {
        ...messagesForAppointment[index],
        'text': event.updatedContent,
        'message': event.updatedContent,
        'isDeleted': false,
      };

      messagesForAppointment[index] = updatedMsg;
      updatedMessages[event.appointmentId] = messagesForAppointment;

      // Update chat list - always update if this affects the last message display
      List<Map<String, dynamic>> updatedChatList = currentState.chatList;

      updatedChatList =
          currentState.chatList.map((chat) {
            if (chat['appointmentId'] == event.appointmentId) {
              // Find the last message to display in the chat list
              String lastMessageText = 'Tap to start chatting';
              Map<String, dynamic>? updatedLastMessage =
                  chat['lastMessageData'];

              if (messagesForAppointment.isNotEmpty) {
                // Get the actual last message (which might be the updated one)
                final lastMessage = messagesForAppointment.last;
                lastMessageText =
                    lastMessage['text'] ??
                    lastMessage['message'] ??
                    event.updatedContent;

                updatedLastMessage =
                    chat['lastMessageData'] != null
                        ? {
                          ...chat['lastMessageData'],
                          'message': lastMessageText,
                        }
                        : null;
              }

              return {
                ...chat,
                'lastMessage': updatedLastMessage,
                'lastMessageData': updatedLastMessage,
                'lastMessageText': lastMessageText,
              };
            }
            return chat;
          }).toList();

      emit(
        currentState.copyWith(
          messages: updatedMessages,
          chatList: updatedChatList,
        ),
      );
    }
  }

  // Moves a chat from the active list to the archived list.
  void _onArchiveChat(ArchiveChat event, Emitter<ChatState> emit) {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // Make mutable copies
    final List<Map<String, dynamic>> active = List<Map<String, dynamic>>.from(
      currentState.chatList,
    );
    final List<Map<String, dynamic>> archived = List<Map<String, dynamic>>.from(
      currentState.archivedChats,
    );

    // Locate chat by appointmentId
    final int index = active.indexWhere(
      (c) => c['appointmentId'] == event.appointmentId,
    );

    if (index == -1) return; // nothing to archive

    // Remove from active and prepend to archived (most recent first)
    final chat = active.removeAt(index);
    archived.insert(0, chat);

    emit(currentState.copyWith(chatList: active, archivedChats: archived));
  }

  // Moves a chat from the archived list back to the active list.
  void _onUnarchiveChat(UnarchiveChat event, Emitter<ChatState> emit) {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    final List<Map<String, dynamic>> active = List<Map<String, dynamic>>.from(
      currentState.chatList,
    );
    final List<Map<String, dynamic>> archived = List<Map<String, dynamic>>.from(
      currentState.archivedChats,
    );

    final int index = archived.indexWhere(
      (c) => c['appointmentId'] == event.appointmentId,
    );

    if (index == -1) return; // nothing to unarchive

    final chat = archived.removeAt(index);
    // Prepend back to active list and resort by last activity time.
    active.insert(0, chat);

    // Ensure list is still sorted.
    active.sort((a, b) {
      final timeA =
          DateTime.tryParse(a['lastMessageTime'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final timeB =
          DateTime.tryParse(b['lastMessageTime'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return timeB.compareTo(timeA);
    });

    emit(currentState.copyWith(chatList: active, archivedChats: archived));
  }

  void _onReportMessage(ReportMessage event, Emitter<ChatState> emit) {
    // Emit socket event for reporting message
    if (_socketService.socket != null) {
      _socketService.socket!.emit('reportMessage', {
        'messageId': event.messageId,
      });
    }

    // Update local state immediately for better UX
    add(MessageReported(messageId: event.messageId));
  }

  void _onMessageReported(MessageReported event, Emitter<ChatState> emit) {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // Update all instances of this message in any chat
    final updatedMessages = Map<String, List<Map<String, dynamic>>>.from(
      currentState.messages,
    );

    // Update the message in all chats where it appears
    for (final key in updatedMessages.keys) {
      final messages = updatedMessages[key]!;
      final index = messages.indexWhere((m) {
        final id = m['id'] ?? m['_id'] ?? '';
        return id.toString() == event.messageId.toString();
      });

      if (index != -1) {
        final updatedMsg = {
          ...messages[index],
          'reportedAt': DateTime.now().toIso8601String(),
        };

        messages[index] = updatedMsg;
        updatedMessages[key] = messages;
      }
    }

    emit(currentState.copyWith(messages: updatedMessages));
  }
}
