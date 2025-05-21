import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/forgot-password-flow/code-confirmation.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final _emailController = TextEditingController();
  String? _emailError;

  bool get _isEmailValid =>
      Validators.validateEmail(_emailController.text) == null;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _validateEmail() {
    setState(() {
      _emailError = Validators.validateEmail(_emailController.text);
    });
  }

  void _submit() {
    _validateEmail();
    if (_emailError == null) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => ConfirmCodeScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a valid email address.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Align(
              //   alignment: Alignment.topLeft,
              //   child: IconButton(
              //     icon: Icon(Icons.arrow_back),
              //     onPressed: () {
              //       Navigator.of(context).pop();
              //     },
              //   ),
              // ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Leaf',
                      style: TextStyle(
                        fontFamily: 'Unbounded',
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    WidgetSpan(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.005,
                          vertical: size.height * 0.015,
                        ),
                        child: Text('🍀', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    TextSpan(
                      text: 'Em',
                      style: TextStyle(
                        fontSize: 32,
                        fontFamily: 'Unbounded',
                        fontWeight: FontWeight.w900,
                        color: AppColors.lightGreen,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Text(
                'Forgot Password?',
                style: TextStyle(
                  fontSize: 24,
                  color: AppColors.mediumGreen,
                  fontFamily: 'Unbounded-Semibold',
                ),
              ),
              SizedBox(height: size.height * 0.01),
              Text(
                'No problem! We’ll send you an email with instructions to reset your password shortly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontFamily: 'Outfit-Thin',
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: size.height * 0.03),
              CustomTextInput(
                controller: _emailController,
                placeholder: 'Enter Your Email Address',
                maxLines: 1,
                keyboardType: TextInputType.emailAddress,
                hasError: _emailError != null,
                errorText: _emailError,
                onChanged: (value) {
                  _validateEmail();
                },
              ),
              SizedBox(height: size.height * 0.03),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
                child: ButtonAble(
                  text: 'GET PASSWORD RESET CODE',
                  onPressed: _isEmailValid ? _submit : null,
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Back to',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  SizedBox(width: size.width * 0.01),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => SignIn(userType: ''),
                        ),
                      );
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 14,
                        fontFamily: 'Outfit',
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
