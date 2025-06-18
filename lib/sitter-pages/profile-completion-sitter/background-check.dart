import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-screen.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'dart:async';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/checkr-pending-screen.dart';
import 'package:leaf_em/widgets/profile_progress_header.dart';

class SitterOnboarding extends StatefulWidget {
  final String userType;

  const SitterOnboarding({super.key, required this.userType});

  @override
  _SitterOnboardingState createState() => _SitterOnboardingState();
}

class _SitterOnboardingState extends State<SitterOnboarding>
    with TickerProviderStateMixin {
  bool _isBackgroundCheckLoading = false;
  bool _isHeroSectionDismissed = false;
  final TextEditingController _couponController = TextEditingController();
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _slideController.forward();

    // Fetch cards from backend when screen loads
    Future.microtask(() {
      final cardProvider = Provider.of<PaymentCardProvider>(
        context,
        listen: false,
      );
      cardProvider.fetchCardsFromBackend();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(140),
        child: SafeArea(
          child: ProfileProgressHeader(
            userType: widget.userType,
            currentStep: 5,
            totalSteps: 5,
            stepTitle: 'Background Check',
            onProfileTap: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder:
                      (context) =>
                          SitterProfile(userType: '', isLimitedView: true),
                ),
              );
            },
            onSkip: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => TestScreen()));
            },
          ),
        ),
      ),
      body: SlideTransition(
        position: _slideAnimation,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Section (Dismissible)
                      if (!_isHeroSectionDismissed) ...[
                        _buildCompactHeroSection(size),
                        SizedBox(height: 16),
                      ],

                      // Payment Method Section
                      _buildCompactPaymentMethodSection(size),
                      SizedBox(height: 16),

                      // Payment Summary Section
                      _buildCompactPaymentSummarySection(size),
                      SizedBox(height: 16),

                      // Coupon Section
                      _buildCompactCouponSection(size),
                      SizedBox(height: 16),

                      // Success Message
                      _buildCompactSuccessMessage(size),
                    ],
                  ),
                ),
              ),

              // Bottom Action Section
              _buildBottomActionSection(size),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactHeroSection(Size size) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightGreen.withOpacity(0.1),
            AppColors.green.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.verified_user_rounded,
                  size: 24,
                  color: AppColors.mediumGreen,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Complete your background check!',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.darkGreen,
                    fontFamily: 'Unbounded-Bold',
                    height: 1.2,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _isHeroSectionDismissed = true),
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.neutralGray,
                  size: 20,
                ),
                padding: EdgeInsets.all(4),
                constraints: BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            "For everyone's peace of mind, all sitters need to complete a background check. You won't be able to start accepting appointments until this is completed and cleared.",
            style: TextStyle(
              color: AppColors.neutralGray,
              fontSize: 13,
              fontFamily: 'Outfit-Medium',
              height: 1.3,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }

  Widget _buildCompactPaymentMethodSection(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.sage.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: SvgPicture.asset(
                'assets/icons/wallet.svg',
                height: 16,
                color: AppColors.sage,
              ),
            ),
            SizedBox(width: 8),
            Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.darkGreen,
              ),
            ),
            Spacer(),
            TextButton.icon(
              onPressed: () => _showPaymentMethodModal(context),
              icon: Icon(Icons.edit_rounded, color: AppColors.coral, size: 16),
              label: Text(
                'Edit',
                style: TextStyle(
                  color: AppColors.coral,
                  fontSize: 14,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Consumer<PaymentCardProvider>(
          builder: (context, cardProvider, child) {
            final defaultCard =
                cardProvider.cards.isNotEmpty
                    ? cardProvider.cards.firstWhere(
                      (card) => card.isDefault,
                      orElse: () => cardProvider.cards.first,
                    )
                    : null;

            if (defaultCard == null) {
              return _buildCompactNoCardWidget();
            }

            return _buildCompactPaymentCard(defaultCard, size);
          },
        ),
      ],
    );
  }

  Widget _buildCompactNoCardWidget() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.coral.withOpacity(0.3)),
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
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
                Text(
                  'Please add a payment card to continue',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.gray,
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

  Widget _buildCompactPaymentCard(dynamic defaultCard, Size size) {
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
            color: AppColors.darkGreen.withOpacity(0.2),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.credit_card_rounded, color: Colors.white, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '**** **** **** ${defaultCard.cardNumber.substring(defaultCard.cardNumber.length - 4)}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    letterSpacing: 1.0,
                    fontFamily: 'Outfit-SemiBold',
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      defaultCard.cardHolderName.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        fontFamily: 'Outfit-Medium',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(width: size.width * 0.05),
                    Text(
                      "EXP: ${defaultCard.expiryDate}",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: size.width * 0.05),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'DEFAULT',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 10,
                fontFamily: 'Outfit-Bold',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactPaymentSummarySection(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.turquoise.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                color: AppColors.turquoise,
                size: 16,
              ),
            ),
            SizedBox(width: 8),
            Text(
              'Payment Summary',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-SemiBold',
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
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.navy.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Essential Criminal Package',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.navy,
                        fontFamily: 'Outfit-SemiBold',
                      ),
                    ),
                  ),
                  Spacer(),
                  Text(
                    '\$40.00',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.neutralGray,
                      fontFamily: 'Outfit-Regular',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Divider(color: AppColors.neutralBeige, thickness: 1, height: 1),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Amount',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-SemiBold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '\$40.00',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-Bold',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompactCouponSection(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.yellow.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: SvgPicture.asset(
                'assets/icons/coupon.svg',
                height: 16,
                color: AppColors.yellow,
              ),
            ),
            SizedBox(width: 8),
            Text(
              'Coupon Code',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: _couponController,
            decoration: InputDecoration(
              hintText: 'Enter coupon code (optional)',
              hintStyle: TextStyle(
                color: AppColors.gray,
                fontFamily: 'Outfit-Regular',
                fontSize: 14,
              ),
              prefixIcon: Icon(
                Icons.local_offer_rounded,
                color: AppColors.yellow,
                size: 20,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            style: TextStyle(fontFamily: 'Outfit-Regular', fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactSuccessMessage(Size size) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.green, AppColors.lightGreen.withOpacity(0.3)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGreen.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.check_circle_rounded,
              color: AppColors.mediumGreen,
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile Completed Successfully!',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Complete the background check to finish your account setup.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.neutralGray,
                    fontFamily: 'Outfit-Regular',
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionSection(Size size) {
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
              Container(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed:
                      (!hasCard || _isBackgroundCheckLoading)
                          ? null
                          : () => _runBackgroundCheckFlow(context, size),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        hasCard ? AppColors.primaryButton : AppColors.gray,
                    disabledBackgroundColor: AppColors.gray.withOpacity(0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: hasCard ? 4 : 0,
                    shadowColor: AppColors.primaryButton.withOpacity(0.3),
                  ),
                  child:
                      _isBackgroundCheckLoading
                          ? Row(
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
                          )
                          : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.security_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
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
                          ),
                ),
              ),
              if (!hasCard) ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.coral.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_rounded,
                        color: AppColors.coral,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Please add a payment method to continue',
                          style: TextStyle(
                            color: AppColors.coral,
                            fontSize: 14,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showPaymentMethodModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => _PaymentMethodBottomSheet(
            showAddCardBottomSheet: showAddCardBottomSheet,
          ),
    );
  }

  void showAddCardBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: AddCardBottomSheet(parentContext: context),
        );
      },
    );
  }

  Future<void> _runBackgroundCheckFlow(BuildContext context, Size size) async {
    setState(() {
      _isBackgroundCheckLoading = true;
    });

    final authService = AuthService();
    final result = await authService.runBackgroundCheck();

    setState(() {
      _isBackgroundCheckLoading = false;
    });

    if (result['success'] == true) {
      final data = result['data'];
      final formUrl = data['invitation']['invitation_url'];
      _showBackgroundCheckDialog(context, formUrl, size);
    } else {
      _showErrorDialog(
        context,
        result['message'] ?? 'Failed to run background check.',
      );
    }
  }

  void _showBackgroundCheckDialog(
    BuildContext context,
    String formUrl,
    Size size,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.mediumGreen.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mark_email_read_rounded,
                      color: AppColors.mediumGreen,
                      size: 48,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "Email Sent Successfully!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 24,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "We've sent you an email with instructions to complete your background check. You can also open the form directly.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.neutralGray,
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 24),
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed:
                              formUrl.isNotEmpty
                                  ? () =>
                                      _openBackgroundCheckForm(context, formUrl)
                                  : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryButton,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.open_in_new_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Open Background Check Form',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'Outfit-SemiBold',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => _navigateToCheckrPending(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.darkGreen,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            'Continue',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Outfit-SemiBold',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_rounded, color: AppColors.coral, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Error',
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.neutralGray,
                    ),
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coral,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Outfit-SemiBold',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _openBackgroundCheckForm(
    BuildContext context,
    String formUrl,
  ) async {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const CheckrPendingScreen()),
    );

    final uri = Uri.parse(formUrl);
    bool launched = false;

    if (await canLaunchUrl(uri)) {
      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}

      if (!launched) {
        try {
          launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
        } catch (_) {}
      }
    }

    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open the link. Please check your email for instructions.',
          ),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _navigateToCheckrPending(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const CheckrPendingScreen()),
    );
  }
}

