import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class CheckrPendingScreen extends StatefulWidget {
  final bool isExpired;
  final bool isResending;
  // final VoidCallback? onResend;
  final String? formUrl;
  // final VoidCallback? onRefresh;
  final bool isRefreshing;
  final bool isAlreadyApproved;

  const CheckrPendingScreen({
    super.key,
    this.isExpired = false,
    this.isResending = false,
    // this.onResend,
    this.formUrl,
    // this.onRefresh,
    this.isRefreshing = false,
    this.isAlreadyApproved = false,
  });

  @override
  State<CheckrPendingScreen> createState() => _CheckrPendingScreenState();
}

class _CheckrPendingScreenState extends State<CheckrPendingScreen> {
  Timer? _pollingTimer;
  bool _isPolling = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    if (widget.isAlreadyApproved) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showResultDialog(
            context,
            isApproved: true,
            onContinue: () {
              Navigator.of(context).pop();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => TestScreen()));
            },
          );
        }
      });
    } else {
      _startPolling();
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  List<String> getRequiredSteps() {
    return [
      'personal_info',
      'service_area',
      'experience',
      'leaf_em_service',
      'card',
      'quiz',
    ];
  }

  bool hasCompletedAllSteps(List<String> completedSteps) {
    final requiredSteps = getRequiredSteps();
    return requiredSteps.every((step) => completedSteps.contains(step));
  }

  Future<Map<String, dynamic>> fetchProgress() async {
    final authService = AuthService();
    return await authService.fetchSetupProgress();
  }

  void _showResultDialog(
    BuildContext context, {
    required bool isApproved,
    required VoidCallback onContinue,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  isApproved
                      ? 'assets/images/successforgot.png'
                      : 'assets/images/remove-plant-illustration.png',
                  width: screenWidth * 0.3,
                  height: screenHeight * 0.18,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  isApproved
                      ? 'Background Check Approved!'
                      : 'Background Check Declined',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isApproved ? AppColors.mediumGreen : Colors.red,
                    fontSize: 20,
                    fontFamily: 'Unbounded-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  isApproved
                      ? 'Congratulations! Your background check has been accepted.'
                      : 'Unfortunately, your background check has been declined.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontFamily: 'Outfit-Regular',
                  ),
                ),
                if (isApproved) ...[
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Take a quiz to complete your account.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.mediumGreen,
                      fontSize: 15,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                ],
                SizedBox(height: screenHeight * 0.03),
                ElevatedButton(
                  onPressed: onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'CONTINUE TO QUIZ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _startPolling() {
    if (_isPolling) return;
    _isPolling = true;
    _pollingTimer = Timer.periodic(Duration(seconds: 3), (timer) async {
      final authService = AuthService();
      final result = await authService.getCheckrStatus();
      if (result['success'] == true) {
        final status = result['data']['status']?.toString()?.toLowerCase();
        if (status == 'accepted' || status == 'approved') {
          timer.cancel();
          _isPolling = false;

          // Fetch setup progress
          final progressResult = await fetchProgress();
          List<String> completedSteps = [];
          bool hasTakenQuiz = false;
          bool allCompleted = false;
          if (progressResult['success'] == true &&
              progressResult['data'] != null) {
            completedSteps = List<String>.from(
              progressResult['data']['completedSteps'] ??
                  progressResult['data'],
            );
            hasTakenQuiz = completedSteps.contains('quiz');
            allCompleted = hasCompletedAllSteps(completedSteps);
          }

          if (context.mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder:
                  (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        MediaQuery.of(context).size.width * 0.03,
                      ),
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/successforgot.png',
                          width: MediaQuery.of(context).size.width * 0.3,
                          height: MediaQuery.of(context).size.height * 0.18,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.02,
                        ),
                        Text(
                          'Background Check Approved!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.mediumGreen,
                            fontSize: 20,
                            fontFamily: 'Unbounded-Bold',
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.01,
                        ),
                        Text(
                          hasTakenQuiz && allCompleted
                              ? 'Congratulations! Your background check has been accepted. You\'re all set!'
                              : hasTakenQuiz
                              ? 'Congratulations! Your background check has been accepted. Complete remaining onboarding steps.'
                              : 'Congratulations! Your background check has been accepted.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Outfit-Regular',
                          ),
                        ),
                        if (!hasTakenQuiz) ...[
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.01,
                          ),
                          Text(
                            'Take a quiz to complete your account.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.mediumGreen,
                              fontSize: 15,
                              fontFamily: 'Outfit-Bold',
                            ),
                          ),
                        ],
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.03,
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            if (hasTakenQuiz) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder:
                                      (context) => MainScreen(initialIndex: 0),
                                ),
                              );
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => TestScreen(),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryButton,
                            minimumSize: Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            hasTakenQuiz
                                ? 'GO TO DASHBOARD'
                                : 'CONTINUE TO QUIZ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Outfit-Bold',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            );
          }
        } else if (status == 'rejected' || status == 'declined') {
          timer.cancel();
          _isPolling = false;
          if (context.mounted) {
            _showResultDialog(
              context,
              isApproved: false,
              onContinue: () {
                Navigator.of(context).pop();
              },
            );
          }
        }
      }
    });
  }

  Future<void> onResend() async {
    final authService = AuthService();
    final result = await authService.resendCheckrInvitation();
    if (result['success'] == true) {
      print('Invitation resent successfully');
    }
  }

  Future<void> onRefresh() async {
    setState(() {
      _isRefreshing = true;
    });
    final authService = AuthService();
    final result = await authService.getCheckrStatus();
    if (result['success'] == true) {
      final status = result['data']['status']?.toString()?.toLowerCase();
      if (status == 'accepted' || status == 'approved') {
        if (context.mounted) {
          _showResultDialog(
            context,
            isApproved: true,
            onContinue: () {
              Navigator.of(context).pop();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => TestScreen()));
            },
          );
        }
      } else if (status == 'rejected' || status == 'declined') {
        if (context.mounted) {
          _showResultDialog(
            context,
            isApproved: false,
            onContinue: () {
              Navigator.of(context).pop();
            },
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Status Refreshed. You will be notified as soon as a decision is made.',
              textAlign: TextAlign.center,
            ),
            backgroundColor: AppColors.mediumGreen,
          ),
        );
      }
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.04,
                    vertical: size.height * 0.01,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(), // Placeholder for alignment
                      IconButton(
                        icon: SvgPicture.asset(
                          'assets/icons/user-rounded.svg',
                          color: AppColors.lightGreen,
                          width: size.width * 0.06,
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => SitterProfile(
                                    isLimitedView: true,
                                    allowBackNavigation: true,
                                  ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.1,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.mediumGreen,
                            ),
                          ),
                          SizedBox(height: size.height * 0.04),
                          Text(
                            widget.isExpired
                                ? 'Your background check invitation has expired.'
                                : 'Your background check is under review.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.mediumGreen,
                              fontFamily: 'Unbounded-Medium',
                            ),
                          ),
                          SizedBox(height: size.height * 0.02),
                          Text(
                            widget.isExpired
                                ? 'Please resend the invitation to continue your background check.'
                                : 'Please wait while we review your information. You will be notified as soon as a decision is made.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.darkGreen,
                              fontFamily: 'Outfit-Regular',
                            ),
                          ),
                          if (widget.formUrl != null &&
                              widget.formUrl!.isNotEmpty) ...[
                            SizedBox(height: size.height * 0.04),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed:
                                    widget.isResending || widget.isRefreshing
                                        ? null
                                        : () async {
                                          if (await canLaunchUrl(
                                            Uri.parse(widget.formUrl!),
                                          )) {
                                            await launchUrl(
                                              Uri.parse(widget.formUrl!),
                                              mode:
                                                  LaunchMode
                                                      .externalApplication,
                                            );
                                          }
                                        },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryButton,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: size.height * 0.018,
                                  ),
                                ),
                                child: Text(
                                  'Open Background Check',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Bold',
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (widget.isExpired) ...[
                            SizedBox(height: size.height * 0.02),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: widget.isResending ? null : onResend,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryButton,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: size.height * 0.018,
                                  ),
                                ),
                                child:
                                    widget.isResending
                                        ? SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                        : Text(
                                          'Resend Invitation',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontFamily: 'Outfit-Bold',
                                          ),
                                        ),
                              ),
                            ),
                          ],
                          SizedBox(height: size.height * 0.02),
                          if (!widget.isExpired) ...[
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed:
                                    widget.isRefreshing ? null : onRefresh,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.darkGreen,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: size.height * 0.018,
                                  ),
                                ),
                                child:
                                    widget.isRefreshing || _isRefreshing
                                        ? SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                        : Text(
                                          'Refresh Status',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontFamily: 'Outfit-Bold',
                                          ),
                                        ),
                              ),
                            ),
                            SizedBox(height: size.height * 0.02),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () async {
                                const supportEmail = 'support@leafemapp.com';
                                final mailto =
                                    'mailto:$supportEmail?subject=Background%20Check%20Support';
                                if (await canLaunchUrl(Uri.parse(mailto))) {
                                  await launchUrl(Uri.parse(mailto));
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: AppColors.mediumGreen),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: size.height * 0.018,
                                ),
                              ),
                              child: Text(
                                'Contact Support',
                                style: TextStyle(
                                  color: AppColors.mediumGreen,
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Bold',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
