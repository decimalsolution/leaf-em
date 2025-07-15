import 'package:dio/dio.dart';
import 'package:leaf_em/models/notification.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class NotificationService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  /// Fetches all notifications from the /notifications endpoint
  Future<Map<String, dynamic>> fetchNotifications({
    int? limit,
    int? offset,
    bool? onlyUnread,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      // Build query parameters
      Map<String, dynamic> queryParams = {};
      if (limit != null) queryParams['limit'] = limit;
      if (offset != null) queryParams['offset'] = offset;
      if (onlyUnread != null) queryParams['only_unread'] = onlyUnread;

      final response = await _dio.get(
        '$apiBaseUrl/notifications/my-notifications',
        queryParameters: queryParams,
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        final List<AppNotification> notifications =
            data
                .map(
                  (notificationJson) =>
                      AppNotification.fromJson(notificationJson),
                )
                .toList();

        return {
          'success': true,
          'data': notifications,
          'message':
              response.data['message'] ?? 'Notifications fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to fetch notifications',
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

  /// Marks a notification as read
  Future<Map<String, dynamic>> markAsRead(String notificationId) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.patch(
        '$apiBaseUrl/notifications/$notificationId/mark-read',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Notification marked as read',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to mark notification as read',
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

  /// Marks all notifications as read
  Future<Map<String, dynamic>> markAllAsRead() async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.patch(
        '$apiBaseUrl/notifications/mark-all-read',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              response.data['message'] ?? 'All notifications marked as read',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ??
              'Failed to mark all notifications as read',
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

  /// Deletes a notification
  Future<Map<String, dynamic>> deleteNotification(String notificationId) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.delete(
        '$apiBaseUrl/notifications/$notificationId',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              response.data['message'] ?? 'Notification deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to delete notification',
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

  /// Gets the count of unread notifications
  Future<Map<String, dynamic>> getUnreadCount() async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.get(
        '$apiBaseUrl/notifications/unread-count',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? 0,
          'message':
              response.data['message'] ?? 'Unread count fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch unread count',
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
