import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    super.initState();
    _firstNameController.addListener(_validateFirstName);
    _lastNameController.addListener(_validateLastName);
    _emailController.addListener(_validateEmail);
    _phoneController.addListener(_validatePhone);
    _passwordController.addListener(_validatePassword);
    _confirmPasswordController.addListener(_validateConfirmPassword);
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
    isChecked = true;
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
These Terms of Service were last updated on August 23, 2023.''',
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
            isChecked = false;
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
              color: isSelected ? Colors.white : AppColors.primaryButton,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Leaf\'',
                      style: TextStyle(
                        fontSize: 24,
                        color: AppColors.darkGreen,
                        fontFamily: 'Unbounded-Medium',
                      ),
                    ),
                    Text(
                      ' Em',
                      style: TextStyle(
                        fontSize: 24,
                        color: AppColors.lightGreen,
                        fontFamily: 'Unbounded-Medium',
                      ),
                    ),
                  ],
                ),
                Text(
                  'Sign Up With Us',
                  style: TextStyle(
                    fontSize: 22,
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
                        style: TextStyle(
                          color: AppColors.coral,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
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
                            'Select Sign Up as a: ',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          Text(
                            '*',
                            style: TextStyle(
                              color: AppColors.coral,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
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
                      if (isChecked && userType == null)
                        Padding(
                          padding: EdgeInsets.only(
                            left: size.width * 0.02,
                            top: size.height * 0.005,
                          ),
                          child: Text(
                            'You must select at least one option',
                            style: TextStyle(
                              color: AppColors.coral,
                              fontSize: 14,
                              fontFamily: 'Outfit-Regular',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  controller: _firstNameController,
                  placeholder: 'First Name *',
                  maxLines: 1,
                  keyboardType: TextInputType.text,
                  hasError: _firstNameError != null,
                  errorText: _firstNameError,
                  onChanged: (value) {
                    _validateFirstName();
                  },
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  controller: _lastNameController,
                  placeholder: 'Last Name *',
                  maxLines: 1,
                  keyboardType: TextInputType.text,
                  hasError: _lastNameError != null,
                  errorText: _lastNameError,
                  onChanged: (value) {
                    _validateLastName();
                  },
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  controller: _emailController,
                  placeholder: 'Email Address *',
                  maxLines: 1,
                  keyboardType: TextInputType.emailAddress,
                  hasError: _emailError != null,
                  errorText: _emailError,
                  onChanged: (value) {
                    _validateEmail();
                  },
                ),
                SizedBox(height: size.height * 0.02),
                CustomTextInput(
                  controller: _phoneController,
                  placeholder: 'Cell Number (+1 415 555 0132) *',
                  maxLines: 1,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(10),
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  hasError: _phoneError != null,
                  errorText: _phoneError,
                  onChanged: (value) {
                    _validatePhone();
                  },
                ),
                PasswordField(
                  hintText: 'Password *',
                  controller: _passwordController,
                  hasError: _passwordError != null,
                  errorText: _passwordError,
                  onChanged: (value) {
                    _validatePassword();
                  },
                ),
                PasswordField(
                  hintText: 'Confirm Password *',
                  controller: _confirmPasswordController,
                  hasError: _confirmPasswordError != null,
                  errorText: _confirmPasswordError,
                  onChanged: (value) {
                    _validateConfirmPassword();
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
                        _validateAllFields()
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
