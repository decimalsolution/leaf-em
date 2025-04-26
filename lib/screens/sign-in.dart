import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/complete-profile-combine/birthday-gender.dart';
import 'package:leaf_em/screens/forgot-password-flow/forgot-password.dart';
import 'package:leaf_em/screens/sign-up.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/password-field.dart';
import 'package:flutter_svg/svg.dart';

class SignIn extends StatefulWidget {
  final String? userType;
  const SignIn({super.key, required this.userType});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final _passwordController = TextEditingController();
  bool isChecked = false;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/icons/leaf-circle.png',
                height: size.height * 0.12,
              ),
              // Container(
              //   height: size.height * 0.1,
              //   width: size.width * 0.22,
              //   decoration: BoxDecoration(
              //     borderRadius: BorderRadius.circular(66),
              //     image: DecorationImage(
              //       image: AssetImage('assets/images/icon.png'),
              //       fit: BoxFit.fill,
              //     ),
              //   ),
              // ),
              SizedBox(height: size.height * 0.03),
              Text(
                'Welcome to Leaf\'Em',
                style: TextStyle(
                  fontSize: 24,
                  color: AppColors.mediumGreen,
                  fontFamily: 'Unbounded-Bold',
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: size.height * 0.01),
              CustomTextInput(
                placeholder: 'Enter your Email Address',
                maxLines: 1,
                keyboardType: TextInputType.emailAddress,
              ),
              PasswordField(
                hintText: 'Password*',
                controller: _passwordController,
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: size.width * 0.05,
                  top: size.height * 0.01,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Transform.scale(
                      scale: 1.2,
                      child: Checkbox(
                        checkColor: Colors.white,
                        activeColor: AppColors.primaryButton,
                        side: BorderSide(width: size.width * 0.0025),
                        tristate: true,
                        value: isChecked,
                        onChanged: (bool? value) {
                          setState(() {
                            isChecked = value ?? false;
                          });
                        },
                      ),
                    ),
                    Text(
                      'Remember me',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xff6C6963),
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    Spacer(),
                    Padding(
                      padding: EdgeInsets.only(right: size.width * 0.07),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ForgotPassword(),
                            ),
                          );
                        },
                        child: RichText(
                          text: TextSpan(
                            text: 'Forgot Password',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.mediumGreen,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: size.height * 0.02),
              Padding(
                padding: EdgeInsets.only(
                  left: size.width * 0.05,
                  right: size.width * 0.05,
                  bottom: size.height * 0.02,
                ),
                child: CustomButton(
                  text: 'LOGIN',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                BirthdayScreen(userType: widget.userType!),
                      ),
                    );
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        final double screenWidth =
                            MediaQuery.of(context).size.width;
                        final double screenHeight =
                            MediaQuery.of(context).size.height;
                        return AlertDialog(
                          contentPadding: const EdgeInsets.all(16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          backgroundColor: Colors.white,
                          title: Column(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: screenWidth * 0.135,
                              ),
                              SizedBox(height: 8.0),
                              Text(
                                "Success",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 24,
                                ),
                              ),
                            ],
                          ),
                          content: Text(
                            "You've successfully logged in. Now you will Complete your profile. After that you can use the app.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          actions: [
                            Center(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryButton,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.2,
                                    vertical: screenHeight * 0.015,
                                  ),
                                ),
                                child: Text(
                                  'OK',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: size.height * 0.01),
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      thickness: 0.9,
                      indent: size.width * 0.06,
                      color: Colors.black,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'or sign in with',
                      style: TextStyle(
                        color: Color(0xff6C6963),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      thickness: 0.9,
                      endIndent: size.width * 0.06,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              SizedBox(height: size.height * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SvgPicture.asset(
                      'assets/images/facebook.svg',
                      height: size.height * 0.025,
                    ),
                  ),
                  SizedBox(width: size.width * 0.03),
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SvgPicture.asset(
                      'assets/images/google.svg',
                      height: size.height * 0.025,
                    ),
                    // Icon(
                    //   Icons.g_mobiledata_outlined,
                    //   size: 28,
                    //   color: Colors.green[600],
                    // ),
                  ),
                ],
              ),
              SizedBox(height: size.height * 0.06),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Don\'t have an account yet?',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Outfit-Thin',
                        fontWeight: FontWeight.w900,
                      ),
                      children: [
                        TextSpan(
                          recognizer:
                              TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => Signup(),
                                    ),
                                  );
                                },
                          text: ' Sign up',
                          style: TextStyle(
                            color: AppColors.coral,
                            fontSize: 18,
                            fontFamily: 'Outfit-Medium',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
