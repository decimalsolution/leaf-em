import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/stripe_service.dart';
import 'package:leaf_em/screens/stripe_onboarding_webview.dart';
import 'package:url_launcher/url_launcher.dart';

class StripeAccount extends StatefulWidget {
  const StripeAccount({super.key});

  @override
  State<StripeAccount> createState() => _StripeAccountState();
}

class _StripeAccountState extends State<StripeAccount> {
  bool isConnected = false; // Simulate connection status
  bool isLoading = false;
  bool isCheckingStatus = false;
  final StripeService _stripeService = StripeService();

  @override
  void initState() {
    super.initState();
    _checkAccountStatus();
  }

  Future<void> _checkAccountStatus() async {
    setState(() {
      isCheckingStatus = true;
    });

    try {
      final result = await _stripeService.getAccountStatus();
      if (result['success'] && mounted) {
        setState(() {
          isConnected = result['data']['connected'] ?? false;
        });
      }
    } catch (e) {
      print('Error checking account status: $e');
    } finally {
      if (mounted) {
        setState(() {
          isCheckingStatus = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.02,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Stripe Account',
          style: TextStyle(
            color: AppColors.cream,
            fontSize: 24,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: screenHeight * 0.015),

            // Title
            Text(
              'Payment Account',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.005),
            Text(
              'Connect your Stripe account to receive payments securely.',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Regular',
                color: AppColors.gray,
              ),
            ),

            SizedBox(height: screenHeight * 0.02),

            // Status Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(screenWidth * 0.04),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color:
                          isCheckingStatus
                              ? AppColors.gray
                              : (isConnected
                                  ? AppColors.lightGreen
                                  : AppColors.yellow),
                      shape: BoxShape.circle,
                    ),
                    child:
                        isCheckingStatus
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
                            : Icon(
                              isConnected ? Icons.check_circle : Icons.warning,
                              color: Colors.white,
                              size: 24,
                            ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCheckingStatus
                              ? 'Checking Status...'
                              : (isConnected ? 'Connected' : 'Not Connected'),
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Outfit-SemiBold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          isCheckingStatus
                              ? 'Verifying your account status'
                              : (isConnected
                                  ? 'Ready to receive payments'
                                  : 'Connect to start earning'),
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Regular',
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: screenHeight * 0.02),

            // Benefits Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(screenWidth * 0.04),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.star_rounded,
                          color: AppColors.mediumGreen,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Why Stripe?',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit-SemiBold',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildBenefitItem('💳', 'Accept all major payment methods'),
                  SizedBox(height: 8),
                  _buildBenefitItem('⚡', 'Fast and secure transactions'),
                  SizedBox(height: 8),
                  _buildBenefitItem('🌍', 'Trusted by millions worldwide'),
                ],
              ),
            ),

            SizedBox(height: screenHeight * 0.015),

            // Trust Indicators
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(screenWidth * 0.04),
              decoration: BoxDecoration(
                color: AppColors.sage.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.sage.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.security_rounded, color: AppColors.sage, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Bank-level security with 256-bit SSL encryption',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Action Button
            Container(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed:
                    (isLoading || isCheckingStatus)
                        ? null
                        : _handleStripeAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButton,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child:
                    isLoading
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
                          isConnected
                              ? 'TAKE ME TO STRIPE'
                              : 'CONNECT STRIPE ACCOUNT',
                          style: const TextStyle(
                            fontFamily: 'Outfit-Bold',
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
              ),
            ),

            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
              color: AppColors.darkGreen,
            ),
          ),
        ),
      ],
    );
  }

  void _handleStripeAction() async {
    if (isConnected) {
      // If already connected, open stripe.com in external browser
      _openStripeInBrowser();
    } else {
      // If not connected, start onboarding
      _startOnboarding();
    }
  }

  void _startOnboarding() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await _stripeService.getOnboardingLink();

      if (result['success'] && mounted) {
        final onboardingUrl = result['data']['url'] ?? result['data']['link'];

        if (onboardingUrl != null) {
          // Navigate to webview
          final success = await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) =>
                      StripeOnboardingWebView(onboardingUrl: onboardingUrl),
            ),
          );

          // If onboarding was successful, refresh the status
          if (success == true) {
            await _checkAccountStatus();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Stripe account connected successfully!',
                    style: const TextStyle(fontFamily: 'Outfit-Medium'),
                  ),
                  backgroundColor: AppColors.lightGreen,
                ),
              );
            }
          }
        } else {
          _showErrorMessage('Invalid onboarding link received');
        }
      } else {
        _showErrorMessage(result['message'] ?? 'Failed to get onboarding link');
      }
    } catch (e) {
      _showErrorMessage('Network error. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _openManageAccount() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await _stripeService.getDashboardLink();

      if (result['success'] && mounted) {
        final dashboardUrl = result['data']['link'] ?? result['data']['url'];

        if (dashboardUrl != null) {
          // Navigate to webview for account management
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) =>
                      StripeOnboardingWebView(onboardingUrl: dashboardUrl),
            ),
          );
        } else {
          _showErrorMessage('Unable to access account dashboard');
        }
      } else {
        _showErrorMessage(result['message'] ?? 'Failed to access account');
      }
    } catch (e) {
      _showErrorMessage('Network error. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _openStripeInBrowser() async {
    const url = 'https://stripe.com';
    // ignore: use_build_context_synchronously
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      _showErrorMessage('Could not open Stripe website');
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontFamily: 'Outfit-Medium'),
          ),
          backgroundColor: AppColors.coral,
        ),
      );
    }
  }
}
