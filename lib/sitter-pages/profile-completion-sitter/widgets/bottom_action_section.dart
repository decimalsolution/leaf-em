import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:provider/provider.dart';

class BottomActionSection extends StatelessWidget {
  final bool isUserStatusLoading;
  final bool isBackgroundCheckLoading;
  final String? userStatus;
  final VoidCallback? onButtonPressed;
  final VoidCallback onAddCardPressed;

  const BottomActionSection({
    super.key,
    required this.isUserStatusLoading,
    required this.isBackgroundCheckLoading,
    this.userStatus,
    this.onButtonPressed,
    required this.onAddCardPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Consumer<PaymentCardProvider>(
        builder: (context, cardProvider, child) {
          final hasCard = cardProvider.cards.isNotEmpty;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!hasCard) _buildNoCardWarning(),
              Container(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _getButtonOnPressed(hasCard),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _getButtonBackgroundColor(hasCard),
                    disabledBackgroundColor: AppColors.neutralBeige,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: _getButtonElevation(hasCard),
                    shadowColor: AppColors.primaryButton.withOpacity(0.3),
                  ),
                  child: _buildButtonChild(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNoCardWarning() {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.coral.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.credit_card_off_rounded,
              color: AppColors.coral,
              size: 16,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Add a payment method to continue',
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 14,
                fontFamily: 'Outfit-Medium',
              ),
            ),
          ),
          TextButton(
            onPressed: onAddCardPressed,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              backgroundColor: AppColors.coral.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Add Card',
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 13,
                fontFamily: 'Outfit-SemiBold',
              ),
            ),
          ),
        ],
      ),
    );
  }

  VoidCallback? _getButtonOnPressed(bool hasCard) {
    if (isUserStatusLoading || isBackgroundCheckLoading) {
      return null;
    }

    if (userStatus == 'approved') {
      return onButtonPressed;
    }

    if (!hasCard) {
      return null;
    }

    return onButtonPressed;
  }

  Color _getButtonBackgroundColor(bool hasCard) {
    if (isUserStatusLoading || isBackgroundCheckLoading) {
      return AppColors.neutralBeige;
    }

    if (userStatus == 'approved') {
      return AppColors.mediumGreen;
    }

    return hasCard ? AppColors.primaryButton : AppColors.neutralBeige;
  }

  double _getButtonElevation(bool hasCard) {
    if (isUserStatusLoading || isBackgroundCheckLoading) {
      return 0;
    }

    if (userStatus == 'approved') {
      return 4;
    }

    return hasCard ? 4 : 0;
  }

  Widget _buildButtonChild() {
    if (isUserStatusLoading) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
          SizedBox(width: 12),
          Text(
            'LOADING...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              letterSpacing: 0.5,
            ),
          ),
        ],
      );
    }

    if (isBackgroundCheckLoading) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
          SizedBox(width: 12),
          Text(
            'PROCESSING...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              letterSpacing: 0.5,
            ),
          ),
        ],
      );
    }

    if (userStatus == 'approved') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text(
            'SKIP - ALREADY APPROVED',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              letterSpacing: 0.5,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.security_rounded, color: Colors.white, size: 20),
        SizedBox(width: 8),
        Text(
          'RUN BACKGROUND CHECK',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Outfit-SemiBold',
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
