import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/aboutus-screens/terms-conditions.dart';
import 'package:leaf_em/screens/complete-profile-combine/birthday-gender.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/password-field.dart';

class CompleteProfile extends StatefulWidget {
  const CompleteProfile({super.key});

  @override
  State<CompleteProfile> createState() => _CompleteProfileState();
}

class _CompleteProfileState extends State<CompleteProfile> {
  bool isChecked = false;
  String? userType;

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
          margin: EdgeInsets.all(size.width * 0.015),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: size.height * 0.015),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.green[900],
            borderRadius: BorderRadius.circular(size.width * 0.02),
            border: Border.all(color: Colors.green[900]!),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 18,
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
          'Complete Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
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
                          fontSize: 30,
                          color: Colors.green[900],
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        ' Em',
                        style: TextStyle(
                          fontSize: 30,
                          color: Colors.green[500],
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Sign Up With Us',
                  style: TextStyle(
                    fontSize: 30,
                    color: Colors.green[600],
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
                        style: TextStyle(color: Colors.black, fontSize: 20),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: size.width * 0.05,
                    right: size.width * 0.05,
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
                            style: TextStyle(color: Colors.black, fontSize: 20),
                          ),
                          Text(
                            '*',
                            style: TextStyle(color: Colors.red, fontSize: 20),
                          ),
                        ],
                      ),
                      // Text(
                      //   'Sign up as a:*',
                      //   style: TextStyle(
                      //     color: Colors.black,
                      //     fontSize: 16,
                      //     fontWeight: FontWeight.w500,
                      //   ),
                      // ),
                      SizedBox(height: size.height * 0.01),
                      Container(
                        width: size.width * 0.7,
                        height: size.height * 0.07,
                        margin: EdgeInsets.symmetric(
                          horizontal: size.width * 0.07,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green[900],
                          borderRadius: BorderRadius.circular(12),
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
                CustomTextInput(
                  placeholder: 'First Name*',
                  keyboardType: TextInputType.text,
                ),
                CustomTextInput(
                  placeholder: 'Last Name*',
                  keyboardType: TextInputType.text,
                ),
                CustomTextInput(
                  placeholder: 'Email Address*',
                  keyboardType: TextInputType.emailAddress,
                ),
                CustomTextInput(
                  placeholder: 'Phone Number*',
                  keyboardType: TextInputType.phone,
                ),
                PasswordField(hintText: 'Password*'),
                PasswordField(hintText: 'Confirm Password*'),
                Padding(
                  padding: EdgeInsets.only(
                    left: size.width * 0.05,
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
                        style: TextStyle(color: Colors.black, fontSize: 16),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => TermsScreen(
                                    title: 'Terms and Conditions',
                                    url:
                                        'https://www.leafem.com/terms-and-conditions',
                                  ),
                            ),
                          );
                        },
                        child: Text(
                          'Terms and Conditions',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            decoration: TextDecoration.underline,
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
                  child: ButtonAble(
                    text: 'CONTINUE',
                    onPressed:
                        isChecked && userType != null
                            ? () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          BirthdayScreen(userType: userType!),
                                ),
                              );
                            }
                            : null,
                  ),
                ),
                SizedBox(height: size.height * 0.01),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'Already have an account?',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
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
                              color: Color(0xFFC45632),
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size.height * 0.03),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
