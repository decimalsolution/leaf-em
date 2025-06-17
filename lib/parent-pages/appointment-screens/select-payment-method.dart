import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/confirmed-appointments.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/services/card_service.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:provider/provider.dart';

class SelectPaymentMethod extends StatefulWidget {
  final String appointmentId;
  final double totalAmount;
  const SelectPaymentMethod({
    super.key,
    required this.appointmentId,
    required this.totalAmount,
  });

  @override
  _SelectPaymentMethodState createState() => _SelectPaymentMethodState();
}

class _SelectPaymentMethodState extends State<SelectPaymentMethod> {
  int selectedIndex = -1;
  bool isLoading = true;
  bool isPaying = false;

  @override
  void initState() {
    super.initState();
    _fetchCards();
  }

  Future<void> _fetchCards() async {
    final cardProvider = Provider.of<PaymentCardProvider>(
      context,
      listen: false,
    );
    await cardProvider.fetchCardsFromBackend();
    int defaultIndex = -1;
    for (int i = 0; i < cardProvider.cards.length; i++) {
      if (cardProvider.cards[i].isDefault == true) {
        defaultIndex = i;
        break;
      }
    }
    if (mounted) {
      setState(() {
        isLoading = false;
        selectedIndex = defaultIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.03,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: screenWidth * 0.04,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Select Payment Method',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-Medium',
            color: Colors.white,
          ),
        ),
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : Consumer<PaymentCardProvider>(
                builder: (context, cardProvider, child) {
                  final cards = cardProvider.cards;
                  if (cards.isEmpty) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/plant.png',
                          width: screenWidth * 0.9,
                          height: screenHeight * 0.2,
                        ),
                        Text(
                          "You don't have any payment methods yet!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Unbounded-Bold',
                            color: AppColors.mediumGreen,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.05,
                          ),
                          child: CustomButton(
                            text: 'ADD PAYMENT METHOD',
                            onPressed: () => showAddCardBottomSheet(context),
                          ),
                        ),
                      ],
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      final card = cards[index];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.all(screenWidth * 0.03),
                          margin: EdgeInsets.all(screenWidth * 0.02),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  selectedIndex == index
                                      ? AppColors.darkGreen
                                      : Colors.grey.shade300,
                            ),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.02,
                            ),
                            color:
                                selectedIndex == index
                                    ? AppColors.lightGreen.withOpacity(0.15)
                                    : Colors.transparent,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.credit_card,
                                color: AppColors.mediumGreen,
                              ),
                              SizedBox(width: screenWidth * 0.03),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          card.maskedCardNumber,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'Outfit-Bold',
                                          ),
                                        ),
                                        if (card.isDefault)
                                          Container(
                                            margin: EdgeInsets.only(left: 8),
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryButton,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              'Default',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontFamily: 'Outfit-Bold',
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      card.cardHolderName,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.gray,
                                        fontFamily: 'Outfit',
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Exp: ' + card.expiryDate,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.gray,
                                        fontFamily: 'Outfit',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selectedIndex == index
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: AppColors.mediumGreen,
                                size: screenWidth * 0.05,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddCardBottomSheet(context),
        backgroundColor: AppColors.primaryButton,
        shape: CircleBorder(),
        child: Icon(Icons.add, size: screenWidth * 0.06, color: Colors.white),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: CustomButton(
          text: 'PAY TO PROCEED',
          isLoading: isPaying,
          onPressed: () async {
            if (selectedIndex == -1 || isPaying) {
              if (!isPaying) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please select a payment method.')),
                );
              }
              return;
            }
            setState(() {
              isPaying = true;
            });
            final cardProvider = Provider.of<PaymentCardProvider>(
              context,
              listen: false,
            );
            final selectedCard = cardProvider.cards[selectedIndex];
            final cardId = selectedCard.id;
            final amount = widget.totalAmount;
            final currency = 'usd';
            final confirm = await showConfirmPaymentDialog(
              context: context,
              amount: amount,
              currency: currency,
              selectedCard: selectedCard,
            );
            if (confirm != true) {
              setState(() {
                isPaying = false;
              });
              return;
            }
            final cardService = CardService();
            final result = await cardService.payWithCard(
              cardId: cardId,
              amount: amount,
              currency: currency,
              appointmentId: widget.appointmentId,
            );
            setState(() {
              isPaying = false;
            });
            if (result['success'] == true) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Payment successful.')));
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ConfirmedAppointments(),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(result['message'] ?? 'Payment failed.')),
              );
            }
          },
        ),
      ),
    );
  }

  void showAddCardBottomSheet(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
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

  Future<bool?> showConfirmPaymentDialog({
    required BuildContext context,
    required double amount,
    required String currency,
    required dynamic selectedCard,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: AppColors.cream,
          insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Icon(
                    Icons.verified_rounded,
                    color: AppColors.primaryButton,
                    size: 48,
                  ),
                ),
                SizedBox(height: 16),
                Center(
                  child: Text(
                    'Confirm Payment',
                    style: TextStyle(
                      fontFamily: 'Unbounded-Bold',
                      fontSize: 22,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Center(
                  child: Text(
                    'You are about to pay',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 15,
                      color: AppColors.gray,
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.attach_money,
                        color: AppColors.primaryButton,
                        size: 32,
                      ),
                      Text(
                        amount.toStringAsFixed(2),
                        style: TextStyle(
                          fontFamily: 'Unbounded-Bold',
                          fontSize: 24,
                          color: AppColors.primaryButton,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        currency,
                        style: TextStyle(
                          fontFamily: 'Unbounded-Bold',
                          fontSize: 18,
                          color: AppColors.primaryButton,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Payment Method',
                  style: TextStyle(
                    fontFamily: 'Outfit-Bold',
                    fontSize: 15,
                    color: AppColors.mediumGreen,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.credit_card,
                        color: AppColors.mediumGreen,
                        size: 28,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedCard.maskedCardNumber,
                              style: TextStyle(
                                fontFamily: 'Outfit-Bold',
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Exp: ' + selectedCard.expiryDate,
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 13,
                                color: AppColors.gray,
                              ),
                            ),
                            Text(
                              selectedCard.cardHolderName,
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 13,
                                color: AppColors.gray,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Divider(),
                SizedBox(height: 10),
                Text(
                  'Do you want to proceed with this payment?',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 15,
                    color: AppColors.darkGray,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Cancel',
                        backgroundColor: AppColors.gray,
                        textColor: Colors.white,
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: CustomButton(
                        text: 'Pay',
                        backgroundColor: AppColors.primaryButton,
                        textColor: Colors.white,
                        onPressed: () {
                          Navigator.of(context).pop(true);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
