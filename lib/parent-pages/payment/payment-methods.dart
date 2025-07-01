import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:provider/provider.dart';

class PaymentMethods extends StatefulWidget {
  const PaymentMethods({super.key});

  @override
  State<PaymentMethods> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethods>
    with TickerProviderStateMixin {
  bool _isDeleting = false;
  bool isLoading = true;
  String? _operationError;
  late AnimationController _animationController;
  late AnimationController _fadeAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _fetchCards();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fadeAnimationController.dispose();
    super.dispose();
  }

  Future<void> _fetchCards() async {
    final cardProvider = Provider.of<PaymentCardProvider>(
      context,
      listen: false,
    );
    await cardProvider.fetchCardsFromBackend();
    if (mounted) {
      setState(() {
        isLoading = false;
      });
      _animationController.forward();
      _fadeAnimationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.cream,
      extendBodyBehindAppBar: false,
      appBar: _buildAppBar(size),
      body:
          isLoading
              ? _buildLoadingState(size)
              : Consumer<PaymentCardProvider>(
                builder: (context, cardProvider, child) {
                  final hasCards = cardProvider.cards.isNotEmpty;
                  return hasCards
                      ? _buildPaymentMethodsList(cardProvider.cards, size)
                      : _buildEmptyState(size);
                },
              ),
      floatingActionButton: Consumer<PaymentCardProvider>(
        builder: (context, cardProvider, child) {
          final hasCards = !isLoading && cardProvider.cards.isNotEmpty;
          return hasCards
              ? _buildFloatingActionButton(size)
              : SizedBox.shrink();
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Size size) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: size.width * -0.03,
      elevation: 0,
      backgroundColor: AppColors.darkGreen,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios,
          size: size.width * 0.05,
          color: Colors.white,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Payment Methods',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontFamily: 'Unbounded-Bold',
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(0),
        child: Container(
          height: 3,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.lightGreen.withOpacity(0.6),
                AppColors.mediumGreen.withOpacity(0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(Size size) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(size.width * 0.05),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.mediumGreen.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
              strokeWidth: 3,
            ),
          ),
          SizedBox(height: size.height * 0.03),
          Text(
            'Loading payment methods...',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(Size size) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.08,
            vertical: size.height * 0.08,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Modern illustration container
              Container(
                width: size.width * 0.45,
                height: size.width * 0.45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.lightGreen.withOpacity(0.15),
                      AppColors.lightGreen.withOpacity(0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.mediumGreen.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.credit_card_outlined,
                      color: AppColors.mediumGreen,
                      size: 48,
                    ),
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.04),
              Text(
                "No Payment Methods",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'Unbounded-Bold',
                  color: AppColors.darkGreen,
                  height: 1.2,
                ),
              ),
              SizedBox(height: size.height * 0.015),
              Text(
                "Add a payment method to start booking\nyour plant care services",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.darkGray,
                  height: 1.5,
                ),
              ),
              SizedBox(height: size.height * 0.05),
              // Modern CTA button
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.mediumGreen,
                      AppColors.mediumGreen.withOpacity(0.9),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.mediumGreen.withOpacity(0.3),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () => _showAddCardBottomSheet(context),
                  icon: Icon(
                    Icons.add_card_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: Text(
                    'Add Your First Card',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-SemiBold',
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsList(List cards, Size size) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: RefreshIndicator(
          onRefresh: _fetchCards,
          color: AppColors.darkGreen,
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(size.width * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Error banner
                if (_operationError != null) ...[
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: size.height * 0.02),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.coral.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: AppColors.coral,
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _operationError!,
                            style: TextStyle(
                              color: AppColors.coral,
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _operationError = null;
                            });
                          },
                          icon: Icon(
                            Icons.close,
                            color: AppColors.coral,
                            size: 20,
                          ),
                          constraints: BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ],

                // Simple header text
                Text(
                  '${cards.length} Payment Method${cards.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.darkGray,
                  ),
                ),
                SizedBox(height: size.height * 0.02),

                // Cards List
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return ModernCardItem(
                      card: card,
                      onDelete: () => _confirmDeleteCard(context, card.id),
                      onSetAsDefault:
                          card.isDefault
                              ? null
                              : () => _confirmSetAsDefault(
                                context,
                                card.id,
                                card.maskedCardNumber,
                              ),
                      isDeleting: _isDeleting,
                      size: size,
                    );
                  },
                ),
                SizedBox(height: size.height * 0.12), // Space for FAB
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton(Size size) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            AppColors.mediumGreen,
            AppColors.mediumGreen.withOpacity(0.9),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mediumGreen.withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: () => _showAddCardBottomSheet(context),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Icon(Icons.add_card_outlined, color: Colors.white, size: 20),
        label: Text(
          'Add Card',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Outfit-SemiBold',
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  void _showAddCardBottomSheet(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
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
        return AddCardBottomSheet(
          parentContext: context,
          onError: (String error) {
            setState(() {
              _operationError = error;
            });
          },
          onSuccess: () {
            setState(() {
              _operationError = null;
            });
          },
        );
      },
    );
  }

  Future<void> _setAsDefault(String cardId) async {
    try {
      setState(() {
        _operationError = null;
      });

      final cardProvider = Provider.of<PaymentCardProvider>(
        context,
        listen: false,
      );

      // Call the backend to set the card as default
      final result = await cardProvider.setCardAsDefault(cardId);

      if (result['success'] == true) {
        _showSnackBar(
          'Payment method set as default successfully',
          isSuccess: true,
        );
      } else {
        setState(() {
          _operationError =
              'Failed to set payment method as default: ${result['message']}';
        });
      }
    } catch (e) {
      setState(() {
        _operationError = 'Failed to set payment method as default: $e';
      });
    }
  }

  void _confirmSetAsDefault(
    BuildContext context,
    String cardId,
    String maskedCardNumber,
  ) {
    final size = MediaQuery.of(context).size;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient background
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(24, 32, 24, 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.mediumGreen.withOpacity(0.1),
                        AppColors.mediumGreen.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Star icon for default
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.mediumGreen.withOpacity(0.2),
                              AppColors.mediumGreen.withOpacity(0.1),
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.mediumGreen.withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.star_rounded,
                          size: 40,
                          color: AppColors.mediumGreen,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "Set as Default Payment",
                        style: TextStyle(
                          fontFamily: 'Unbounded-Bold',
                          fontSize: 20,
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Content section
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 12, 24, 32),
                  child: Column(
                    children: [
                      // Info message with better styling
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.mediumGreen.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.mediumGreen.withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.mediumGreen,
                              size: 20,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "This will be used for future payments",
                                style: TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 14,
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),

                      // Main message
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(
                            fontFamily: 'Outfit-Regular',
                            fontSize: 16,
                            color: AppColors.darkGray,
                            height: 1.5,
                          ),
                          children: [
                            TextSpan(text: "Do you want to set "),
                            TextSpan(
                              text: maskedCardNumber,
                              style: TextStyle(
                                fontFamily: 'Outfit-SemiBold',
                                color: AppColors.darkGreen,
                              ),
                            ),
                            TextSpan(text: " as your default payment method?"),
                          ],
                        ),
                      ),
                      SizedBox(height: 32),

                      // Action buttons with improved styling
                      Column(
                        children: [
                          // Set as Default button (primary action)
                          SizedBox(
                            width: double.infinity,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.mediumGreen,
                                    AppColors.mediumGreen.withOpacity(0.9),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.mediumGreen.withOpacity(
                                      0.3,
                                    ),
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await _setAsDefault(cardId);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      "Yes, Set as Default",
                                      style: TextStyle(
                                        fontFamily: 'Outfit-SemiBold',
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 12),

                          // Cancel button (secondary action)
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                side: BorderSide(
                                  color: AppColors.darkGreen.withOpacity(0.3),
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                backgroundColor: Colors.transparent,
                              ),
                              child: Text(
                                "Cancel",
                                style: TextStyle(
                                  color: AppColors.darkGreen,
                                  fontFamily: 'Outfit-SemiBold',
                                  fontSize: 16,
                                ),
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

  void _confirmDeleteCard(BuildContext context, String cardId) {
    final size = MediaQuery.of(context).size;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient background
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(24, 32, 24, 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.coral.withOpacity(0.1),
                        AppColors.coral.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Animated delete icon
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.coral.withOpacity(0.2),
                              AppColors.coral.withOpacity(0.1),
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.coral.withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 40,
                          color: AppColors.coral,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "Delete Payment Method",
                        style: TextStyle(
                          fontFamily: 'Unbounded-Bold',
                          fontSize: 20,
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Content section
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 12, 24, 32),
                  child: Column(
                    children: [
                      // Warning message with better styling
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.coral.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.coral.withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_outlined,
                              color: AppColors.coral,
                              size: 20,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "This action cannot be undone",
                                style: TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 14,
                                  color: AppColors.coral,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),

                      // Main message
                      Text(
                        "Are you sure you want to delete this payment method? You'll need to add it again if you want to use it for future bookings.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Outfit-Regular',
                          fontSize: 16,
                          color: AppColors.darkGray,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 32),

                      // Action buttons with improved styling
                      Column(
                        children: [
                          // Delete button (primary action)
                          SizedBox(
                            width: double.infinity,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.coral,
                                    AppColors.coral.withOpacity(0.9),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.coral.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed:
                                    _isDeleting
                                        ? null
                                        : () async {
                                          setState(() {
                                            _isDeleting = true;
                                          });
                                          try {
                                            final cardProvider = Provider.of<
                                              PaymentCardProvider
                                            >(context, listen: false);
                                            final result = await cardProvider
                                                .deleteCard(cardId);

                                            if (result['success'] == true) {
                                              Navigator.pop(context);
                                              setState(() {
                                                _operationError = null;
                                              });
                                              _showSnackBar(
                                                'Payment method deleted successfully',
                                                isSuccess: true,
                                              );
                                            } else {
                                              Navigator.pop(context);
                                              setState(() {
                                                _operationError =
                                                    'Failed to delete payment method: ${result['message']}';
                                              });
                                            }
                                          } catch (e) {
                                            Navigator.pop(context);
                                            setState(() {
                                              _operationError =
                                                  'Failed to delete payment method: $e';
                                            });
                                          } finally {
                                            setState(() {
                                              _isDeleting = false;
                                            });
                                          }
                                        },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child:
                                    _isDeleting
                                        ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            Text(
                                              "Deleting...",
                                              style: TextStyle(
                                                fontFamily: 'Outfit-SemiBold',
                                                fontSize: 16,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        )
                                        : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              "Yes, Delete Payment Method",
                                              style: TextStyle(
                                                fontFamily: 'Outfit-SemiBold',
                                                fontSize: 16,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                              ),
                            ),
                          ),
                          SizedBox(height: 12),

                          // Cancel button (secondary action)
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed:
                                  _isDeleting
                                      ? null
                                      : () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                side: BorderSide(
                                  color: AppColors.darkGreen.withOpacity(0.3),
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                backgroundColor: Colors.transparent,
                              ),
                              child: Text(
                                "Cancel",
                                style: TextStyle(
                                  color: AppColors.darkGreen,
                                  fontFamily: 'Outfit-SemiBold',
                                  fontSize: 16,
                                ),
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

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle_outline : Icons.error_outline,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontFamily: 'Outfit-Medium',
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isSuccess ? AppColors.mediumGreen : AppColors.coral,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 3),
      ),
    );
  }
}

class ModernCardItem extends StatelessWidget {
  final PaymentCard card;
  final VoidCallback onDelete;
  final VoidCallback? onSetAsDefault;
  final bool isDeleting;
  final Size size;

  const ModernCardItem({
    super.key,
    required this.card,
    required this.onDelete,
    this.onSetAsDefault,
    required this.isDeleting,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: size.height * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.06),
            blurRadius: 12,
            offset: Offset(0, 3),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Card Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.mediumGreen.withOpacity(0.15),
                        AppColors.lightGreen.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.credit_card_rounded,
                    color: AppColors.mediumGreen,
                    size: 24,
                  ),
                ),
                SizedBox(width: 16),

                // Card Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.maskedCardNumber,
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit-SemiBold',
                          color: AppColors.darkGreen,
                          letterSpacing: -0.3,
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
                                color: AppColors.darkGray,
                                fontFamily: 'Outfit-Regular',
                              ),
                              overflow: TextOverflow.ellipsis,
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
                                color: AppColors.mediumGreen,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Default',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontFamily: 'Outfit-Bold',
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            'Expires ${card.expiryDate}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Regular',
                            ),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.security,
                                  size: 10,
                                  color: AppColors.mediumGreen,
                                ),
                                SizedBox(width: 2),
                                Text(
                                  'Secure',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: AppColors.mediumGreen,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                // Set as Default Button (only show if not already default)
                if (!card.isDefault) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isDeleting ? null : onSetAsDefault,
                      icon: Icon(
                        Icons.star_outline_rounded,
                        size: 16,
                        color: AppColors.mediumGreen,
                      ),
                      label: Text(
                        "Set as Default",
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.mediumGreen,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(
                          color: AppColors.mediumGreen.withOpacity(0.3),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                ],

                // Delete Button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isDeleting ? null : onDelete,
                    icon:
                        isDeleting
                            ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: AppColors.coral,
                                strokeWidth: 2,
                              ),
                            )
                            : Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: AppColors.coral,
                            ),
                    label: Text(
                      isDeleting ? "Deleting..." : "Delete",
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.coral,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: AppColors.coral.withOpacity(0.3)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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
  }
}
