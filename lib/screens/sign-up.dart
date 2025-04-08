import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/password-field.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool isChecked = false;
  String? userType;
  final Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers = {
    Factory(() => EagerGestureRecognizer()),
  };

  final _key = UniqueKey();
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.transparent)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageFinished: (url) {
                _controller.runJavaScript(
                  "document.getElementsByClassName('ws-header-container')[0].style.display='none';",
                );
                _controller.runJavaScript(
                  "document.getElementsByClassName('ws-footer-page')[0].style.display='none';",
                );
              },
            ),
          )
          ..loadRequest(Uri.parse('https://leafemapp.com/terms-conditions/'));
  }

  void _showModelSheet() {
    final size = MediaQuery.of(context).size;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (builder) {
        return Container(
          height: size.height * 0.8,
          padding: EdgeInsets.all(size.width * 0.05),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(size.width * 0.05),
              topRight: Radius.circular(size.width * 0.05),
            ),
          ),
          child: WebViewWidget(
            key: _key,
            controller: _controller,
            gestureRecognizers: gestureRecognizers,
          ),
        );
      },
    );
  }

  Widget _buildTabButton(String text, bool isSelected) {
    final size = MediaQuery.of(context).size;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            userType = text;
          });
        },
        child: Container(
          margin: EdgeInsets.all(size.width * 0.013),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: size.height * 0.015),
          decoration: BoxDecoration(
            color: isSelected ? Colors.green[900] : Colors.white,
            borderRadius: BorderRadius.circular(size.width * 0.03),
            border: Border.all(
              color: isSelected ? Colors.white : Color(0xFFC45632),
              width: isSelected ? size.width * 0.005 : size.width * 0.002,
            ),
            boxShadow: [
              if (isChecked && userType == null)
                BoxShadow(
                  color: AppColors.coral,
                  spreadRadius: 3,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontFamily: 'Outfit-Thin',
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.green[900],
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        titleSpacing: -15,
        title: Text(
          'Sign Up',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: size.height * 0.01),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Leaf\'',
                        style: TextStyle(
                          fontSize: 26,
                          color: Colors.green[900],
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        ' Em',
                        style: TextStyle(
                          fontSize: 26,
                          color: AppColors.lightGreen,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Sign Up With Us',
                  style: TextStyle(
                    fontSize: 24,
                    color: AppColors.mediumGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: size.width * 0.05,
                    top: size.height * 0.02,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        '* ',
                        style: TextStyle(color: Colors.red, fontSize: 20),
                      ),
                      Text(
                        'Indicates a required field',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: size.width * 0.06,
                    top: size.height * 0.01,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Sign Up as a: ',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          Text(
                            '*',
                            style: TextStyle(color: Colors.red, fontSize: 20),
                          ),
                        ],
                      ),
                      SizedBox(height: size.height * 0.01),
                      Container(
                        width: size.width * 0.7,
                        height: size.height * 0.07,
                        margin: EdgeInsets.symmetric(
                          horizontal: size.width * 0.07,
                        ),
                        decoration: BoxDecoration(
                          // color: Colors.green[900],
                          borderRadius: BorderRadius.circular(
                            size.width * 0.04,
                          ),
                          // boxShadow: [
                          //   if (isChecked && userType == null)
                          //     BoxShadow(
                          //       color: Colors.red,
                          //       spreadRadius: 3,
                          //       blurRadius: 10,
                          //       offset: Offset(0, 0),
                          //     ),
                          // ],
                        ),
                        child: Row(
                          children: [
                            _buildTabButton(
                              'Plant Parent',
                              userType == 'Plant Parent',
                            ),
                            _buildTabButton(
                              'Plant Sitter',
                              userType == 'Plant Sitter',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  placeholder: 'First Name*',
                  maxLines: 1,
                  keyboardType: TextInputType.text,
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  placeholder: 'Last Name*',
                  maxLines: 1,
                  keyboardType: TextInputType.text,
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  placeholder: 'Email Address*',
                  maxLines: 1,
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  placeholder: 'Cell Number (+1 415 555 0132)*',
                  maxLines: 1,
                  keyboardType: TextInputType.phone,
                ),
                PasswordField(
                  hintText: 'Password*',
                  controller: _passwordController,
                ),
                PasswordField(
                  hintText: 'Confirm Password*',
                  controller: _confirmPasswordController,
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: size.width * 0.03,
                    top: size.height * 0.01,
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        checkColor: Colors.white,
                        activeColor: Color(0xFFC45632),
                        tristate: true,
                        value: isChecked,
                        onChanged: (bool? value) {
                          setState(() {
                            isChecked = value ?? false;
                          });
                        },
                      ),
                      Text(
                        'I agree to the',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Outfit-Light',
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _showModelSheet();
                        },
                        child: Text(
                          'Terms and Conditions',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            decoration: TextDecoration.underline,
                            fontFamily: 'Outfit-Light',
                            fontWeight: FontWeight.w900,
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
                    bottom: size.height * 0.013,
                  ),
                  child: ButtonAble(
                    text: 'CONTINUE',
                    onPressed:
                        isChecked && userType != null
                            ? () {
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
                                      "Check your email for a verification link to complete your registration.",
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
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (context) => SignIn(
                                                      userType: userType!,
                                                    ),
                                              ),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Color(0xFFC45632),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              horizontal:
                                                  screenWidth *
                                                  0.2, // Wider button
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
                              // Navigator.of(context).push(
                              //   MaterialPageRoute(
                              //     builder:
                              //         (context) => SignIn(userType: userType!),
                              //     // BirthdayScreen(userType: userType!),
                              //   ),
                              // );
                            }
                            : null,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'Already have an account?',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Outfit',
                          // fontWeight: FontWeight.w900,
                        ),
                        children: [
                          TextSpan(
                            recognizer:
                                TapGestureRecognizer()
                                  ..onTap = () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) =>
                                                SignIn(userType: userType),
                                      ),
                                    );
                                  },
                            text: ' Sign in',
                            style: TextStyle(
                              color: AppColors.coral,
                              fontSize: 16,
                              decorationColor: AppColors.coral,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size.height * 0.008),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
