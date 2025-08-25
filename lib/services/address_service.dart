import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:leaf_em/models/address.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class AddressService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;

  Future<List<Address>> fetchAddresses() async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.get(
        '$apiBaseUrl/addresses',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        final List addressesJson = data['data'] ?? data;
        return addressesJson.map((json) => Address.fromJson(json)).toList();
      }
      throw Exception('Failed to fetch addresses');
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<Address> fetchAddressById(String id) async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.get(
        '$apiBaseUrl/addresses/$id',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        final addressJson = data['data'] ?? data;
        return Address.fromJson(addressJson);
      }
      throw Exception('Failed to fetch address');
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<Address> addAddress(Map<String, dynamic> addressData) async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.post(
        '$apiBaseUrl/addresses',
        data: addressData,
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        final addressJson = data['data'] ?? data;
        return Address.fromJson(addressJson);
      }
      throw Exception('Failed to add address');
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw Exception(e.response?.data['message']);
      }
      throw Exception(e.message);
    }
  }

  Future<Address> updateAddress(
    String id,
    Map<String, dynamic> addressData,
  ) async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.patch(
        '$apiBaseUrl/addresses/$id',
        data: addressData,
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        final addressJson = data['data'] ?? data;
        return Address.fromJson(addressJson);
      }
      throw Exception('Failed to update address');
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<void> deleteAddress(String id) async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');

    try {
      final response = await _dio.delete(
        '$apiBaseUrl/addresses/$id',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete address');
      }
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}
