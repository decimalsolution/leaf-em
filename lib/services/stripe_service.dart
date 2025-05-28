import 'package:dio/dio.dart';
import 'package:leaf_em/utils/global_variables.dart';

class StripeService {
  final Dio _dio = Dio();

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
}
