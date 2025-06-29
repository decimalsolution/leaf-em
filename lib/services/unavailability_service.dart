import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';

class UnavailabilityService {
  final Dio _dio = Dio();
  final AuthStorage _storage = AuthStorage();

  Options _authHeaders(String token) => Options(
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
  );

  /// Fetches the sitter's unavailable dates
  Future<List<Map<String, dynamic>>> fetchUnavailableDates() async {
    final token = _storage.accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.get(
        '$apiBaseUrl/sitter-unavailability',
        options: _authHeaders(token),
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
        options: _authHeaders(token),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        return data['data'] ?? data;
      }

      throw Exception('Failed to add unavailable date');
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  /// Deletes an unavailable date by its id
  Future<void> deleteUnavailableDate(String id) async {
    final token = _storage.accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.delete(
        '$apiBaseUrl/sitter-unavailability/$id',
        options: _authHeaders(token),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete unavailable date');
      }
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}
