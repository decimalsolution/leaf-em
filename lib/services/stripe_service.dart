import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class StripeService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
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

    // Check if we're in test mode
    final isTestMode = stripePublishableKey.startsWith('pk_test_');

    // If in test mode, validate that only test cards are being used
    if (isTestMode && !_isTestCard(cardNumber)) {
      throw Exception(
        'Test mode detected: Only test card numbers are allowed. Please use a valid test card number like 4242424242424242.',
      );
    }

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
        // Handle Stripe API errors
        final error = response.data['error'];
        _handleStripeError(error);
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final error = e.response!.data['error'];
        _handleStripeError(error);
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Unexpected error: ${e.toString()}');
    }

    throw Exception('Failed to get Stripe token');
  }

  /// Checks if a card number is a valid test card
  bool _isTestCard(String cardNumber) {
    // Remove spaces and dashes
    final cleanNumber = cardNumber.replaceAll(RegExp(r'[\s-]'), '');

    // Common Stripe test card numbers
    final testCards = [
      '4242424242424242', // Visa (successful)
      '4000000000000002', // Visa (declined)
      '4000000000009995', // Visa (insufficient funds)
      '4000000000000069', // Visa (expired)
      '4000000000000127', // Visa (incorrect CVC)
      '4000000000000119', // Visa (processing error)
      '4000000000000341', // Visa (attaching to Customer fails)
      '5555555555554444', // Mastercard (successful)
      '5200828282828210', // Mastercard (declined)
      '5105105105105100', // Mastercard (insufficient funds)
      '378282246310005', // American Express
      '371449635398431', // American Express
      '6011111111111117', // Discover
      '6011000990139424', // Discover
      '30569309025904', // Diners Club
      '38520000023237', // Diners Club
    ];

    return testCards.contains(cleanNumber);
  }

  /// Handles Stripe-specific errors
  void _handleStripeError(Map<String, dynamic>? error) {
    if (error == null) {
      throw Exception('Unknown Stripe error occurred');
    }

    final type = error['type'] as String?;
    final code = error['code'] as String?;
    final message = error['message'] as String?;

    switch (type) {
      case 'card_error':
        _handleCardError(code, message);
        break;
      case 'invalid_request_error':
        throw Exception(
          'Invalid request: ${message ?? 'Invalid parameters provided'}',
        );
      case 'api_error':
        throw Exception(
          'Stripe API error: ${message ?? 'Something went wrong on Stripe\'s end'}',
        );
      case 'authentication_error':
        throw Exception(
          'Authentication error: ${message ?? 'Invalid API key'}',
        );
      case 'rate_limit_error':
        throw Exception(
          'Rate limit exceeded: ${message ?? 'Too many requests made too quickly'}',
        );
      case 'idempotency_error':
        throw Exception(
          'Idempotency error: ${message ?? 'Conflicting request parameters'}',
        );
      default:
        throw Exception('Stripe error: ${message ?? 'Unknown error occurred'}');
    }
  }

  /// Handles card-specific errors with detailed messages
  void _handleCardError(String? code, String? message) {
    switch (code) {
      case 'card_declined':
        throw Exception(
          'Card declined: ${message ?? 'Your card was declined. Please try a different card or contact your bank.'}',
        );
      case 'expired_card':
        throw Exception(
          'Expired card: ${message ?? 'Your card has expired. Please use a different card.'}',
        );
      case 'incorrect_cvc':
        throw Exception(
          'Incorrect CVC: ${message ?? 'Your card\'s security code is incorrect. Please check and try again.'}',
        );
      case 'incorrect_number':
        throw Exception(
          'Incorrect number: ${message ?? 'Your card number is incorrect. Please check and try again.'}',
        );
      case 'insufficient_funds':
        throw Exception(
          'Insufficient funds: ${message ?? 'Your card has insufficient funds. Please try a different card.'}',
        );
      case 'invalid_cvc':
        throw Exception(
          'Invalid CVC: ${message ?? 'Your card\'s security code is invalid. Please enter a valid CVC.'}',
        );
      case 'invalid_expiry_month':
        throw Exception(
          'Invalid expiry month: ${message ?? 'Your card\'s expiration month is invalid. Please enter a valid month (1-12).'}',
        );
      case 'invalid_expiry_year':
        throw Exception(
          'Invalid expiry year: ${message ?? 'Your card\'s expiration year is invalid. Please enter a valid year.'}',
        );
      case 'invalid_number':
        throw Exception(
          'Invalid number: ${message ?? 'Your card number is invalid. Please enter a valid card number.'}',
        );
      case 'processing_error':
        throw Exception(
          'Processing error: ${message ?? 'An error occurred while processing your card. Please try again.'}',
        );
      case 'generic_decline':
        throw Exception(
          'Card declined: ${message ?? 'Your card was declined for an unknown reason. Please contact your bank.'}',
        );
      case 'lost_card':
        throw Exception(
          'Card declined: ${message ?? 'Your card was declined because it has been reported as lost.'}',
        );
      case 'stolen_card':
        throw Exception(
          'Card declined: ${message ?? 'Your card was declined because it has been reported as stolen.'}',
        );
      case 'pickup_card':
        throw Exception(
          'Card declined: ${message ?? 'Your card was declined. Please contact your bank.'}',
        );
      case 'restricted_card':
        throw Exception(
          'Card declined: ${message ?? 'Your card was declined due to restrictions. Please contact your bank.'}',
        );
      case 'security_violation':
        throw Exception(
          'Security violation: ${message ?? 'Your card was declined due to a security violation.'}',
        );
      case 'service_not_allowed':
        throw Exception(
          'Service not allowed: ${message ?? 'Your card does not support this type of purchase.'}',
        );
      case 'transaction_not_allowed':
        throw Exception(
          'Transaction not allowed: ${message ?? 'Your card was declined for this transaction.'}',
        );
      default:
        throw Exception(
          'Card error: ${message ?? 'There was an issue with your card. Please try a different card.'}',
        );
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
        options: _httpClient.getAuthOptions(),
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
        options: _httpClient.getAuthOptions(),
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
