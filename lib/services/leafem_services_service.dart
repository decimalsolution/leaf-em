import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/models/service.dart';

class LeafemServicesService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;

  /// Fetches all services from the /services endpoint
  Future<Map<String, dynamic>> fetchAllServices() async {
    try {
      final response = await _dio.get(
        '$apiBaseUrl/services',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        final services = data.map((json) => Service.fromJson(json)).toList();
        return {
          'success': true,
          'data': services,
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch services',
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