class _PaymentMethodBottomSheet extends StatefulWidget {
  final void Function(BuildContext) showAddCardBottomSheet;

  const _PaymentMethodBottomSheet({required this.showAddCardBottomSheet});

  @override
  _PaymentMethodBottomSheetState createState() =>
      _PaymentMethodBottomSheetState();
}

class _PaymentMethodBottomSheetState extends State<_PaymentMethodBottomSheet> {
  String? selectedCardId;

  @override
  void initState() {
    super.initState();
    final cardProvider = Provider.of<PaymentCardProvider>(
      context,
      listen: false,
    );
    selectedCardId =
        cardProvider.cards.isNotEmpty
            ? cardProvider.cards
                .firstWhere(
                  (c) => c.isDefault,
                  orElse: () => cardProvider.cards.first,
                )
                .id
            : null;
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
                          Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.neutralBeige,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.credit_card_off_rounded,
                                  color: AppColors.gray,
                                  size: 48,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No cards found',
                                  style: TextStyle(
                                    color: AppColors.neutralGray,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-SemiBold',
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Please add a card to continue',
                                  style: TextStyle(
                                    color: AppColors.gray,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Regular',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          ...cardProvider.cards
                              .map((card) => _buildCardOption(card))
                              .toList(),
                        ],
                        SizedBox(height: 16),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed:
                                () => widget.showAddCardBottomSheet(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.lightGreen.withOpacity(
                                0.2,
                              ),
                              foregroundColor: AppColors.mediumGreen,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: AppColors.lightGreen,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_rounded, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Add New Card',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit-SemiBold',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (cardProvider.cards.isNotEmpty) ...[
                          SizedBox(height: 16),
                          Container(
                            padding: EdgeInsets.only(
                              bottom:
                                  MediaQuery.of(context).viewInsets.bottom + 24,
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
                                onPressed:
                                    selectedCardId == null ? null : _onContinue,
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
                          ),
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

  void _onContinue() {
    if (selectedCardId != null) {
      final cardProvider = Provider.of<PaymentCardProvider>(
        context,
        listen: false,
      );
      cardProvider.setDefaultCard(selectedCardId!);
      Navigator.pop(context);
    }
  }
}
