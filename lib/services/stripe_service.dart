import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';

class StripeService {
  final Dio _dio = Dio();
  final AuthStorage _storage = AuthStorage();

  Future<String> getToken({
    required String cardNumber,
    required String expMonth,
    required String expYear,
    required String cvc,
  }) async {
    final url = 'https://api.stripe.com/v1/tokens';
    final headers = {
      'Authorization': 'Bearer $stripePublishableKey',
      'Content-Type': 'application/x-www-form-urlencoded',
    };

    final body = {
      'card[number]': cardNumber,
      'card[exp_month]': expMonth,
      'card[exp_year]': expYear,
      'card[cvc]': cvc,
    };

    try {
      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          headers: headers,
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      if (response.statusCode == 200 && response.data['id'] != null) {
        return response.data['id'];
      } else {
        throw Exception(
          response.data['error']?['message'] ?? 'Failed to get Stripe token',
        );
      }
    } catch (e) {
      throw Exception('Stripe Token Exception: ' + e.toString());
    }
  }

  /// Fetches Stripe onboarding link from the /stripe/onboarding-link endpoint
  Future<Map<String, dynamic>> getOnboardingLink() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final response = await _dio.get(
        '$apiBaseUrl/stripe/onboarding-link',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );

      if (response.statusCode == 200) {
        print('Stripe onboarding link: ${response.data}');
        return {
          'success': true,
          'data': response.data,
          'message': response.data['message'] ?? 'Link fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to fetch onboarding link',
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

  /// Checks Stripe account status
  Future<Map<String, dynamic>> getAccountStatus() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final response = await _dio.get(
        '$apiBaseUrl/stripe/account-status',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );

      if (response.statusCode == 200) {
        print('Stripe account status: ${response.data}');
        return {
          'success': true,
          'data': response.data,
          'message': response.data['message'] ?? 'Status fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to fetch account status',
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

  /// Fetches Stripe dashboard link for connected accounts
  Future<Map<String, dynamic>> getDashboardLink() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final response = await _dio.get(
        '$apiBaseUrl/stripe/dashboard-link',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );

      if (response.statusCode == 200) {
        print('Stripe dashboard link: ${response.data}');
        return {
          'success': true,
          'data': response.data,
          'message':
              response.data['message'] ?? 'Dashboard link fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to fetch dashboard link',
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
