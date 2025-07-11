import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/forgot-password-flow/create-new-pass.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/services/auth_service.dart';

class ConfirmCodeScreen extends StatefulWidget {
  final String email;

  const ConfirmCodeScreen({super.key, required this.email});

  @override
  _ConfirmCodeScreenState createState() => _ConfirmCodeScreenState();
}

class _ConfirmCodeScreenState extends State<ConfirmCodeScreen> {
  final List<TextEditingController> controllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> focusNodes = List.generate(4, (_) => FocusNode());
  int focusedIndex = -1;

  int minutes = 0;
  int seconds = 59;
  bool isTimerRunning = true;
  Timer? countdownTimer;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startTimer();

    for (int i = 0; i < focusNodes.length; i++) {
      focusNodes[i].addListener(() {
        if (focusNodes[i].hasFocus) {
          setState(() => focusedIndex = i);
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(focusNodes[0]);
    });
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    for (int i = 0; i < 4; i++) {
      controllers[i].dispose();
      focusNodes[i].dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    countdownTimer?.cancel();
    countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (seconds > 0) {
          seconds--;
        } else if (minutes > 0) {
          minutes--;
          seconds = 59;
        } else {
          isTimerRunning = false;
          timer.cancel();
        }
      });
    });
  }

  void _resetTimer() {
    setState(() {
      minutes = 0;
      seconds = 59;
      isTimerRunning = true;
    });
    _startTimer();
  }

  bool _isCodeComplete() {
    return controllers.every((c) => c.text.isNotEmpty);
  }

  Future<void> _verifyCode() async {
    setState(() => _isLoading = true);
    final code = controllers.map((c) => c.text).join();
    final authService = AuthService();
    final result = await authService.verifyResetCode(widget.email, code);
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (result['success'] == true) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CreatePasswordScreen(email: widget.email),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Verification failed'),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _resendResetCode() async {
    setState(() => _isLoading = true);
    final authService = AuthService();
    final result = await authService.resendResetCode(widget.email);
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (result['success'] == true) {
      _resetTimer();
      for (var c in controllers) c.clear();
      FocusScope.of(context).requestFocus(focusNodes[0]);
      setState(() {});
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['message'] ??
              (result['success'] == true
                  ? 'Code has been resent successfully'
                  : 'Failed to resend code'),
        ),
        backgroundColor:
            result['success'] == true ? AppColors.mediumGreen : AppColors.coral,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.darkGreen,
              size: 20,
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Image.asset(
                      'assets/icons/leaf-circle.png',
                      height: screenHeight * 0.12,
                    ),
                    SizedBox(height: screenHeight * 0.03),

                    // Title
                    Text(
                      'Enter Verification Code',
                      style: TextStyle(
                        fontSize: 24,
                        color: AppColors.mediumGreen,
                        fontFamily: 'Unbounded-Bold',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),

                    // Description
                    Text(
                      'We\'ve sent a 4-digit verification code to',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.darkGray,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.005),
                    Text(
                      widget.email,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.mediumGreen,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.04),

                    // OTP Input Fields
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(4, (index) {
                        return Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  focusedIndex == index
                                      ? AppColors.mediumGreen
                                      : controllers[index].text.isNotEmpty
                                      ? AppColors.lightGreen
                                      : AppColors.darkGreen.withOpacity(0.3),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.white,
                            boxShadow: [
                              if (focusedIndex == index ||
                                  controllers[index].text.isNotEmpty)
                                BoxShadow(
                                  color: AppColors.mediumGreen.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                            ],
                          ),
                          child: TextField(
                            controller: controllers[index],
                            focusNode: focusNodes[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            textInputAction:
                                index < 3
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                            maxLength: 1,
                            showCursor: false,
                            decoration: InputDecoration(
                              counterText: '',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGreen,
                              fontFamily: 'Outfit-Bold',
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (value) {
                              if (value.length > 1) {
                                final chars = value.split('');
                                for (
                                  int i = 0;
                                  i < 4 && i < chars.length;
                                  i++
                                ) {
                                  controllers[i].text = chars[i];
                                }
                                FocusScope.of(context).unfocus();
                              } else if (value.isNotEmpty && index < 3) {
                                FocusScope.of(
                                  context,
                                ).requestFocus(focusNodes[index + 1]);
                              } else if (value.isEmpty && index > 0) {
                                FocusScope.of(
                                  context,
                                ).requestFocus(focusNodes[index - 1]);
                              }
                              setState(() {});
                            },
                            onTap: () {
                              if (controllers[index].text.isNotEmpty) {
                                controllers[index]
                                    .selection = TextSelection.fromPosition(
                                  TextPosition(
                                    offset: controllers[index].text.length,
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: screenHeight * 0.04),

                    // Verify Button
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child:
                          _isLoading
                              ? CircularProgressIndicator(
                                color: AppColors.primaryButton,
                              )
                              : ButtonAble(
                                text: 'VERIFY CODE',
                                onPressed:
                                    _isCodeComplete() ? _verifyCode : null,
                              ),
                    ),
                    SizedBox(height: screenHeight * 0.04),

                    // Timer Display
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (minutes == 0 && seconds < 10)
                                ? AppColors.coral.withOpacity(0.1)
                                : AppColors.lightGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            color:
                                (minutes == 0 && seconds < 10)
                                    ? AppColors.coral
                                    : AppColors.mediumGreen,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Resend code in ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              color:
                                  (minutes == 0 && seconds < 10)
                                      ? AppColors.coral
                                      : AppColors.mediumGreen,
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),

                    // Resend Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Didn\'t receive the code? ',
                          style: TextStyle(
                            color: AppColors.darkGray,
                            fontSize: 16,
                            fontFamily: 'Outfit-Regular',
                          ),
                        ),
                        GestureDetector(
                          onTap:
                              isTimerRunning
                                  ? null
                                  : () {
                                    _resendResetCode();
                                    for (var c in controllers) {
                                      c.clear();
                                    }
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(focusNodes[0]);
                                    setState(() {});
                                  },
                          child: Text(
                            'Resend',
                            style: TextStyle(
                              color:
                                  isTimerRunning
                                      ? AppColors.darkGray.withOpacity(0.5)
                                      : AppColors.coral,
                              fontSize: 16,
                              fontFamily: 'Outfit-Bold',
                              decoration:
                                  isTimerRunning
                                      ? null
                                      : TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
