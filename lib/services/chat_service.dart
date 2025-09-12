import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class ChatService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  /// Sends a message to the /chat endpoint
  Future<Map<String, dynamic>> sendMessage({
    required String receiverId,
    required String message,
    String? messageId, // Optional message ID parameter
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final Map<String, dynamic> requestData = {
        'receiver_id': receiverId,
        'message': message,
      };

      // Include message ID if provided
      if (messageId != null) {
        requestData['id'] = messageId;
      }

      final response = await _dio.post(
        '$apiBaseUrl/chats',
        data: requestData,
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Message sent',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to send message',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  /// Fetches existing messages for a chat.

  Future<Map<String, dynamic>> fetchMessages({
    required String appointmentSlotId,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    // Validate parameters
    if (appointmentSlotId == null) {
      return {
        'success': false,
        'message': 'Missing parameters to fetch messages',
      };
    }

    final String endpoint = '$apiBaseUrl/chats/$appointmentSlotId';

    try {
      final response = await _dio.get(
        endpoint,
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Messages fetched',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch messages',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  /// Fetches messages for a chat with a specific user (for admin/support).
  Future<Map<String, dynamic>> fetchMessagesByReceiver({
    required String receiverId,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    if (receiverId.isEmpty) {
      return {
        'success': false,
        'message': 'Missing receiver ID to fetch messages',
      };
    }

    final String endpoint = '$apiBaseUrl/chats/admin/$receiverId';

    try {
      final response = await _dio.get(
        endpoint,
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Messages fetched',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch messages',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  /// Fetches the chat list from the /chats/chat-list endpoint
  Future<Map<String, dynamic>> fetchChatList() async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/chats/chat-list',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        print(data);

        // Process chat list to ensure proper last message handling
        if (data is List) {
          final processedData = _processChatListData(
            data.cast<Map<String, dynamic>>(),
          );
          return {
            'success': true,
            'data': processedData,
            'message': response.data['message'] ?? 'Chat list fetched',
          };
        }

        return {
          'success': true,
          'data': data,
          'message': response.data['message'] ?? 'Chat list fetched',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch chat list',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  /// Processes chat list data to ensure proper last message handling
  List<Map<String, dynamic>> _processChatListData(
    List<Map<String, dynamic>> chatList,
  ) {
    for (var chat in chatList) {
      try {
        // Extract lastMessage data if it exists
        final lastMessage = chat['lastMessage'];
        final chatContext = chat['chatContext'];

        if (lastMessage != null && lastMessage is Map<String, dynamic>) {
          // Store the complete lastMessage object in global context
          chat['lastMessageData'] = {
            'id': lastMessage['id'],
            'message': lastMessage['message'],
            'senderId': lastMessage['senderId'],
            'receiverId': lastMessage['receiverId'],
            'isRead': lastMessage['isRead'] ?? false,
            'createdAt': lastMessage['createdAt'],
            'sender': lastMessage['sender'],
            'isSentByCurrentUser': lastMessage['isSentByCurrentUser'] ?? false,
            'isUnread': lastMessage['isUnread'] ?? true,
          };

          // Set simplified fields for UI display
          chat['lastMessageText'] =
              lastMessage['message'] ?? 'No message content';
          chat['lastMessageTime'] =
              lastMessage['createdAt'] ??
              chatContext?['lastActivityDate'] ??
              DateTime.now().toIso8601String();
          chat['hasUnreadMessage'] = lastMessage['isUnread'] ?? false;
          chat['lastMessageSender'] = lastMessage['sender'];

          // Determine unread messages count (if provided by API) or derive from lastMessage
          int unreadCount = 0;
          if (chat.containsKey('unreadMessageCount')) {
            unreadCount =
                int.tryParse(chat['unreadMessageCount'].toString()) ?? 0;
          } else if (chatContext != null &&
              chatContext['unreadMessageCount'] != null) {
            unreadCount =
                int.tryParse(chatContext['unreadMessageCount'].toString()) ?? 0;
          } else {
            // Fallback: if the last incoming message is unread count it as 1
            unreadCount = (lastMessage['isUnread'] ?? false) ? 1 : 0;
          }

          chat['unreadMessageCount'] = unreadCount;
          chat['hasUnreadMessage'] = unreadCount > 0;
        } else {
          // No last message available
          chat['lastMessageData'] = null;
          chat['lastMessageText'] =
              chatContext?['canChat'] == true
                  ? 'Tap to start chatting'
                  : 'Chat not available';
          chat['lastMessageTime'] =
              chatContext?['lastActivityDate'] ??
              DateTime.now().toIso8601String();
          chat['hasUnreadMessage'] = false;
          chat['unreadMessageCount'] = 0;
          chat['lastMessageSender'] = null;
        }

        // Ensure chatContext has hasMessages flag
        if (chatContext != null) {
          chat['chatContext']['hasMessages'] = lastMessage != null;
        }
      } catch (e) {
        print('Error processing chat ${chat['appointmentId']}: $e');
        // If there's an error processing this chat, set default values
        chat['lastMessageData'] = null;
        chat['lastMessageText'] = 'Tap to start chatting';
        chat['lastMessageTime'] =
            chat['chatContext']?['lastActivityDate'] ??
            DateTime.now().toIso8601String();
        chat['hasUnreadMessage'] = false;
        chat['unreadMessageCount'] = 0;
        chat['lastMessageSender'] = null;
      }
    }

    // Sort chats by last activity time (most recent first)
    chatList.sort((a, b) {
      final timeA =
          DateTime.tryParse(a['lastMessageTime'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final timeB =
          DateTime.tryParse(b['lastMessageTime'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return timeB.compareTo(timeA);
    });

    return chatList;
  }
}
