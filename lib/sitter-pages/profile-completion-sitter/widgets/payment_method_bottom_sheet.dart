import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:provider/provider.dart';

class PaymentMethodBottomSheet extends StatefulWidget {
  final void Function(BuildContext) showAddCardBottomSheet;
  final String? initialSelectedCardId;
  final void Function(String) onCardSelected;

  const PaymentMethodBottomSheet({
    super.key,
    required this.showAddCardBottomSheet,
    this.initialSelectedCardId,
    required this.onCardSelected,
  });

  @override
  _PaymentMethodBottomSheetState createState() =>
      _PaymentMethodBottomSheetState();
}

class _PaymentMethodBottomSheetState extends State<PaymentMethodBottomSheet> {
  String? selectedCardId;

  @override
  void initState() {
    super.initState();
    final cardProvider = Provider.of<PaymentCardProvider>(
      context,
      listen: false,
    );

    // Use the initially selected card ID if provided, otherwise use default
    selectedCardId =
        widget.initialSelectedCardId ??
        (cardProvider.cards.isNotEmpty
            ? cardProvider.cards
                .firstWhere(
                  (c) => c.isDefault,
                  orElse: () => cardProvider.cards.first,
                )
                .id
            : null);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.neutralBeige,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Container(
            padding: EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.sage.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.payment_rounded,
                    color: AppColors.sage,
                    size: 24,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Select Payment Method",
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 20,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: AppColors.gray),
                ),
              ],
            ),
          ),

          // Content
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: Consumer<PaymentCardProvider>(
                builder: (context, cardProvider, child) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (cardProvider.cards.isEmpty) ...[
                          _buildNoCardsWidget(),
                        ] else ...[
                          ...cardProvider.cards
                              .map((card) => _buildCardOption(card))
                              .toList(),
                        ],
                        SizedBox(height: 24),
                        _buildAddCardButton(cardProvider),
                        if (cardProvider.cards.isNotEmpty) ...[
                          SizedBox(height: 16),
                          _buildContinueButton(),
                        ] else ...[
                          SizedBox(
                            height:
                                MediaQuery.of(context).viewInsets.bottom + 24,
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoCardsWidget() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.credit_card_off_rounded,
              color: AppColors.neutralGray,
              size: 40,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'No Payment Methods',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 18,
              fontFamily: 'Outfit-Bold',
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Add a payment method to proceed with\nthe background check',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.neutralGray,
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
              height: 1.4,
            ),
          ),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.mediumGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        color: AppColors.mediumGreen,
                        size: 16,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Secure Payment',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 14,
                          fontFamily: 'Outfit-SemiBold',
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Your payment information is encrypted and securely stored for future transactions.',
                  style: TextStyle(
                    color: AppColors.neutralGray,
                    fontSize: 13,
                    fontFamily: 'Outfit-Regular',
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardOption(dynamic card) {
    final isSelected = selectedCardId == card.id;
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => setState(() => selectedCardId = card.id),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.lightGreen.withOpacity(0.1)
                    : Colors.white,
            border: Border.all(
              color:
                  isSelected ? AppColors.mediumGreen : AppColors.neutralBeige,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Radio<String>(
                value: card.id,
                groupValue: selectedCardId,
                onChanged: (value) => setState(() => selectedCardId = value),
                activeColor: AppColors.mediumGreen,
              ),
              SizedBox(width: 12),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.sage.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.credit_card_rounded,
                  color: AppColors.sage,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '**** **** **** ${card.cardNumber.substring(card.cardNumber.length - 4)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-SemiBold',
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            card.cardHolderName,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Regular',
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          card.expiryDate,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.gray,
                            fontFamily: 'Outfit-Regular',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddCardButton(PaymentCardProvider cardProvider) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: () => widget.showAddCardBottomSheet(context),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              cardProvider.cards.isEmpty
                  ? AppColors.primaryButton
                  : AppColors.lightGreen.withOpacity(0.2),
          foregroundColor:
              cardProvider.cards.isEmpty ? Colors.white : AppColors.mediumGreen,
          elevation: cardProvider.cards.isEmpty ? 2 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side:
                cardProvider.cards.isEmpty
                    ? BorderSide.none
                    : BorderSide(color: AppColors.lightGreen, width: 1.5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, size: 20),
            SizedBox(width: 8),
            Text(
              cardProvider.cards.isEmpty
                  ? 'Add Payment Method'
                  : 'Add New Card',
              style: TextStyle(fontSize: 16, fontFamily: 'Outfit-SemiBold'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SizedBox(
        height: 48,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryButton,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          onPressed: selectedCardId == null ? null : _onContinue,
          child: Text(
            "Continue",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
            ),
          ),
        ),
      ),
    );
  }

  void _onContinue() {
    if (selectedCardId != null) {
      final cardProvider = Provider.of<PaymentCardProvider>(
        context,
        listen: false,
      );
      cardProvider.setDefaultCard(selectedCardId!);
      widget.onCardSelected(selectedCardId!);
      Navigator.pop(context);
    }
  }
}
