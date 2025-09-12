import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:provider/provider.dart';

class PaymentMethodSection extends StatelessWidget {
  final String? selectedCardId;
  final VoidCallback onEditPressed;

  const PaymentMethodSection({
    super.key,
    this.selectedCardId,
    required this.onEditPressed,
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
                  color: AppColors.sage.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(
                  'assets/icons/wallet.svg',
                  height: 18,
                  color: AppColors.sage,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
              Spacer(),
              TextButton.icon(
                onPressed: onEditPressed,
                icon: Icon(
                  Icons.edit_rounded,
                  color: AppColors.coral,
                  size: 16,
                ),
                label: Text(
                  'Change',
                  style: TextStyle(
                    color: AppColors.coral,
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),

        // Card Display
        Consumer<PaymentCardProvider>(
          builder: (context, cardProvider, child) {
            // Show the user's selected card if available, otherwise show default card
            final selectedCard = _getSelectedCard(cardProvider);

            if (selectedCard == null) {
              return _buildNoCardWidget();
            }

            return _buildCardWidget(selectedCard);
          },
        ),
      ],
    );
  }

  dynamic _getSelectedCard(PaymentCardProvider cardProvider) {
    if (selectedCardId != null) {
      return cardProvider.cards.firstWhere(
        (card) => card.id == selectedCardId,
        orElse:
            () =>
                cardProvider.cards.isNotEmpty
                    ? cardProvider.cards.firstWhere(
                      (card) => card.isDefault,
                      orElse: () => cardProvider.cards.first,
                    )
                    : null as dynamic,
      );
    }

    return cardProvider.cards.isNotEmpty
        ? cardProvider.cards.firstWhere(
          (card) => card.isDefault,
          orElse: () => cardProvider.cards.first,
        )
        : null;
  }

  Widget _buildNoCardWidget() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.coral.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.coral.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.credit_card_off_rounded, size: 24, color: AppColors.coral),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No Payment Method',
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.coral,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Please add a payment card to continue',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.coral.withOpacity(0.8),
                    fontFamily: 'Outfit-Regular',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardWidget(dynamic card) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkGreen, AppColors.sage],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.15),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.credit_card_rounded,
                color: Colors.white.withOpacity(0.9),
                size: 20,
              ),
              SizedBox(width: 12),
              Text(
                '**** ${card.cardNumber.substring(card.cardNumber.length - 4)}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 1.5,
                  fontFamily: 'Outfit-SemiBold',
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'DEFAULT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontFamily: 'Outfit-Bold',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                card.cardHolderName.toUpperCase(),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                  fontFamily: 'Outfit-Medium',
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                "EXP: ${card.expiryDate}",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
