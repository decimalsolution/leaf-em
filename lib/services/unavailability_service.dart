import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class UnavailabilityService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  Options _authHeaders(String token) => Options(
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
  );

  /// Checks if a sitter is available on a specific date
  Future<Map<String, dynamic>> checkSitterAvailability({
    required String sitterId,
    required DateTime date,
  }) async {
    final token = _storage.accessToken;
    if (token == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.post(
        '$apiBaseUrl/sitter-unavailability/check-availability',
        data: {'sitter_id': sitterId, 'date': date.toIso8601String()},
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Availability checked successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to check availability',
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

  /// Checks availability for a date range and returns unavailable dates
  Future<Map<String, dynamic>> checkAvailabilityForDates({
    required String sitterId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final token = _storage.accessToken;
    if (token == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.post(
        '$apiBaseUrl/sitter-unavailability/check-availability-for-dates',
        data: {
          'sitter_id': sitterId,
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
        },
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Availability checked successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to check availability',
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

  /// Fetches the sitter's unavailable dates
  Future<List<Map<String, dynamic>>> fetchUnavailableDates() async {
    final token = _storage.accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.get(
        '$apiBaseUrl/sitter-unavailability',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        final List list = data['data'] ?? data;
        return list.cast<Map<String, dynamic>>();
      }

      throw Exception('Failed to fetch unavailability dates');
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  /// Adds a new unavailable date. Expects the backend to return the created object.
  Future<Map<String, dynamic>> addUnavailableDate(DateTime date) async {
    final token = _storage.accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.post(
        '$apiBaseUrl/sitter-unavailability',
        data: {'date': date.toIso8601String()},
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Raw Response: ${response.data}');
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;

        if (data == null) {
          throw Exception('Empty response from server');
        }

        if (data is! Map<String, dynamic>) {
          print('Unexpected response type: ${data.runtimeType}');
          throw Exception('Unexpected response format');
        }

        // Try to extract the data, with detailed logging
        final result = data['data'] ?? data;
        print('Processed Response: $result');

        if (result is! Map<String, dynamic>) {
          throw Exception('Response does not contain a valid object');
        }

        return result;
      }

      throw Exception('Failed to add unavailable date: ${response.statusCode}');
    } on DioException catch (e) {
      print('DioException: ${e.message}');
      print('Response: ${e.response?.data}');
      throw Exception(
        e.response?.data?['message'] ?? e.message ?? 'Network error',
      );
    } catch (e) {
      print('Unexpected error: $e');
      throw Exception('Failed to add unavailable date: $e');
    }
  }

  /// Deletes an unavailable date by its id
  Future<void> deleteUnavailableDate(String id) async {
    final token = _storage.accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.delete(
        '$apiBaseUrl/sitter-unavailability/$id',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete unavailable date');
      }
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}
