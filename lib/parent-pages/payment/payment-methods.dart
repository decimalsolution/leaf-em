import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
import 'package:leaf_em/parent-pages/payment/edit-card.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:provider/provider.dart';

class PaymentMethods extends StatefulWidget {
  const PaymentMethods({super.key});

  @override
  State<PaymentMethods> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethods> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'Payment Methods',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Cards',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit-Medium',
                color: Colors.black,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Consumer<PaymentCardProvider>(
              builder: (context, cardProvider, child) {
                final hasCards = cardProvider.cards.isNotEmpty;
                return hasCards
                    ? Expanded(
                      child: ListView.builder(
                        itemCount: cardProvider.cards.length,
                        itemBuilder: (context, index) {
                          final card = cardProvider.cards[index];
                          return CardItem(
                            card: card,
                            onEdit:
                                () => _showEditCardBottomSheet(context, card),
                            onDelete:
                                () => _confirmDeleteCard(context, card.id),
                          );
                        },
                      ),
                    )
                    : Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/plant.png',
                              width: screenWidth * 0.6,
                            ),
                            Text(
                              "You haven't put a card on file \n yet",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Unbounded-Bold',
                                color: AppColors.mediumGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
              },
            ),
            SizedBox(height: screenHeight * 0.02),
            CustomButton(
              onPressed: () {
                _showAddCardBottomSheet(context);
              },
              text: '+ ADD NEW CARD',
            ),
            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }

  void _showAddCardBottomSheet(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(screenWidth * 0.03),
        ),
      ),
      builder: (context) {
        return AddCardBottomSheet(parentContext: context);
      },
    );
  }

  void _showEditCardBottomSheet(BuildContext context, PaymentCard card) {
    final double screenWidth = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(screenWidth * 0.03),
        ),
      ),
      builder: (context) {
        return EditCardBottomSheet(card: card);
      },
    );
  }

  void _confirmDeleteCard(BuildContext context, String cardId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Delete Card",
            style: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 18),
          ),
          content: Text(
            "Are you sure you want to delete this card?",
            style: TextStyle(fontFamily: 'Outfit-Light', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            TextButton(
              onPressed:
                  _isDeleting
                      ? null
                      : () async {
                        setState(() {
                          _isDeleting = true;
                        });
                        try {
                          Provider.of<PaymentCardProvider>(
                            context,
                            listen: false,
                          ).deleteCard(cardId);
                          Navigator.pop(context); // Close dialog
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Card deleted successfully'),
                              backgroundColor: AppColors.darkGreen,
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to delete card: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        } finally {
                          setState(() {
                            _isDeleting = false;
                          });
                        }
                      },
              child:
                  _isDeleting
                      ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.red,
                          strokeWidth: 2,
                        ),
                      )
                      : Text(
                        "Delete",
                        style: TextStyle(
                          color: Colors.red,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
            ),
          ],
        );
      },
    );
  }
}

class CardItem extends StatelessWidget {
  final PaymentCard card;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const CardItem({
    super.key,
    required this.card,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(Icons.credit_card, size: screenWidth * 0.12),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.maskedCardNumber,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Card Expires at: ${card.expiryDate}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.gray,
                    fontFamily: 'Outfit',
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (card.isDefault)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.02,
                          vertical: screenHeight * 0.005,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.01,
                          ),
                        ),
                        child: Text(
                          'Default',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.darkGreen,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ),
                    TextButton(
                      onPressed: onEdit,
                      child: Text(
                        "Edit",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onDelete,
                      child: Text(
                        "Delete",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
