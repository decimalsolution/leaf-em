import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class UsersService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  /// Fetches all users from the /users endpoint
  Future<Map<String, dynamic>> fetchAllUsers() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/users',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch users',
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

  Future<Map<String, dynamic>> fetchAllSitters({
    List<String>? constantDetailsIds,
    String? locationId,
  }) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      String url = '$apiBaseUrl/users/plant-sitters';

      List<String> queryParams = [];
      if (constantDetailsIds != null && constantDetailsIds.isNotEmpty) {
        final ids = constantDetailsIds.join(',');
        queryParams.add('constantDetailsIds=$ids');
      }
      if (locationId != null) {
        queryParams.add('locationId=$locationId');
      }

      print(queryParams);

      url += '?${queryParams.join('&')}';

      final response = await _dio.get(
        url,
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch sitters',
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

  /// Fetches a plant parent by ID from the /users/plant-parents/:id endpoint
  Future<Map<String, dynamic>> fetchPlantParentById(String parentId) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final response = await _dio.get(
        '$apiBaseUrl/users/plant-parents/$parentId',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Parent fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch parent',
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

  /// Fetches a specific plant sitter by ID
  Future<Map<String, dynamic>> fetchSitterById(String sitterId) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final response = await _dio.get(
        '$apiBaseUrl/users/plant-sitters/$sitterId',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch sitter',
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
