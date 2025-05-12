// import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/password-field.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool isChecked = false;
  String? userType;

  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _phoneError;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void initState() {
    _firstNameController.addListener(_validateFirstName);
    _lastNameController.addListener(_validateLastName);
    _emailController.addListener(_validateEmail);
    _phoneController.addListener(_validatePhone);
    _passwordController.addListener(_validatePassword);
    _confirmPasswordController.addListener(_validateConfirmPassword);
    super.initState();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateFirstName() {
    setState(() {
      _firstNameError = Validators.validateFristname(_firstNameController.text);
    });
  }

  void _validateLastName() {
    setState(() {
      _lastNameError = Validators.validateLastname(_lastNameController.text);
    });
  }

  void _validateEmail() {
    setState(() {
      _emailError = Validators.validateEmail(_emailController.text);
    });
  }

  void _validatePhone() {
    setState(() {
      _phoneError = Validators.validatePhone(_phoneController.text);
    });
  }

  void _validatePassword() {
    setState(() {
      _passwordError = Validators.validateStrongPassword(
        _passwordController.text,
      );
      _confirmPasswordError = Validators.validatePasswordMatch(
        _passwordController.text,
        _confirmPasswordController.text,
      );
    });
  }

  void _validateConfirmPassword() {
    setState(() {
      _confirmPasswordError = Validators.validatePasswordMatch(
        _passwordController.text,
        _confirmPasswordController.text,
      );
    });
  }

  bool _validateAllFields() {
    _validateFirstName();
    _validateLastName();
    _validateEmail();
    _validatePhone();
    _validatePassword();
    _validateConfirmPassword();

    return _firstNameError == null &&
        _lastNameError == null &&
        _emailError == null &&
        _phoneError == null &&
        _passwordError == null &&
        _confirmPasswordError == null &&
        isChecked &&
        userType != null;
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
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Terms and Conditions',
                    style: TextStyle(
                      fontSize: 22,
                      fontFamily: 'Unbounded-Medium',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.darkGreen),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
              SizedBox(height: size.height * 0.02),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Text(
                        '''Leaf’Em, Inc. Terms of Service

These Terms of Service were last updated on August 23, 2023.

INTRODUCTION
1.1 Terms of Service. These Terms of Service (the “Terms of Service,” “Terms,” or “Agreement”) govern your use of our website at www.leafemapp.com (the “Website”), software applications, social media channels, content, resources, plant care services, and any other services or products we may offer from time to time (individually and collectively each, the “Platform” or “Platforms”) operated by Leaf’Em, Inc., a Texas corporation, and its parent, subsidiaries, and affiliated companies (collectively, “Leaf’Em,” “we,” “us,” or “our”). Further, these Terms apply to all visitors to any of our Platforms, and persons who sign up as a plant care service provider or a plant owner. PLEASE READ THESE TERMS CAREFULLY, AS THEY CONSTITUTE A LEGAL AND BINDING AGREEMENT BETWEEN YOU AND LEAF’EM.

1.2 Acceptance of Terms and Modifications. By creating an account or by viewing, using, or accessing any of our Platforms, with or without an account, you (“you,” “your,” or “User”) confirm your agreement to be bound by these Terms, including the information set forth in our privacy policy, located at www.leafmapp.com/privacy (the “Privacy Policy”). Further, you expressly represent that you are legally competent to enter into this agreement and agree to be bound by these Terms. Leaf’Em reserves the right to make any changes, from time to time, to these Terms of Service and/or our Privacy Policy (which is incorporated herein by reference) without prior notification to you. It is your responsibility to review these Terms periodically. If we make changes to our Terms of Service or Privacy Policy and you continue to use our Platforms, such as continuing to maintain an account with Leaf’Em, you are impliedly agreeing to the Terms expressed herein and our Privacy Policy. This version of the Terms of Service supersedes any prior existing versions of the Terms of Service.  If you do not agree to these outlined Terms, your only recourse is to discontinue your use of all Platforms operated by Leaf’Em and cancel any current account or refrain from obtaining an account. If your use of any Platform or account is terminated for any reason, then these Terms will continue to apply and be binding upon you in respect of your prior use of the Platforms (and any unauthorized further use of your account), including your indemnification obligations. 

IMPORTANT: PLEASE REVIEW THE ARBITRATION CLAUSE SET FORTH BELOW CAREFULLY, AS IT WILL REQUIRE YOU TO RESOLVE DISPUTES WITH LEAF’EM ON AN INDIVIDUAL BASIS THROUGH FINAL AND BINDING ARBITRATION. BY ENTERING THIS AGREEMENT, YOU EXPRESSLY ACKNOWLEDGE THAT YOU HAVE READ AND UNDERSTAND ALL OF THE TERMS OF THIS AGREEMENT AND HAVE TAKEN TIME TO CONSIDER THE CONSEQUENCES OF THIS IMPORTANT DECISION.
''',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                          color: Colors.black,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
            color: isSelected ? AppColors.darkGreen : Colors.white,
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
              fontFamily: 'Outfit-Regular',
              fontSize: 15,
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
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
            size: size.width * 0.045,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        titleSpacing: -size.width * 0.03,
        title: Text(
          'Sign Up',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontFamily: 'Unbounded-Medium',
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
                          fontSize: 22,
                          color: AppColors.darkGreen,
                          fontFamily: 'Unbounded-Medium',
                        ),
                      ),
                      Text(
                        ' Em',
                        style: TextStyle(
                          fontSize: 22,
                          color: AppColors.lightGreen,
                          fontFamily: 'Unbounded-Medium',
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Sign Up With Us',
                  style: TextStyle(
                    fontSize: 20,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Medium',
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
                        style: TextStyle(color: Colors.red, fontSize: 16),
                      ),
                      Text(
                        'Indicates a required field',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Outfit-Regular',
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
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          Text(
                            '*',
                            style: TextStyle(color: Colors.red, fontSize: 16),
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
                          borderRadius: BorderRadius.circular(
                            size.width * 0.04,
                          ),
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
                  controller: _firstNameController,
                  placeholder: 'First Name*',
                  maxLines: 1,
                  keyboardType: TextInputType.text,
                  errorText: _firstNameError,
                  onChanged: (value) {
                    setState(() {
                      _firstNameError = Validators.validateFristname(value);
                    });
                  },
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  controller: _lastNameController,
                  placeholder: 'Last Name*',
                  maxLines: 1,
                  keyboardType: TextInputType.text,
                  errorText: _lastNameError,
                  onChanged: (value) {
                    setState(() {
                      _lastNameError = Validators.validateLastname(value);
                    });
                  },
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  controller: _emailController,
                  placeholder: 'Email Address*',
                  maxLines: 1,
                  keyboardType: TextInputType.emailAddress,
                  errorText: _emailError,
                  onChanged: (value) {
                    setState(() {
                      _emailError = Validators.validateEmail(value);
                    });
                  },
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  controller: _phoneController,
                  placeholder: 'Cell Number (+1 415 555 0132)*',
                  maxLines: 1,
                  keyboardType: TextInputType.phone,
                  errorText: _phoneError,
                  onChanged: (value) {
                    setState(() {
                      _phoneError = Validators.validatePhone(value);
                    });
                  },
                ),
                PasswordField(
                  hintText: 'Password*',
                  controller: _passwordController,
                  errorText: _passwordError,
                  onChanged: (value) {
                    setState(() {
                      _passwordError = Validators.validateStrongPassword(value);
                      // Revalidate confirm password when password changes
                      _confirmPasswordError = Validators.validatePasswordMatch(
                        _passwordController.text,
                        _confirmPasswordController.text,
                      );
                    });
                  },
                ),
                PasswordField(
                  hintText: 'Confirm Password*',
                  controller: _confirmPasswordController,
                  errorText: _confirmPasswordError,
                  onChanged: (value) {
                    setState(() {
                      _confirmPasswordError = Validators.validatePasswordMatch(
                        _passwordController.text,
                        value,
                      );
                    });
                  },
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
                        activeColor: AppColors.primaryButton,
                        tristate: true,
                        value: isChecked,
                        onChanged: (bool? value) {
                          setState(() {
                            isChecked = value ?? false;
                            _validateAllFields();
                          });
                        },
                      ),
                      Text(
                        'I agree to the',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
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
                            fontSize: 14,
                            decoration: TextDecoration.underline,
                            fontFamily: 'Outfit-Regular',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: size.width * 0.05,
                    right: size.width * 0.05,
                    bottom: size.height * 0.01,
                  ),
                  child: ButtonAble(
                    text: 'CONTINUE',
                    onPressed:
                        isChecked && userType != null
                            ? () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => SignIn(userType: userType!),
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
                                    contentPadding: EdgeInsets.all(
                                      screenWidth * 0.03,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.03,
                                      ),
                                    ),
                                    backgroundColor: Colors.white,
                                    title: Column(
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                          size: screenWidth * 0.135,
                                        ),
                                        SizedBox(height: screenHeight * 0.01),
                                        Text(
                                          "Success",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 20,
                                            fontFamily: 'Unbounded-Medium',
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
                                        fontFamily: 'Outfit-Regular',
                                      ),
                                    ),
                                    actions: [
                                      Center(
                                        child: ElevatedButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.primaryButton,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              horizontal: screenWidth * 0.1,
                                              vertical: screenHeight * 0.015,
                                            ),
                                          ),
                                          child: Text(
                                            'OK',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontFamily: 'Outfit-Regular',
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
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
