import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class ServiceAreaService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  Future<List<Map<String, dynamic>>> getAllServiceAreas() async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      throw Exception('No access token');
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/service-areas',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      } else if (response.statusCode == 200 && response.data['data'] is List) {
        // In case the API wraps the list in a 'data' field
        return List<Map<String, dynamic>>.from(response.data['data']);
      } else {
        throw Exception('Failed to fetch service areas');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw Exception('Unexpected error');
    }
  }

  Future<Map<String, dynamic>> getServiceAreaById(String id) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      throw Exception('No access token');
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/service-areas/$id',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 && response.data is Map) {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch service area');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw Exception('Unexpected error');
    }
  }

  Future<Map<String, dynamic>> updateServiceArea(
    String id,
    Map<String, dynamic> data,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      throw Exception('No access token');
    }

    if (!data.containsKey('name')) {
      data['address_name'] = data['label'];
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/service-areas/$id',
        data: data,
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 && response.data is Map) {
        return response.data['data'];
      } else {
        throw Exception('Failed to update service area');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw Exception('Unexpected error');
    }
  }

  Future<Map<String, dynamic>> deleteServiceArea(String id) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      throw Exception('No access token');
    }
    try {
      final response = await _dio.delete(
        '$apiBaseUrl/service-areas/$id',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 && response.data is Map) {
        return response.data['data'];
      } else {
        throw Exception('Failed to delete service area');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw Exception('Unexpected error');
    }
  }

  Future<Map<String, dynamic>> createServiceArea(
    Map<String, dynamic> data,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      throw Exception('No access token');
    }
    try {
      if (!data.containsKey('name')) {
        data['address_name'] = data['label'];
        data['country'] = 'US';
      }

      final response = await _dio.post(
        '$apiBaseUrl/service-areas/new',
        data: data,
        options: _httpClient.getAuthOptions(),
      );
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data is Map) {
        return response.data['data'];
      } else {
        throw Exception('Failed to create service area');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Network error');
    } catch (e) {
      throw Exception('Unexpected error');
    }
  }
}
