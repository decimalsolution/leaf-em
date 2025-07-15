import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class ChemicalEquipmentService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  /// Fetches chemical equipment requirements from the /chemical-equipments endpoint
  Future<Map<String, dynamic>> fetchChemicalEquipments() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/chemical-equipments',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return {
          'success': true,
          'data': data,
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to fetch chemical equipments',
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
