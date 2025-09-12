import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/password-field.dart';
import 'package:leaf_em/widgets/intl_phone_input.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/aboutus-screens/terms-conditions.dart';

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
  PhoneNumber? _phoneNumber;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool isChecked = false;
  bool isFormValidated = false;
  String? userType;

  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _phoneError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _userTypeError;
  String? _termsError;

  bool _isLoading = false;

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
      _phoneError = Validators.validateInternationalPhone(_phoneNumber);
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

  void _validateUserType(String? value) {
    setState(() {
      _userTypeError = Validators.validateUserType(value);
    });
  }

  void _validateTerms(bool? value) {
    setState(() {
      _termsError = Validators.validateTermsAndConditions(value);
    });
  }

  bool _validateAllFields() {
    isFormValidated = true;
    _validateFirstName();
    _validateLastName();
    _validateEmail();
    _validatePhone();
    _validatePassword();
    _validateConfirmPassword();
    _validateUserType(userType);
    _validateTerms(isChecked);

    return _firstNameError == null &&
        _lastNameError == null &&
        _emailError == null &&
        _phoneError == null &&
        _passwordError == null &&
        _confirmPasswordError == null &&
        _userTypeError == null &&
        _termsError == null &&
        isChecked &&
        userType != null;
  }

  Future<void> _handleRegister() async {
    if (!_validateAllFields()) return;
    setState(() {
      _isLoading = true;
    });
    final authService = AuthService();
    final result = await authService.register(
      _firstNameController.text.trim(),
      _lastNameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
      _confirmPasswordController.text,
      _phoneNumber?.phoneNumber ?? '',
      userType!,
    );
    setState(() {
      _isLoading = false;
    });
    if (!mounted) return;
    if (result['success'] == true) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          final double screenWidth = MediaQuery.of(context).size.width;
          final double screenHeight = MediaQuery.of(context).size.height;
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.white,
            child: Container(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: AppColors.lightGreen,
                      size: screenWidth * 0.15,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Success",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 24,
                      fontFamily: 'Unbounded-Medium',
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Check your email for a verification link to complete your registration.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.darkGray,
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 24),
                  ButtonAble(
                    text: 'OK',
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => SignIn(userType: userType!),
                        ),
                      );
                    },
                    backgroundColor: AppColors.mediumGreen,
                    width: double.infinity,
                    height: 48,
                    borderRadius: 12,
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Registration failed'),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  Widget _buildTabButton(String text, bool isSelected) {
    final size = MediaQuery.of(context).size;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            userType = text;
            isFormValidated = false;
          });
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          margin: EdgeInsets.all(4),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.mediumGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isSelected
                      ? AppColors.mediumGreen
                      : AppColors.darkGreen.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              if (isFormValidated && userType == null)
                BoxShadow(
                  color: AppColors.coral.withOpacity(0.2),
                  spreadRadius: 2,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                )
              else if (isSelected)
                BoxShadow(
                  color: AppColors.mediumGreen.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.darkGreen,
              fontFamily: 'Outfit-Medium',
              fontSize: 16,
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
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16),
                Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Leaf\'',
                          style: TextStyle(
                            fontSize: 32,
                            color: AppColors.darkGreen,
                            fontFamily: 'Unbounded-Medium',
                          ),
                        ),
                        TextSpan(
                          text: 'Em',
                          style: TextStyle(
                            fontSize: 32,
                            color: AppColors.lightGreen,
                            fontFamily: 'Unbounded-Medium',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Center(
                  child: Text(
                    'Create Your Account',
                    style: TextStyle(
                      fontSize: 24,
                      color: AppColors.darkGreen,
                      fontFamily: 'Unbounded-Medium',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 32),
                Row(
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
                      'Required fields',
                      style: TextStyle(
                        color: AppColors.darkGray,
                        fontSize: 14,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                Text(
                  'I want to join as:',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    _buildTabButton('Plant Parent', userType == 'Plant Parent'),
                    _buildTabButton('Plant Sitter', userType == 'Plant Sitter'),
                  ],
                ),
                if (isFormValidated && userType == null)
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Please select your role',
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 14,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                  ),
                SizedBox(height: 24),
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
                SizedBox(height: 16),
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
                SizedBox(height: 16),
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
                SizedBox(height: 16),
                IntlPhoneInput(
                  controller: _phoneController,
                  hintText: 'Cell Number *',
                  hasError: _phoneError != null,
                  errorText: _phoneError,
                  onInputChanged: (PhoneNumber number) {
                    _phoneNumber = number;
                    _validatePhone();
                  },
                ),
                SizedBox(height: 16),
                PasswordField(
                  hintText: 'Password *',
                  controller: _passwordController,
                  hasError: _passwordError != null,
                  errorText: _passwordError,
                  onChanged: (value) {
                    _validatePassword();
                  },
                ),
                SizedBox(height: 16),
                PasswordField(
                  hintText: 'Confirm Password *',
                  controller: _confirmPasswordController,
                  hasError: _confirmPasswordError != null,
                  errorText: _confirmPasswordError,
                  onChanged: (value) {
                    _validateConfirmPassword();
                  },
                ),
                SizedBox(height: 24),
                Row(
                  children: [
                    Transform.scale(
                      scale: 1.1,
                      child: Checkbox(
                        checkColor: Colors.white,
                        activeColor: AppColors.mediumGreen,
                        value: isChecked,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        side: BorderSide(
                          color:
                              _termsError != null
                                  ? AppColors.coral
                                  : AppColors.darkGreen.withOpacity(0.5),
                          width: 1.5,
                        ),
                        onChanged: (bool? value) {
                          setState(() {
                            isChecked = value ?? false;
                            _validateTerms(value);
                          });
                        },
                      ),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: 'I agree to the ',
                          style: TextStyle(
                            color: AppColors.darkGray,
                            fontSize: 14,
                            fontFamily: 'Outfit-Regular',
                          ),
                          children: [
                            TextSpan(
                              text: 'Terms and Conditions',
                              style: TextStyle(
                                color: AppColors.coral,
                                fontSize: 14,
                                fontFamily: 'Outfit-Medium',
                                decoration: TextDecoration.underline,
                              ),
                              recognizer:
                                  TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => TermsScreen(
                                                title: 'Terms and Conditions',
                                                url: '',
                                              ),
                                        ),
                                      );
                                    },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (_termsError != null)
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      _termsError!,
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 14,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                  ),
                SizedBox(height: 32),
                ButtonAble(
                  text: 'Create Account',
                  // Trigger validation inside the handler instead of during
                  // the widget build to avoid showing all errors immediately.
                  onPressed:
                      _isLoading
                          ? null
                          : () {
                            _handleRegister();
                          },
                  isLoading: _isLoading,
                  backgroundColor: AppColors.mediumGreen,
                  height: 56,
                  borderRadius: 12,
                ),
                SizedBox(height: 24),
                Center(
                  child: RichText(
                    text: TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(
                        color: AppColors.darkGray,
                        fontSize: 16,
                        fontFamily: 'Outfit-Regular',
                      ),
                      children: [
                        TextSpan(
                          text: 'Sign in',
                          style: TextStyle(
                            color: AppColors.coral,
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                          ),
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
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
