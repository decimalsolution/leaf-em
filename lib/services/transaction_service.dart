import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class TransactionService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  /// Fetches all transactions from the /transactions endpoint
  Future<Map<String, dynamic>> fetchTransactions({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    String url = '$apiBaseUrl/transactions';
    if (startDate != null && endDate != null) {
      url +=
          '?start_date=${startDate.toIso8601String()}&end_date=${endDate.toIso8601String()}';
    }

    try {
      final response = await _dio.get(
        url,
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'],
          'message':
              response.data['message'] ?? 'Transactions fetched successfully',
        };
      } else {
        print(response.data);
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch transactions',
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

  /// Fetches sitter deductions from the /sitter-deductions/my-deductions endpoint
  Future<Map<String, dynamic>> fetchSitterDeductions({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    String url = '$apiBaseUrl/sitter-deductions/my-deductions';
    if (startDate != null && endDate != null) {
      url +=
          '?start_date=${startDate.toIso8601String()}&end_date=${endDate.toIso8601String()}';
    }

    try {
      final response = await _dio.get(
        url,
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'],
          'message':
              response.data['message'] ??
              'Sitter deductions fetched successfully',
        };
      } else {
        print(response.data);
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to fetch sitter deductions',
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
