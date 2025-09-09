import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/utils/phone_utils.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class AuthService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();

  Dio getDio() => _dio;
  String? getAccessToken() => _storage.accessToken;

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // Get FCM token and device ID before login
      final firebaseToken = await _getFirebaseToken();
      final deviceId = await _getDeviceId();

      final response = await _dio
          .post(
            '$apiBaseUrl/auth/login',
            data: {
              'email': email,
              'password': password,
              "type": "email",
              if (firebaseToken != null) 'firebase_token': firebaseToken,
              if (deviceId != null) 'device_id': deviceId,
            },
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

  /// Gets the Firebase FCM token
  Future<String?> _getFirebaseToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      return token;
    } catch (e) {
      print('Error getting Firebase token: $e');
      return null;
    }
  }

  /// Gets the device ID
  Future<String?> _getDeviceId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id ?? '';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? '';
      } else if (Platform.isMacOS) {
        final macInfo = await deviceInfo.macOsInfo;
        return macInfo.systemGUID ?? '';
      } else if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        return windowsInfo.deviceId ?? '';
      } else if (Platform.isLinux) {
        final linuxInfo = await deviceInfo.linuxInfo;
        return linuxInfo.machineId ?? '';
      } else {
        return '';
      }
    } catch (e) {
      print('Error getting device ID: $e');
      return '';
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
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'password': password,
          'phone_number': PhoneUtils.removeUSCountryCode(phoneNumber),
          'role': userType,
          'tos_accepted': true,
          'type': "email",
        },
      );
      if (response.statusCode == 201) {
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

  Future<Map<String, dynamic>> logout() async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      await _storage.clear();
      return {
        'success': true,
        'message': 'No access token, local storage cleared',
      };
    }
    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/logout',
        options: _httpClient.getAuthOptions(),
      );
      await _storage.clear();
      if (response.statusCode == 200 || response.statusCode == 204) {
        return {'success': true, 'message': 'Logged out successfully'};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Logout failed',
        };
      }
    } on DioException catch (e) {
      await _storage.clear();
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      await _storage.clear();
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  Future<Map<String, dynamic>> completeProfile(
    Map<String, dynamic> profileData,
    String step,
  ) async {
    final data = {'step': step, ...(profileData)};

    print("data: $data");
    try {
      final accessToken = _storage.accessToken;
      final response = await _dio.post(
        '$apiBaseUrl/auth/profile-completion',
        options: _httpClient.getAuthOptions(),
        data: data,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': response.data['data']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Profile completion failed',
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

  Future<Map<String, dynamic>> getMe() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/auth/me',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data['data']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch user',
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

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/forgot-password',
        data: {'email': email, 'type': 'email'},
      );
      if (response.statusCode == 200) {
        return {'success': true, 'message': response.data['message']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to send reset email',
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

  Future<Map<String, dynamic>> verifyResetCode(
    String email,
    String code,
  ) async {
    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/verify-otp-for-forgot-password',
        data: {'email': email, 'otp': code, 'type': 'email'},
      );
      if (response.statusCode == 200) {
        return {'success': true, 'message': response.data['message']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to send reset email',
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

  Future<Map<String, dynamic>> createNewPassword(
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/reset-password',
        data: {
          'type': 'email',
          'email': email,
          'password': password,
          'confirm_password': confirmPassword,
        },
      );
      if (response.statusCode == 200) {
        return {'success': true, 'message': response.data['message']};
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to create new password',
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

  Future<Map<String, dynamic>> resendResetCode(String email) async {
    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/resend-otp-for-forgot-password',
        data: {'email': email, 'type': 'email'},
      );
      if (response.statusCode == 200) {
        return {'success': true, 'message': response.data['message']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to resend reset code',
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

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> profileData,
  ) async {
    try {
      final accessToken = _storage.accessToken;
      print("accessToken inside updateProfile: $accessToken");
      final response = await _dio.patch(
        '$apiBaseUrl/auth/update-profile',
        options: _httpClient.getAuthOptions(),
        data: profileData,
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'],
          'message': response.data['message'],
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to update profile',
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

  Future<Map<String, dynamic>> changePassword(
    String oldPassword,
    String newPassword,
    String confirmPassword,
  ) async {
    try {
      final accessToken = _storage.accessToken;
      final response = await _dio.patch(
        '$apiBaseUrl/auth/update-password',
        options: _httpClient.getAuthOptions(),
        data: {
          'password': oldPassword,
          'new_password': newPassword,
          'confirm_new_password': confirmPassword,
        },
      );
      if (response.statusCode == 200) {
        return {'success': true, 'message': response.data['message']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to update password',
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

  /// Initiates a background check by posting to /checkr/candidate-and-invitation
  Future<Map<String, dynamic>> runBackgroundCheck({String? cardId}) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final data = <String, dynamic>{};
      if (cardId != null) {
        data['card_id'] = cardId;
      }

      final response = await _dio.post(
        '$apiBaseUrl/checkr/candidate-and-invitation',
        data: data.isNotEmpty ? data : null,
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to run background check',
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

  /// Polls the /auth/checkr-status endpoint to get the background check status
  Future<Map<String, dynamic>> getCheckrStatus() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/auth/checkr-status',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to get status',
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

  /// Resends the background check invitation
  Future<Map<String, dynamic>> resendCheckrInvitation() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.post(
        '$apiBaseUrl/checkr/resend-invitation',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to resend invitation',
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

  /// Switches the user role by calling /auth/switch-role/:role and returns the new tokens and user data.
  Future<Map<String, dynamic>> switchRole(String role) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/auth/switch-role/$role',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data['data']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to switch role',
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

  /// Fetches setup progress for the current user (for plant sitter onboarding)
  Future<Map<String, dynamic>> fetchSetupProgress() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/auth/setup-progress',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to fetch setup progress',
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

  Future<Map<String, dynamic>> loginWithSocial(
    String token,
    String platform,
    bool isIOS, {
    String? firstName,
    String? lastName,
    String? email,
    String? idToken,
    String? firebaseToken,
    String? deviceId,
  }) async {
    final data = {
      'token': token,
      'platform': platform,
      if (firstName != null && firstName.isNotEmpty) 'first_name': firstName,
      if (lastName != null && lastName.isNotEmpty) 'last_name': lastName,
      if (email != null && email.isNotEmpty) 'email': email,
      if (idToken != null && idToken.isNotEmpty) 'id_token': idToken,
      if (firebaseToken != null && firebaseToken.isNotEmpty)
        'firebase_token': firebaseToken,
      if (deviceId != null && deviceId.isNotEmpty) 'device_id': deviceId,
      'is_ios': isIOS,
    };

    try {
      final response = await _dio
          .post('$apiBaseUrl/auth/login-with-social', data: data)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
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

  /// Verifies the user's password by posting to /auth/verify-password
  Future<bool> verifyPassword(String password) async {
    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/verify-password',
        data: {'password': password},
        options: _httpClient.getAuthOptions(),
      );
      return response.statusCode == 200;
    } on DioException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Resends verification email for account verification
  Future<Map<String, dynamic>> resendVerificationEmail(String email) async {
    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/resend-email-verification',
        data: {'email': email, 'type': 'email'},
      );
      if (response.statusCode == 200) {
        return {'success': true, 'message': response.data['message']};
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to resend verification email',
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

  /// Deletes the user's account by posting to /auth/delete-account
  Future<Map<String, dynamic>> deleteAccount({
    required String password,
    required String deletionReason,
  }) async {
    try {
      final response = await _dio.post(
        '$apiBaseUrl/auth/delete-account',
        data: {'password': password, 'deletion_reason': deletionReason},
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to delete account',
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
