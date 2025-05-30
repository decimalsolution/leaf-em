import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';

class ChatService {
  final Dio _dio = Dio();
  final AuthStorage _storage = AuthStorage();

  /// Sends a message to the /chat endpoint
  Future<Map<String, dynamic>> sendMessage({
    required String receiverId,
    required String message,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.post(
        '$apiBaseUrl/chats',
        data: {'receiver_id': receiverId, 'message': message},
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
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

  /// Fetches existing messages between sender and receiver from the /chat/messages endpoint
  Future<Map<String, dynamic>> fetchMessages({
    required String senderId,
    required String receiverId,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/chats',
        queryParameters: {'sender_id': senderId, 'receiver_id': receiverId},
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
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
}
