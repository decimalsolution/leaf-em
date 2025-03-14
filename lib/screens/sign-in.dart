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
                  fontSize: 28,
                  color: Colors.green[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              CustomTextInput(
                placeholder: 'Enter your Email Address',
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
                        activeColor: Color(0xFFC45632),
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
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Outfit',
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
                              color: Colors.green[500],
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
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
                        color: AppColors.neutralGray,
                        fontSize: 12,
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
                        fontSize: 18,
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w900,
                      ),
                      children: [
                        TextSpan(
                          recognizer:
                              TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              // Registerscreen(),
                                              Signup(),
                                    ),
                                  );
                                },
                          text: ' Sign up',
                          style: TextStyle(
                            color: Color(0xFFC45632),
                            fontSize: 18,
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // SizedBox(height: size.height * 0.02),
              // Padding(
              //   padding: EdgeInsets.only(
              //     left: size.width * 0.05,
              //     right: size.width * 0.05,
              //     bottom: size.height * 0.02,
              //   ),
              //   child: CustomButton(
              //     text: 'REGISTER',
              //     onPressed: () {
              //       Navigator.of(context).push(
              //         MaterialPageRoute(
              //           builder: (context) => Signup(),
              //           // Registerscreen()
              //         ),
              //       );
              //     },
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
