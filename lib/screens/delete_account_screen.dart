import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/services/app_initializer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/services/logout_service.dart';

class DeleteAccountScreen extends StatefulWidget {
  final bool isParent;

  const DeleteAccountScreen({super.key, required this.isParent});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();

  late AnimationController _fadeController;
  late AnimationController _progressController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _progressAnimation;

  int _currentStep = 0;
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String? _passwordError;
  bool _hasAgreedToTerms = false;

  final List<String> _deleteReasons = [
    'No longer need the service',
    'Found a better alternative',
    'Privacy concerns',
    'Too expensive',
    'Technical issues',
    'Poor customer support',
    'Other',
  ];

  String? _selectedReason;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _passwordController.addListener(() {
      setState(() {});
    });
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
    _updateProgress();
  }

  void _updateProgress() {
    _progressController.animateTo((_currentStep + 1) / 3);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _progressController.dispose();
    _pageController.dispose();
    _passwordController.dispose();
    _reasonController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
      _updateProgress();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _updateProgress();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<bool> _verifyPassword() async {
    setState(() {
      _isLoading = true;
      _passwordError = null;
    });

    final isValid = await AuthService().verifyPassword(
      _passwordController.text,
    );

    if (!isValid) {
      setState(() {
        _passwordError = 'Incorrect password';
        _isLoading = false;
      });
      return false;
    }

    setState(() {
      _isLoading = false;
    });
    return true;
  }

  Future<void> _deleteAccount() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await AuthService().deleteAccount(
        password: _passwordController.text,
        deletionReason: _reasonController.text,
      );
      if (result['success'] == true) {
        await LogoutService.logout(context);
        // No need to call _showSuccessDialog() or clear state here, LogoutService handles navigation and cleanup
        return;
      } else {
        if (mounted) {
          _showErrorSnackBar(
            result['message'] ?? 'Failed to delete account. Please try again.',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to delete account. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.lightGreen, AppColors.mediumGreen],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Account Deleted',
                    style: TextStyle(
                      fontSize: 24,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your account has been successfully deleted. We\'re sorry to see you go!',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.darkGray,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const SignIn(userType: ''),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.lightGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-SemiBold',
                          color: Colors.white,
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

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Medium',
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.coral,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildWarningCard({
    required Widget child,
    Color? backgroundColor,
    Color? borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.coral.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor ?? AppColors.coral.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        children: [
          Row(
            children: [
              for (int i = 0; i < 3; i++) ...[
                Expanded(
                  child: AnimatedBuilder(
                    animation: _progressAnimation,
                    builder: (context, child) {
                      final isActive = i <= _currentStep;

                      return Container(
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          gradient:
                              isActive
                                  ? LinearGradient(
                                    colors: [
                                      AppColors.lightGreen,
                                      AppColors.mediumGreen,
                                    ],
                                  )
                                  : null,
                          color: isActive ? null : Colors.grey.withOpacity(0.2),
                        ),
                      );
                    },
                  ),
                ),
                if (i < 2) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepLabel('Verify', 0),
              _buildStepLabel('Reason', 1),
              _buildStepLabel('Confirm', 2),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepLabel(String label, int step) {
    final isActive = step == _currentStep;
    final isCompleted = step < _currentStep;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color:
            isActive
                ? AppColors.lightGreen.withOpacity(0.1)
                : isCompleted
                ? AppColors.mediumGreen.withOpacity(0.1)
                : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'Outfit-SemiBold',
          color:
              isActive
                  ? AppColors.lightGreen
                  : isCompleted
                  ? AppColors.mediumGreen
                  : AppColors.gray,
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    Widget? suffixIcon,
    Widget? prefixIcon,
    String? errorText,
    int maxLines = 1,
    VoidCallback? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  errorText != null
                      ? AppColors.coral
                      : AppColors.gray.withOpacity(0.3),
              width: errorText != null ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            maxLines: maxLines,
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color: AppColors.gray,
                fontFamily: 'Outfit-Regular',
              ),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(20),
            ),
            onChanged: onChanged != null ? (_) => onChanged() : null,
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.error_outline, size: 16, color: AppColors.coral),
              const SizedBox(width: 8),
              Text(
                errorText,
                style: TextStyle(
                  color: AppColors.coral,
                  fontSize: 14,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.darkGreen,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Delete Account',
                    style: TextStyle(
                      fontSize: 24,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            ),

            // Progress Indicator
            _buildProgressIndicator(),

            // Content
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildPasswordStep(size),
                    _buildReasonStep(size),
                    _buildConfirmationStep(size),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordStep(Size size) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Warning Card - Keep this as a card since it's important
          _buildWarningCard(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.coral.withOpacity(0.1),
                        AppColors.coral.withOpacity(0.05),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.coral,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'This action is permanent',
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.coral,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'All your data will be permanently deleted and cannot be recovered.',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.darkGray,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Section Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.darkGreen, AppColors.mediumGreen],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.security,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Verify Your Password',
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Please enter your current password to continue.',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Regular',
              color: AppColors.darkGray,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 24),

          // Password Input
          _buildInputField(
            controller: _passwordController,
            hintText: 'Enter your password',
            obscureText: !_isPasswordVisible,
            prefixIcon: Icon(
              Icons.lock_outline,
              color: AppColors.mediumGreen,
              size: 20,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.gray,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            errorText: _passwordError,
          ),

          const SizedBox(height: 40),

          // Continue Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed:
                  _isLoading || _passwordController.text.isEmpty
                      ? null
                      : () async {
                        if (await _verifyPassword()) {
                          _nextStep();
                        }
                      },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                disabledBackgroundColor: AppColors.gray.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child:
                  _isLoading
                      ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : const Text(
                        'Verify Password',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-SemiBold',
                          color: Colors.white,
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonStep(Size size) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Header Section
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.lightGreen.withOpacity(0.2),
                        AppColors.mediumGreen.withOpacity(0.1),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.help_outline,
                    color: AppColors.mediumGreen,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Help Us Improve',
                  style: TextStyle(
                    fontSize: 24,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'We\'d love to know why you\'re leaving. Your feedback helps us improve ${widget.isParent ? 'Leaf\'Em' : 'our service'} for everyone.',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.darkGray,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Reason Selection
          Text(
            'Why are you deleting your account?',
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 20),

          // Reason Options
          ...(_deleteReasons.map((reason) {
            final isSelected = _selectedReason == reason;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color:
                    isSelected
                        ? AppColors.lightGreen.withOpacity(0.1)
                        : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isSelected
                          ? AppColors.lightGreen.withOpacity(0.4)
                          : AppColors.gray.withOpacity(0.2),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: RadioListTile<String>(
                title: Text(
                  reason,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.darkGreen,
                  ),
                ),
                value: reason,
                groupValue: _selectedReason,
                activeColor: AppColors.lightGreen,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                onChanged: (value) {
                  setState(() {
                    _selectedReason = value;
                  });
                },
              ),
            );
          })),

          const SizedBox(height: 32),

          // Additional Comments
          Text(
            'Additional comments (optional)',
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 16),

          _buildInputField(
            controller: _reasonController,
            hintText: 'Tell us more about your experience...',
            maxLines: 4,
          ),

          const SizedBox(height: 40),

          // Navigation Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    onPressed: _previousStep,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.gray),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Back',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.gray,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-SemiBold',
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationStep(Size size) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Final Warning - Keep as card since it's critical
          _buildWarningCard(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.coral.withOpacity(0.1),
                        AppColors.coral.withOpacity(0.05),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.coral,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Final Warning',
                  style: TextStyle(
                    fontSize: 22,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.coral,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'This action cannot be undone. All your data will be permanently deleted. If you are both a Plant Parent and a Plant Sitter, all of the following will be deleted:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.darkGray,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Warning items
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWarningItem('Profile information (for both roles)'),
                    _buildWarningItem(
                      'Plants and appointments (as a Plant Parent)',
                    ),
                    _buildWarningItem(
                      'Service history and earnings (as a Plant Sitter)',
                    ),
                    _buildWarningItem('Payment history (for both roles)'),
                    _buildWarningItem('Messages and reviews (for both roles)'),
                    _buildWarningItem('All account settings (for both roles)'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Confirmation Input
          Text(
            'Type "DELETE" to confirm',
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'To proceed with deleting your account, please type "DELETE" below.',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Regular',
              color: AppColors.darkGray,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),

          _buildInputField(
            controller: _confirmationController,
            hintText: 'Type "DELETE" here',
            onChanged: () => setState(() {}),
          ),

          const SizedBox(height: 32),

          // Terms Agreement
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.gray.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Transform.scale(
                  scale: 1.2,
                  child: Checkbox(
                    value: _hasAgreedToTerms,
                    activeColor: AppColors.coral,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _hasAgreedToTerms = value ?? false;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'I understand that this action is permanent and cannot be undone. I want to delete my account and all associated data.',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.darkGray,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Navigation Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    onPressed: _previousStep,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.gray),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Back',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.gray,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed:
                        _isLoading ||
                                _confirmationController.text.toUpperCase() !=
                                    'DELETE' ||
                                !_hasAgreedToTerms
                            ? null
                            : _deleteAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      disabledBackgroundColor: AppColors.gray.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child:
                        _isLoading
                            ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : const Text(
                              'Delete Account',
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Outfit-SemiBold',
                                color: Colors.white,
                              ),
                            ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWarningItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.coral,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.darkGray,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
