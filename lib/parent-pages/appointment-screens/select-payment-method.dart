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
  final bool isRescheduling;

  const SelectPaymentMethod({
    super.key,
    required this.appointmentId,
    required this.totalAmount,
    this.isRescheduling = false,
  });

  @override
  _SelectPaymentMethodState createState() => _SelectPaymentMethodState();
}

class _SelectPaymentMethodState extends State<SelectPaymentMethod>
    with TickerProviderStateMixin {
  int selectedIndex = -1;
  bool isLoading = true;
  bool isPaying = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    print(
      'SelectPaymentMethod initState - isRescheduling: ${widget.isRescheduling}',
    );
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fetchCards();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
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
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        titleSpacing: 0,
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: AppColors.darkGreen,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Text(
          'Select Payment Method',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black12,
      ),
      body:
          isLoading
              ? _buildLoadingState()
              : Consumer<PaymentCardProvider>(
                builder: (context, cardProvider, child) {
                  final cards = cardProvider.cards;
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Payment Methods Section
                        if (cards.isEmpty)
                          _buildEmptyState()
                        else
                          _buildPaymentMethodsSection(cards),

                        SizedBox(height: 100),
                      ],
                    ),
                  );
                },
              ),
      floatingActionButton: Consumer<PaymentCardProvider>(
        builder: (context, cardProvider, child) {
          final hasCards = !isLoading && cardProvider.cards.isNotEmpty;
          return hasCards
              ? FloatingActionButton.extended(
                onPressed: () => showAddCardBottomSheet(context),
                backgroundColor: AppColors.primaryButton,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                icon: Icon(Icons.add, color: Colors.white, size: 20),
                label: Text(
                  'Add Card',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Outfit-Medium',
                    fontSize: 14,
                  ),
                ),
              )
              : SizedBox.shrink();
        },
      ),
      bottomNavigationBar: Consumer<PaymentCardProvider>(
        builder: (context, cardProvider, child) {
          final hasCards = !isLoading && cardProvider.cards.isNotEmpty;
          return hasCards
              ? Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Total amount display
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Amount',
                              style: TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            Text(
                              '\$${widget.totalAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontFamily: 'Outfit-Bold',
                                fontSize: 18,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Payment button
                      ElevatedButton(
                        onPressed:
                            isPaying || selectedIndex == -1
                                ? null
                                : () async {
                                  print(
                                    'Button pressed - isRescheduling: ${widget.isRescheduling}',
                                  );
                                  if (widget.isRescheduling) {
                                    print('selecting card for rescheduling');
                                    await _selectCardForRescheduling();
                                  } else {
                                    print('processing payment');
                                    await _processPayment();
                                  }
                                },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: Size(double.infinity, 0),
                        ),
                        child:
                            isPaying
                                ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : Text(
                                  selectedIndex == -1
                                      ? 'SELECT A PAYMENT METHOD'
                                      : widget.isRescheduling
                                      ? 'SELECT CARD'
                                      : 'CONFIRM PAYMENT',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 16,
                                  ),
                                ),
                      ),
                    ],
                  ),
                ),
              )
              : SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPaymentMethodsSection(List cards) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Methods',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Outfit-Bold',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            final isSelected = selectedIndex == index;

            return Container(
              margin: EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color:
                          isSelected
                              ? AppColors.primaryButton
                              : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // Card icon
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AppColors.primaryButton
                                  : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.credit_card,
                          color:
                              isSelected ? Colors.white : Colors.grey.shade600,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: 16),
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
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                if (card.isDefault) ...[
                                  SizedBox(width: 8),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryButton,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Default',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontFamily: 'Outfit-Medium',
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            SizedBox(height: 4),
                            Text(
                              card.cardHolderName,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Selection indicator
                      if (isSelected)
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.primaryButton,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            size: 14,
                            color: Colors.white,
                          ),
                        )
                      else
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryButton),
          ),
          SizedBox(height: 16),
          Text(
            'Loading payment methods...',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.mediumGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        Text(
          'Payment Methods',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Outfit-Bold',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: 40),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(
                Icons.credit_card_off,
                size: 48,
                color: Colors.grey.shade400,
              ),
              SizedBox(height: 16),
              Text(
                "No Payment Methods",
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "Add a card to proceed with your booking.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit',
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => showAddCardBottomSheet(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButton,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Add Your First Card',
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _selectCardForRescheduling() async {
    print('_selectCardForRescheduling called');
    setState(() {
      isPaying = true;
    });

    final cardProvider = Provider.of<PaymentCardProvider>(
      context,
      listen: false,
    );
    final selectedCard = cardProvider.cards[selectedIndex];

    print('Returning card data: ${selectedCard.maskedCardNumber}');

    // Return the selected card data to the previous screen
    Navigator.of(
      context,
    ).pop({'selectedCard': selectedCard, 'amount': widget.totalAmount});
  }

  Future<void> _processPayment() async {
    print(
      '_processPayment called - this should NOT happen during rescheduling!',
    );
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
      _showSnackBar('Payment successful.', isSuccess: true);
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => ConfirmedAppointments()));
    } else {
      _showSnackBar(result['message'] ?? 'Payment failed.');
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
    ).then((_) {
      // After the bottom sheet is closed, check if we need to update the selected card
      final cardProvider = Provider.of<PaymentCardProvider>(
        context,
        listen: false,
      );
      if (cardProvider.cards.isNotEmpty && selectedIndex == -1) {
        // If no card was previously selected and now we have cards, select the default or first card
        int defaultIndex = -1;
        for (int i = 0; i < cardProvider.cards.length; i++) {
          if (cardProvider.cards[i].isDefault == true) {
            defaultIndex = i;
            break;
          }
        }
        setState(() {
          selectedIndex = defaultIndex >= 0 ? defaultIndex : 0;
        });
      }
    });
  }

  Future<bool?> showConfirmPaymentDialog({
    required BuildContext context,
    required double amount,
    required String currency,
    required dynamic selectedCard,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Confirm Payment',
                  style: TextStyle(
                    fontFamily: 'Outfit-Bold',
                    fontSize: 20,
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: 20),

                // Amount
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Amount:',
                      style: TextStyle(
                        fontFamily: 'Outfit-Medium',
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '\$${amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontFamily: 'Outfit-Bold',
                        fontSize: 18,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),

                // Card info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Card:',
                      style: TextStyle(
                        fontFamily: 'Outfit-Medium',
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      selectedCard.maskedCardNumber,
                      style: TextStyle(
                        fontFamily: 'Outfit-Bold',
                        fontSize: 16,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontFamily: 'Outfit-Medium',
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Confirm',
                          style: TextStyle(
                            fontFamily: 'Outfit-Bold',
                            fontSize: 14,
                          ),
                        ),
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
