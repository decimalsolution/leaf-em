import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';

class AuthService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio
          .post(
            '$apiBaseUrl/auth/login',
            data: {'email': email, 'password': password, "type": "email"},
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        // await _storage.write(key: 'token', value: response.data['token']);
        return {'success': true, 'data': response.data['data']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Login failed',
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

  Future<Map<String, dynamic>> register(
    String firstName,
    String lastName,
    String email,
    String password,
    String confirmPassword,
    String phoneNumber,
    String userType,
  ) async {
    userType = userType == "Plant Parent" ? "plant_parent" : "plant_sitter";

    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/register',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
          'phoneNumber': phoneNumber,
          'role': userType,
          'tos_accepted': true,
          'type': "email",
        },
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data['data']};
      } else {
        return {'success': false, 'message': response.data['message']};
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

  Future<void> logout() async {
    await _storage.deleteAll();
  }
}
