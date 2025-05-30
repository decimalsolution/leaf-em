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

class SitterOnboarding extends StatefulWidget {
  final String userType;

  const SitterOnboarding({super.key, required this.userType});

  @override
  _SitterOnboardingState createState() => _SitterOnboardingState();
}

class _SitterOnboardingState extends State<SitterOnboarding> {
  bool _isBackgroundCheckLoading = false;

  @override
  void initState() {
    super.initState();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    'Step 5:',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.darkGreen,
                      fontFamily: 'Unbounded-Bold',
                    ),
                  ),
                  SizedBox(width: size.width * 0.02),
                  Text(
                    'Background Check',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.lightGreen,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/icons/user-rounded.svg',
                      color: AppColors.lightGreen,
                      width: size.width * 0.06,
                    ),
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder:
                              (context) => SitterProfile(
                                userType: '',
                                isLimitedView: true,
                              ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
              child: ProgressDivider(userType: widget.userType, currentStep: 5),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(size.width * 0.03),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Complete your background \n check!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        color: AppColors.mediumGreen,
                        fontFamily: 'Unbounded-Medium',
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    Text(
                      "For everyone's peace of mind, all sitters need to complete a background check. You won't be able to start accepting appointments until this is completed and cleared. Thanks for doing your part to keep our community safe!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Outfit-Thin',
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: size.height * 0.03),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/wallet.svg',
                          height: size.height * 0.03,
                          color: AppColors.darkGreen,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          'Payment Method',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.mediumGreen,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                final double screenWidth =
                                    MediaQuery.of(context).size.width;
                                final double screenHeight =
                                    MediaQuery.of(context).size.height;
                                return buildPaymentMethodModal(
                                  context,
                                  screenWidth,
                                  screenHeight,
                                  showAddCardBottomSheet,
                                );
                              },
                            );
                          },
                          icon: Icon(
                            Icons.mode_edit_outline_outlined,
                            color: AppColors.coral,
                          ),
                        ),
                        SizedBox(width: size.width * 0.02),
                      ],
                    ),
                    SizedBox(height: size.height * 0.01),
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
                          return Card(
                            color: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ListTile(
                              titleAlignment: ListTileTitleAlignment.center,
                              title: Text(
                                'No card found',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'Outfit-Thin',
                                ),
                              ),
                            ),
                          );
                        }

                        return Container(
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(vertical: 4),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: [
                                AppColors.darkGreen,
                                AppColors.mediumGreen,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.darkGreen.withOpacity(0.15),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(
                                    Icons.credit_card,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              Text(
                                '**** **** **** ${defaultCard.cardNumber.substring(defaultCard.cardNumber.length - 4)}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  letterSpacing: 1.5,
                                  fontFamily: 'Outfit-Bold',
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    defaultCard.cardHolderName,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                  Text(
                                    defaultCard.expiryDate,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    SizedBox(height: size.height * 0.02),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/wallet.svg',
                          height: size.height * 0.03,
                          color: AppColors.darkGreen,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          'Payment Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.mediumGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: size.height * 0.01),
                    Card(
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Essential Criminal',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.mediumGreen,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: size.height * 0.01),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Checkr Package Fees',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Outfit-Thin',
                                  ),
                                ),
                                Text(
                                  '\$40.00',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Outfit-Thin',
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: size.height * 0.01),
                            Divider(color: AppColors.neutralGray, thickness: 1),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Outfit-Bold',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '\$40.00',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Outfit-Thin',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.015),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/coupon.svg',
                          height: size.height * 0.03,
                          color: AppColors.darkGreen,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          'Apply Coupon Code',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.mediumGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: size.height * 0.02),
                    CustomTextInput(
                      placeholder: 'Enter Coupon Code',
                      maxLines: 1,
                      keyboardType: TextInputType.text,
                    ),
                    SizedBox(height: size.height * 0.02),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.yellow),
                      ),
                      child: Text(
                        "You've Completed Your Profile Successfully take the Quiz to Complete Your Account Setup, If you want to edit or check your profile, you can go to the profile page.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
              child: Consumer<PaymentCardProvider>(
                builder: (context, cardProvider, child) {
                  final hasCard = cardProvider.cards.isNotEmpty;
                  return Column(
                    children: [
                      CustomButton(
                        text: 'RUN BACKGROUND CHECK',
                        isLoading: _isBackgroundCheckLoading,
                        onPressed:
                            (!hasCard || _isBackgroundCheckLoading)
                                ? null
                                : () => _runBackgroundCheckFlow(context, size),
                      ),
                      if (!hasCard)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Please add a payment card before running the background check.',
                            style: TextStyle(color: Colors.red, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: size.height * 0.02),
          ],
        ),
      ),
    );
  }

  void showAddCardBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return AddCardBottomSheet(parentContext: context);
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
      // Show dialog, then start polling automatically
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              contentPadding: EdgeInsets.all(size.width * 0.05),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(size.width * 0.05),
              ),
              backgroundColor: Colors.white,
              title: Column(
                children: [
                  Icon(
                    Icons.email,
                    color: Colors.green,
                    size: size.width * 0.135,
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    "Email Sent!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Text(
                "An email has been sent to you with instructions to complete your background check. You can also open the form directly.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
              actions: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            formUrl.isNotEmpty
                                ? () async {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              const CheckrPendingScreen(),
                                    ),
                                  );
                                  final uri = Uri.parse(formUrl);
                                  bool launched = false;
                                  if (await canLaunchUrl(uri)) {
                                    try {
                                      launched = await launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    } catch (_) {}
                                    if (!launched) {
                                      try {
                                        launched = await launchUrl(
                                          uri,
                                          mode: LaunchMode.platformDefault,
                                        );
                                      } catch (_) {}
                                    }
                                  }
                                  if (!launched) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Could not open the link. Please check your email for instructions.',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              size.width * 0.03,
                            ),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.05,
                            vertical: size.height * 0.015,
                          ),
                        ),
                        child: Text(
                          'Open Link',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const CheckrPendingScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              size.width * 0.03,
                            ),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.05,
                            vertical: size.height * 0.015,
                          ),
                        ),
                        child: Text(
                          'OK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
      );
    } else {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text('Error'),
              content: Text(
                result['message'] ?? 'Failed to run background check.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('OK'),
                ),
              ],
            ),
      );
    }
  }

  Widget buildPaymentMethodModal(
    BuildContext context,
    double screenWidth,
    double screenHeight,
    void Function(BuildContext) showAddCardBottomSheet,
  ) {
    final cardProvider = Provider.of<PaymentCardProvider>(
      context,
      listen: false,
    );
    String? selectedCardId =
        cardProvider.cards.isNotEmpty
            ? cardProvider.cards
                .firstWhere(
                  (c) => c.isDefault,
                  orElse: () => cardProvider.cards.first,
                )
                .id
            : null;
    return StatefulBuilder(
      builder: (context, setState) {
        return _PaymentMethodModalContent(
          screenWidth: screenWidth,
          screenHeight: screenHeight,
          showAddCardBottomSheet: showAddCardBottomSheet,
          selectedCardId: selectedCardId,
          onCardSelected: (id) {
            setState(() {
              selectedCardId = id;
            });
          },
          onContinue: () {
            if (selectedCardId != null) {
              cardProvider.setDefaultCard(selectedCardId!);
              Navigator.pop(context);
            }
          },
        );
      },
    );
  }
}

