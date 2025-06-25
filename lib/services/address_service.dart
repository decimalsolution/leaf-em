import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:leaf_em/models/address.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';

class AddressService {
  Future<List<Address>> fetchAddresses() async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');
    final response = await http.get(
      Uri.parse('$apiBaseUrl/addresses'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List addressesJson = data['data'] ?? data;
      return addressesJson.map((json) => Address.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch addresses');
    }
  }

  Future<Address> fetchAddressById(String id) async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');
    final response = await http.get(
      Uri.parse('$apiBaseUrl/addresses/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final addressJson = data['data'] ?? data;
      return Address.fromJson(addressJson);
    } else {
      throw Exception('Failed to fetch address: ${response.body}');
    }
  }

  Future<Address> addAddress(Map<String, dynamic> addressData) async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');
    final response = await http.post(
      Uri.parse('$apiBaseUrl/addresses'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(addressData),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final addressJson = data['data'] ?? data;
      return Address.fromJson(addressJson);
    } else {
      throw Exception('Failed to add address: ${response.body}');
    }
  }

  Future<Address> updateAddress(
    String id,
    Map<String, dynamic> addressData,
  ) async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');
    final response = await http.patch(
      Uri.parse('$apiBaseUrl/addresses/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(addressData),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final addressJson = data['data'] ?? data;
      return Address.fromJson(addressJson);
    } else {
      throw Exception('Failed to update address: ${response.body}');
    }
  }

  Future<void> deleteAddress(String id) async {
    final token = AuthStorage().accessToken;
    if (token == null) throw Exception('No access token');
    final response = await http.delete(
      Uri.parse('$apiBaseUrl/addresses/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete address: ${response.body}');
    }
  }
}
