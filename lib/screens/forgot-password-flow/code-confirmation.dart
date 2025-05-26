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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Code has been resent successfully'),
        backgroundColor: AppColors.mediumGreen,
        margin: EdgeInsets.all(16),
      ),
    );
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
        margin: EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(size.width * 0.03),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Leaf',
                      style: TextStyle(
                        fontFamily: 'Unbounded-Medium',
                        fontSize: 32,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    WidgetSpan(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.005,
                          vertical: size.height * 0.015,
                        ),
                        child: Text('🍀', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    TextSpan(
                      text: 'Em',
                      style: TextStyle(
                        fontSize: 32,
                        fontFamily: 'Unbounded-Medium',
                        color: AppColors.lightGreen,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Text(
                'Confirm 4 Digit Code',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.mediumGreen,
                  fontFamily: 'Unbounded-Medium',
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: size.width * 0.02),
                    width: size.width * 0.10,
                    height: size.height * 0.05,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            focusedIndex == index
                                ? AppColors.primaryButton
                                : AppColors.lightGreen,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(size.width * 0.025),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFC45632).withOpacity(0.05),
                          blurRadius: 2,
                          offset: Offset(0, 2),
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
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (value) {
                        if (value.length > 1) {
                          final chars = value.split('');
                          for (int i = 0; i < 4 && i < chars.length; i++) {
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
              SizedBox(height: size.height * 0.03),
              Padding(
                padding: EdgeInsets.all(size.width * 0.03),
                child:
                    _isLoading
                        ? Center(child: CircularProgressIndicator())
                        : ButtonAble(
                          text: 'VERIFY',
                          onPressed: _isCodeComplete() ? _verifyCode : null,
                        ),
              ),
              SizedBox(height: size.height * 0.03),
              Text(
                'Resend Code In: ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}s',
                style: TextStyle(
                  color:
                      (minutes == 0 && seconds < 10)
                          ? AppColors.coral
                          : AppColors.lightGreen,
                  fontSize: 12,
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Didn\'t receive the code?',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  SizedBox(width: size.width * 0.01),
                  InkWell(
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
                      'Resend a new code',
                      style: TextStyle(
                        color: isTimerRunning ? Colors.grey : AppColors.coral,
                        fontSize: 16,
                        fontFamily: 'Outfit-Bold',
                        decoration:
                            isTimerRunning ? null : TextDecoration.underline,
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
}
