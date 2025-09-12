import 'package:dio/dio.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/models/pricing_data.dart';

class PricingService {
  static final PricingService _instance = PricingService._internal();
  factory PricingService() => _instance;
  PricingService._internal();

  final HttpClient _httpClient = HttpClient.instance;

  Future<PricingResult> fetchCheckrPricing() async {
    try {
      final response = await _httpClient.dio.get(
        '/checkr-configurations/my-pricing',
        options: _httpClient.getAuthOptions(),
      );

      print('Checkr Pricing Response: ${response.data}');

      if (response.statusCode == 200 && response.data['data'] != null) {
        final pricingData = PricingData.fromJson(response.data['data']);
        return PricingResult.success(pricingData);
      } else {
        return PricingResult.error('Failed to load pricing data');
      }
    } on DioException catch (e) {
      print('Error fetching checkr pricing: ${e.response?.data ?? e.message}');
      final errorMessage = e.response?.data['message'] ?? 'Network error';
      return PricingResult.error(errorMessage);
    } catch (e) {
      print('Unexpected error fetching checkr pricing: $e');
      return PricingResult.error('Unexpected error occurred');
    }
  }
}

class PricingResult {
  final bool isSuccess;
  final PricingData? data;
  final String? error;

  const PricingResult._({required this.isSuccess, this.data, this.error});

  factory PricingResult.success(PricingData data) {
    return PricingResult._(isSuccess: true, data: data);
  }

  factory PricingResult.error(String error) {
    return PricingResult._(isSuccess: false, error: error);
  }
}