class _PaymentMethodModalContent extends StatelessWidget {
  final double screenWidth;
  final double screenHeight;
  final void Function(BuildContext) showAddCardBottomSheet;
  final String? selectedCardId;
  final ValueChanged<String> onCardSelected;
  final VoidCallback onContinue;

  const _PaymentMethodModalContent({
    required this.screenWidth,
    required this.screenHeight,
    required this.showAddCardBottomSheet,
    required this.selectedCardId,
    required this.onCardSelected,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.all(screenWidth * 0.02),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.05),
      ),
      backgroundColor: Colors.white,
      title: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Select Your Payment Method",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontFamily: 'Outfit',
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Consumer<PaymentCardProvider>(
            builder: (context, cardProvider, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (cardProvider.cards.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        'No cards found. Please add a card.',
                        style: TextStyle(color: Colors.red, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (cardProvider.cards.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: SingleChildScrollView(
                        child: Column(
                          children:
                              cardProvider.cards
                                  .map(
                                    (card) => GestureDetector(
                                      onTap: () => onCardSelected(card.id),
                                      child: Container(
                                        margin: EdgeInsets.symmetric(
                                          vertical: 4,
                                          horizontal: 0,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          vertical: 8,
                                          horizontal: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              selectedCardId == card.id
                                                  ? AppColors.lightGreen
                                                      .withOpacity(0.12)
                                                  : Colors.white,
                                          border: Border.all(
                                            color:
                                                selectedCardId == card.id
                                                    ? AppColors.darkGreen
                                                    : Colors.grey[300]!,
                                            width:
                                                selectedCardId == card.id
                                                    ? 2
                                                    : 1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Radio<String>(
                                              value: card.id,
                                              groupValue: selectedCardId,
                                              onChanged:
                                                  (value) =>
                                                      onCardSelected(value!),
                                              activeColor: AppColors.darkGreen,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            SizedBox(width: 8),
                                            Icon(
                                              Icons.credit_card,
                                              color: AppColors.darkGreen,
                                              size: 22,
                                            ),
                                            SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          '**** **** **** ${card.cardNumber.substring(card.cardNumber.length - 4)}',
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 15,
                                                            color:
                                                                AppColors
                                                                    .darkGreen,
                                                          ),
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                          maxLines: 1,
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        card.expiryDate,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey,
                                                        ),
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                        maxLines: 1,
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 2),
                                                  Text(
                                                    card.cardHolderName,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.black87,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                        ),
                      ),
                    ),
                  SizedBox(height: 12),
                  CustomButton(
                    text: '+ ADD NEW CARD',
                    onPressed: () {
                      showAddCardBottomSheet(context);
                    },
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: SizedBox(
                      width: screenWidth * 0.9,
                      height: screenHeight * 0.05,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColors.darkGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.01,
                            ),
                          ),
                        ),
                        onPressed: selectedCardId == null ? null : onContinue,
                        child: Text(
                          "CONTINUE",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'Outfit-Bold',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
