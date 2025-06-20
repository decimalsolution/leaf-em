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

class _SelectPaymentMethodState extends State<SelectPaymentMethod>
    with TickerProviderStateMixin {
  int selectedIndex = -1;
  bool isLoading = true;
  bool isPaying = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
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
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(70),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.darkGreen,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit',
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.attach_money, color: Colors.white, size: 24),
                    Text(
                      widget.totalAmount.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 28,
                        fontFamily: 'Unbounded-Bold',
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body:
          isLoading
              ? _buildLoadingState()
              : Consumer<PaymentCardProvider>(
                builder: (context, cardProvider, child) {
                  final cards = cardProvider.cards;
                  if (cards.isEmpty) {
                    return _buildEmptyState(screenWidth, screenHeight);
                  }
                  return _buildCardsList(cards, screenWidth);
                },
              ),
      floatingActionButton: Consumer<PaymentCardProvider>(
        builder: (context, cardProvider, child) {
          final hasCards = !isLoading && cardProvider.cards.isNotEmpty;
          return hasCards
              ? FloatingActionButton.extended(
                onPressed: () => showAddCardBottomSheet(context),
                backgroundColor: AppColors.primaryButton,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                icon: Icon(Icons.add, color: Colors.white),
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
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: CustomButton(
                    text: isPaying ? 'PROCESSING...' : 'PAY TO PROCEED',
                    isLoading: isPaying,
                    onPressed: () async {
                      if (selectedIndex == -1 || isPaying) {
                        if (!isPaying) {
                          _showSnackBar('Please select a payment method.');
                        }
                        return;
                      }
                      await _processPayment();
                    },
                  ),
                ),
              )
              : SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.primaryButton,
              ),
              strokeWidth: 3,
            ),
          ),
          SizedBox(height: 24),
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

  Widget _buildEmptyState(double screenWidth, double screenHeight) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Enhanced visual with multiple elements
            Container(
              width: screenWidth * 0.4,
              height: screenWidth * 0.4,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Background circle
                  Container(
                    width: screenWidth * 0.4,
                    height: screenWidth * 0.4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.lightGreen.withOpacity(0.1),
                          AppColors.mediumGreen.withOpacity(0.05),
                        ],
                      ),
                    ),
                  ),
                  // Credit card icon with animation
                  TweenAnimationBuilder(
                    duration: Duration(milliseconds: 1200),
                    tween: Tween<double>(begin: 0, end: 1),
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: 0.8 + (0.2 * value),
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mediumGreen.withOpacity(0.2),
                                blurRadius: 15,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.credit_card_off,
                            size: 48,
                            color: AppColors.mediumGreen,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Enhanced messaging
            Text(
              "No Payment Methods",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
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
                color: AppColors.gray,
                height: 1.4,
              ),
            ),
            SizedBox(height: 24),

            // Benefits/Features list - more compact
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildFeatureItem(
                    Icons.security,
                    "Secure & Protected",
                    "Encrypted payment info",
                  ),
                  SizedBox(height: 12),
                  _buildFeatureItem(
                    Icons.speed,
                    "Quick Checkout",
                    "Faster future bookings",
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Enhanced CTA button
            Container(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => showAddCardBottomSheet(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButton,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: AppColors.primaryButton.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                icon: Icon(Icons.add_card, size: 20),
                label: Text(
                  'ADD YOUR FIRST CARD',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Unbounded-Medium',
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.lightGreen.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.mediumGreen, size: 20),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: AppColors.gray,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCardsList(List cards, double screenWidth) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ListView.builder(
        padding: EdgeInsets.all(20),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          final isSelected = selectedIndex == index;

          return AnimatedContainer(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            margin: EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedIndex = index;
                });
              },
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color:
                        isSelected
                            ? AppColors.primaryButton
                            : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: AppColors.primaryButton.withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      )
                    else
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                  ],
                ),
                child: Row(
                  children: [
                    // Card icon with background
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? AppColors.primaryButton.withOpacity(0.1)
                                : AppColors.lightGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.credit_card,
                        color:
                            isSelected
                                ? AppColors.primaryButton
                                : AppColors.mediumGreen,
                        size: 24,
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
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryButton,
                                    borderRadius: BorderRadius.circular(12),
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
                            ],
                          ),
                          SizedBox(height: 6),
                          Text(
                            card.cardHolderName,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Expires ${card.expiryDate}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.gray,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Selection indicator
                    AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                              isSelected
                                  ? AppColors.primaryButton
                                  : Colors.grey.shade400,
                          width: 2,
                        ),
                        color:
                            isSelected
                                ? AppColors.primaryButton
                                : Colors.transparent,
                      ),
                      child:
                          isSelected
                              ? Icon(Icons.check, size: 16, color: Colors.white)
                              : null,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _processPayment() async {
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
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient background
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Main icon with animated background
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryButton,
                              AppColors.primaryButton.withOpacity(0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.payment_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      SizedBox(height: 16),
                      // Title
                      Text(
                        'Confirm Payment',
                        style: TextStyle(
                          fontFamily: 'Unbounded-Bold',
                          fontSize: 24,
                          color: AppColors.darkGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      // Subtitle
                      Text(
                        'Review and confirm your payment details',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 16,
                          color: AppColors.mediumGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Content section
                Padding(
                  padding: EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 0,
                    bottom: 24,
                  ),
                  child: Column(
                    children: [
                      // Amount display with enhanced styling
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryButton.withOpacity(0.1),
                              AppColors.lightGreen.withOpacity(0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryButton.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Total Amount',
                              style: TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 14,
                                color: AppColors.mediumGreen,
                              ),
                            ),
                            SizedBox(height: 8),
                            Row(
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
                                    fontSize: 28,
                                    color: AppColors.primaryButton,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  currency.toUpperCase(),
                                  style: TextStyle(
                                    fontFamily: 'Unbounded-Medium',
                                    fontSize: 16,
                                    color: AppColors.primaryButton,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),

                      // Payment method section
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.credit_card_rounded,
                                color: AppColors.mediumGreen,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Payment Method',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 16,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryButton.withOpacity(
                                      0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.credit_card,
                                    color: AppColors.primaryButton,
                                    size: 20,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        selectedCard.maskedCardNumber,
                                        style: TextStyle(
                                          fontFamily: 'Outfit-Bold',
                                          fontSize: 16,
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        selectedCard.cardHolderName,
                                        style: TextStyle(
                                          fontFamily: 'Outfit-Medium',
                                          fontSize: 14,
                                          color: AppColors.mediumGreen,
                                        ),
                                      ),
                                      Text(
                                        'Expires ${selectedCard.expiryDate}',
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 12,
                                          color: AppColors.gray,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.primaryButton,
                                  size: 24,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),

                      // Security notice
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.mediumGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.mediumGreen.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.security_rounded,
                              color: AppColors.mediumGreen,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Your payment is secured with 256-bit SSL encryption',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 12,
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                side: BorderSide(
                                  color: AppColors.gray,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 16,
                                  color: AppColors.gray,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryButton,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 16),
                                elevation: 4,
                                shadowColor: AppColors.primaryButton
                                    .withOpacity(0.3),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.payment_rounded, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Confirm Payment',
                                    style: TextStyle(
                                      fontFamily: 'Outfit-Bold',
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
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
          ),
        );
      },
    );
  }
}
