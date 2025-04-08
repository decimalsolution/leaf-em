import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/forgot-password-flow/code-confirmation.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class ForgotPassword extends StatelessWidget {
  const ForgotPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: size.height * 0.18),
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Leaf',
                          style: TextStyle(
                            fontFamily: 'Unbounded',
                            fontSize: 45,
                            fontWeight: FontWeight.w900,
                            color: Colors.green[900],
                          ),
                        ),
                        WidgetSpan(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.005,
                              vertical: size.height * 0.015,
                            ),
                            child: Text('🍀', style: TextStyle(fontSize: 24)),
                          ),
                        ),
                        TextSpan(
                          text: 'Em',
                          style: TextStyle(
                            fontSize: 45,
                            fontFamily: 'Unbounded',
                            fontWeight: FontWeight.w900,
                            color: Colors.green[400],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Text(
                'Forgot Password?',
                style: TextStyle(
                  fontSize: 26,
                  color: AppColors.mediumGreen,
                  fontFamily: 'Unbounded-Semibold',
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: size.height * 0.01),
              Text(
                'No worries, we will send you reset instructions.',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                  fontFamily: 'Outfit-Thin',
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: size.height * 0.03),
              CustomTextInput(
                placeholder: 'Enter Your Email Address',
                maxLines: 1,
                hasError: false,
                errorText: null,
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: size.height * 0.03),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
                child: CustomButton(
                  text: 'GET PASSWORD RESET CODE',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ConfirmCodeScreen(),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Back to',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Outfit-Thin',
                    ),
                  ),
                  SizedBox(width: size.width * 0.01),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => SignIn(userType: 'userTypeValue'),
                        ),
                      );
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Outfit-Medium',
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
