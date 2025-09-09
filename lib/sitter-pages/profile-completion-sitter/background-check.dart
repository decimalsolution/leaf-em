import 'dart:async';

import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-screen.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/profile_progress_header.dart';
import 'package:provider/provider.dart';

import 'package:leaf_em/screens/main-navigation.dart';

// Import extracted components
import 'package:leaf_em/sitter-pages/profile-completion-sitter/widgets/hero_section.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/widgets/payment_method_section.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/widgets/payment_summary_section.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/widgets/coupon_section.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/widgets/bottom_action_section.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/widgets/payment_method_bottom_sheet.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/checkr-pending-screen.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/dialogs/background_check_dialog.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/dialogs/error_dialog.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/dialogs/loading_dialog.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/services/pricing_service.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/models/pricing_data.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/models/user_status.dart';
import 'package:url_launcher/url_launcher.dart';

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
  String? _selectedCardId; // Track the user's selected card

  // Pricing state variables
  PricingData? _pricingData;
  bool _isPricingLoading = true;
  String? _pricingError;

  // User status variables
  UserStatus _userStatus = UserStatus.unknown;
  bool _isUserStatusLoading = true;

  // Services
  final PricingService _pricingService = PricingService();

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

    // Fetch checkr pricing configuration
    Future.microtask(() {
      fetchCheckrPricing();
    });

    // Fetch user data to check status
    Future.microtask(() {
      fetchUserStatus();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> fetchProgress() async {
    final authService = AuthService();
    return await authService.fetchSetupProgress();
  }

  Future<void> fetchUserStatus() async {
    setState(() {
      _isUserStatusLoading = true;
    });

    try {
      final authService = AuthService();
      final result = await authService.getMe();

      if (result['success'] == true && result['data'] != null) {
        setState(() {
          _userStatus = UserStatus.fromString(result['data']['status']);
          _isUserStatusLoading = false;
        });
      } else {
        setState(() {
          _userStatus = UserStatus.unknown;
          _isUserStatusLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching user status: $e');
      setState(() {
        _userStatus = UserStatus.unknown;
        _isUserStatusLoading = false;
      });
    }
  }

  Future<void> fetchCheckrPricing() async {
    setState(() {
      _isPricingLoading = true;
      _pricingError = null;
    });

    final result = await _pricingService.fetchCheckrPricing();

    setState(() {
      if (result.isSuccess) {
        _pricingData = result.data;
        _pricingError = null;
      } else {
        _pricingData = null;
        _pricingError = result.error;
      }
      _isPricingLoading = false;
    });
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LoadingDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(140),
        child: SafeArea(
          child: ProfileProgressHeader(
            onBack: () {
              Navigator.of(context).pop();
            },
            userType: widget.userType,
            currentStep: 5,
            totalSteps: 5,
            stepTitle: 'Background Check',
            onProfileTap: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder:
                      (context) => SitterProfile(
                        isLimitedView: true,
                        allowBackNavigation: true,
                      ),
                ),
              );
            },
            onSkip: () async {
              _showLoadingDialog();

              // Fetch setup progress
              final progressResult = await fetchProgress();
              List<String> completedSteps = [];
              bool hasTakenQuiz = false;
              if (progressResult['success'] == true &&
                  progressResult['data'] != null) {
                completedSteps = List<String>.from(
                  progressResult['data']['completedSteps'] ??
                      progressResult['data'],
                );
                hasTakenQuiz = completedSteps.contains('quiz');
              }

              Navigator.of(context).pop(); // Close loading dialog

              if (hasTakenQuiz) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => MainScreen(initialIndex: 0),
                  ),
                );
              } else {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (context) => TestScreen()));
              }
            },
          ),
        ),
      ),
      body: SafeArea(
        child: SlideTransition(
          position: _slideAnimation,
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
                        HeroSection(
                          onDismiss:
                              () => setState(
                                () => _isHeroSectionDismissed = true,
                              ),
                        ),
                        SizedBox(height: 24),
                      ],

                      // Main Content Container
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Payment Method Section
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: PaymentMethodSection(
                                selectedCardId: _selectedCardId,
                                onEditPressed:
                                    () => _showPaymentMethodModal(context),
                              ),
                            ),

                            Divider(
                              color: AppColors.neutralBeige.withOpacity(0.5),
                            ),

                            // Payment Summary Section
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: PaymentSummarySection(
                                pricingData: _pricingData,
                                isLoading: _isPricingLoading,
                                error: _pricingError,
                                onRetry: fetchCheckrPricing,
                              ),
                            ),

                            Divider(
                              color: AppColors.neutralBeige.withOpacity(0.5),
                            ),

                            // Coupon Section
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: CouponSection(
                                couponController: _couponController,
                                onApplyPressed: () {
                                  // Apply coupon logic here
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24),

                      // Success Message
                      // _buildCompactSuccessMessage(size),

                      // SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom Action Section
              BottomActionSection(
                isUserStatusLoading: _isUserStatusLoading,
                isBackgroundCheckLoading: _isBackgroundCheckLoading,
                userStatus: _userStatus.name,
                onButtonPressed: _getButtonOnPressed(),
                onAddCardPressed: () => _showPaymentMethodModal(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentMethodModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => PaymentMethodBottomSheet(
            showAddCardBottomSheet: showAddCardBottomSheet,
            initialSelectedCardId: _selectedCardId,
            onCardSelected: (cardId) {
              setState(() {
                _selectedCardId = cardId;
              });
            },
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

    // Get the selected card ID from the PaymentCardProvider
    final cardProvider = Provider.of<PaymentCardProvider>(
      context,
      listen: false,
    );

    // Use the user's selected card if available, otherwise use default card
    String? cardIdToUse = _selectedCardId;
    if (cardIdToUse == null && cardProvider.cards.isNotEmpty) {
      final defaultCard = cardProvider.cards.firstWhere(
        (card) => card.isDefault,
        orElse: () => cardProvider.cards.first,
      );
      cardIdToUse = defaultCard.id;
    }

    final authService = AuthService();
    final result = await authService.runBackgroundCheck(cardId: cardIdToUse);

    setState(() {
      _isBackgroundCheckLoading = false;
    });

    if (result['success'] == true) {
      final data = result['data'];
      final formUrl = data['invitation']['invitation_url'];
      _showBackgroundCheckDialog(context, formUrl);
    } else {
      _showErrorDialog(
        context,
        result['message'] ?? 'Failed to run background check.',
      );
    }
  }

  void _showBackgroundCheckDialog(BuildContext context, String formUrl) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackgroundCheckDialog(formUrl: formUrl),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => ErrorDialog(message: message),
    );
  }

  // Button helper methods
  VoidCallback? _getButtonOnPressed() {
    if (_isUserStatusLoading || _isBackgroundCheckLoading) {
      return null;
    }

    if (_userStatus.isApproved) {
      return () => _skipBackgroundCheck();
    }

    return () => _runBackgroundCheckFlow(context, MediaQuery.of(context).size);
  }

  Future<void> _skipBackgroundCheck() async {
    _showLoadingDialog();

    // Fetch setup progress
    final progressResult = await fetchProgress();
    List<String> completedSteps = [];
    bool hasTakenQuiz = false;
    if (progressResult['success'] == true && progressResult['data'] != null) {
      completedSteps = List<String>.from(
        progressResult['data']['completedSteps'] ?? progressResult['data'],
      );
      hasTakenQuiz = completedSteps.contains('quiz');
    }

    Navigator.of(context).pop(); // Close loading dialog

    if (hasTakenQuiz) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => MainScreen(initialIndex: 0)),
      );
    } else {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => TestScreen()));
    }
  }
}
