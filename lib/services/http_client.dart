import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/push_notification_service.dart';
import 'package:leaf_em/utils/global_variables.dart';

class TokenExpiredException implements Exception {
  final String message;
  TokenExpiredException(this.message);

  @override
  String toString() => 'TokenExpiredException: $message';
}

class HttpClient {
  static HttpClient? _instance;
  late Dio _dio;
  final AuthStorage _authStorage = AuthStorage();

  HttpClient._internal() {
    final now = DateTime.now();
    final timezoneOffset = now.timeZoneOffset;
    final offsetHours = timezoneOffset.inHours;
    final offsetMinutes = (timezoneOffset.inMinutes % 60).abs();
    final timezoneOffsetString =
        '${offsetHours >= 0 ? '+' : ''}${offsetHours.toString().padLeft(2, '0')}:${offsetMinutes.toString().padLeft(2, '0')}';
    final timezoneName = now.timeZoneName;

    _dio = Dio(
      BaseOptions(
        baseUrl: apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'X-Timezone-Offset': timezoneOffsetString,
          'X-Timezone-Name': timezoneName,
        },
      ),
    );

    // Add the token expiration interceptor
    _dio.interceptors.add(TokenExpirationInterceptor(_authStorage));

    // // Add logging interceptor in debug mode
    // _dio.interceptors.add(
    //   LogInterceptor(
    //     requestBody: true,
    //     responseBody: true,
    //     requestHeader: true,
    //     responseHeader: false,
    //     error: true,
    //   ),
    // );
  }

  static HttpClient get instance {
    _instance ??= HttpClient._internal();
    return _instance!;
  }

  Dio get dio => _dio;

  // Helper method to get authenticated headers
  Options getAuthOptions() {
    final token = _authStorage.accessToken;
    final now = DateTime.now();
    final timezoneOffset = now.timeZoneOffset;
    final offsetHours = timezoneOffset.inHours;
    final offsetMinutes = (timezoneOffset.inMinutes % 60).abs();
    final timezoneOffsetString =
        '${offsetHours >= 0 ? '+' : ''}${offsetHours.toString().padLeft(2, '0')}:${offsetMinutes.toString().padLeft(2, '0')}';
    final timezoneName = now.timeZoneName;

    return Options(
      headers: {
        'Content-Type': 'application/json',
        'X-Timezone-Offset': timezoneOffsetString,
        'X-Timezone-Name': timezoneName,
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
  }
}

class TokenExpirationInterceptor extends Interceptor {
  final AuthStorage _authStorage;

  TokenExpirationInterceptor(this._authStorage);

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Check if response contains token_error: true
    if (response.data != null && response.data is Map) {
      final data = response.data as Map<String, dynamic>;

      if (data['token_error'] == true) {
        // Handle token expiration
        _handleTokenExpiration();

        // Reject the response with a custom exception
        handler.reject(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.unknown,
            error: TokenExpiredException(
              'Your session has expired. Please login again.',
            ),
          ),
        );
        return;
      }
    }

    // Continue with the original response
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Check if error response contains token_error: true
    if (err.response?.data != null && err.response!.data is Map) {
      final data = err.response!.data as Map<String, dynamic>;

      if (data['token_error'] == true) {
        // Handle token expiration
        _handleTokenExpiration();

        // Replace the error with our custom token expiration error
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: DioExceptionType.unknown,
            error: TokenExpiredException(
              'Your session has expired. Please login again.',
            ),
          ),
        );
        return;
      }
    }

    // Continue with the original error
    handler.next(err);
  }

  void _handleTokenExpiration() {
    // Clear stored authentication data
    _authStorage.clear();

    // Navigate to login screen
    _navigateToLogin();
  }

  void _navigateToLogin() {
    // Get the current navigation context
    final context = _getCurrentContext();

    if (context != null) {
      // Clear the navigation stack and go to login
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => SignIn(userType: '')),
        (route) => false,
      );

      // Show a snackbar to inform the user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your session has expired. Please login again.',
                  style: TextStyle(
                    fontFamily: 'Outfit-Medium',
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  BuildContext? _getCurrentContext() {
    // Using the navigator key from push_notification_service.dart
    return navigatorKey.currentContext;
  }
}
