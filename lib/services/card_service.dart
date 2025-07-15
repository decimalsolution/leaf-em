import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class CardService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  Future<Map<String, dynamic>> addCard({
    required String token,
    required String name,
    required bool isDefault,
  }) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.post(
        '$apiBaseUrl/cards',
        data: {'token': token, 'name': name, 'is_default': isDefault},
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to add card',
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

  Future<Map<String, dynamic>> fetchCards() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/cards',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch cards',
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

  Future<Map<String, dynamic>> payWithCard({
    required String cardId,
    required double amount,
    required String currency,
    required String appointmentId,
  }) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.post(
        '$apiBaseUrl/cards/pay',
        data: {
          'card_id': cardId,
          'amount': amount,
          'currency': currency,
          'appointment_id': appointmentId,
        },
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to create payment intent',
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

  Future<Map<String, dynamic>> deleteCard(String cardId) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.delete(
        '$apiBaseUrl/cards/$cardId',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        return {
          'success': true,
          'message': response.data?['message'] ?? 'Card deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to delete card',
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

  Future<Map<String, dynamic>> setCardAsDefault(String cardId) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.patch(
        '$apiBaseUrl/cards/$cardId/default',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              response.data?['message'] ?? 'Card set as default successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to set card as default',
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
