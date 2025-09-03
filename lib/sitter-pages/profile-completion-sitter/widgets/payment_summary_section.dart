import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/models/pricing_data.dart';

class PaymentSummarySection extends StatelessWidget {
  final PricingData? pricingData;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  const PaymentSummarySection({
    super.key,
    this.pricingData,
    required this.isLoading,
    this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.turquoise.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.turquoise,
                  size: 18,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Payment Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),

        // Summary Container
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cream.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.neutralBeige.withOpacity(0.5)),
          ),
          child: _buildPricingContent(),
        ),
      ],
    );
  }

  Widget _buildPricingContent() {
    if (isLoading) {
      return _buildPricingLoadingState();
    }

    if (error != null) {
      return _buildPricingErrorState();
    }

    return _buildPricingSuccessState();
  }

  Widget _buildPricingLoadingState() {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.mediumGreen,
                ),
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Loading pricing information...',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.neutralGray,
                fontFamily: 'Outfit-Medium',
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Divider(color: AppColors.neutralBeige.withOpacity(0.5)),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Amount',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.neutralBeige,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.neutralGray,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPricingErrorState() {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.coral.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: AppColors.coral,
                size: 16,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Failed to load pricing: $error',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.coral,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size(0, 0),
                ),
                child: Text(
                  'Retry',
                  style: TextStyle(
                    color: AppColors.coral,
                    fontSize: 12,
                    fontFamily: 'Outfit-SemiBold',
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 16),
        Divider(color: AppColors.neutralBeige.withOpacity(0.5)),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Amount',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.neutralBeige,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '\$40.00',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.neutralGray,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPricingSuccessState() {
    final totalPrice = _calculateTotalPrice();

    return Column(
      children: [
        // Service Item
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.navy.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Essential Criminal Package',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.navy,
                        fontFamily: 'Outfit-SemiBold',
                      ),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'One-time background verification',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.neutralGray,
                      fontFamily: 'Outfit-Regular',
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '\$${totalPrice.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.neutralGray,
                fontFamily: 'Outfit-Medium',
              ),
            ),
          ],
        ),

        SizedBox(height: 16),
        Divider(color: AppColors.neutralBeige.withOpacity(0.5)),
        SizedBox(height: 16),

        // Total Amount
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Amount',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.darkGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '\$${totalPrice.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  double _calculateTotalPrice() {
    if (pricingData == null) return 40.0; // Default fallback price

    return pricingData!.calculateTotalPrice();
  }
}
