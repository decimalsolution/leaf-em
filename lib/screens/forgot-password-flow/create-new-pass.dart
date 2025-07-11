import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/forgot-password-flow/password-changed.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/password-field.dart';
import 'package:leaf_em/services/auth_service.dart';

class CreatePasswordScreen extends StatefulWidget {
  final String email;

  const CreatePasswordScreen({super.key, required this.email});

  @override
  _CreatePasswordScreenState createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _passwordError;
  String? _confirmPasswordError;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validatePassword);
    _confirmPasswordController.addListener(_validateConfirmPassword);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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

  bool get _isFormValid =>
      _passwordError == null &&
      _confirmPasswordError == null &&
      _passwordController.text.isNotEmpty &&
      _confirmPasswordController.text.isNotEmpty;

  Future<void> _submit() async {
    _validatePassword();
    _validateConfirmPassword();
    if (_passwordError == null && _confirmPasswordError == null) {
      setState(() => _isLoading = true);
      final authService = AuthService();
      final result = await authService.createNewPassword(
        widget.email,
        _passwordController.text.trim(),
        _confirmPasswordController.text.trim(),
      );
      setState(() => _isLoading = false);
      if (!mounted) return;
      if (result['success'] == true) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => PasswordChanged()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to reset password'),
            backgroundColor: AppColors.coral,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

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
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Image.asset(
                      'assets/icons/leaf-circle.png',
                      height: screenHeight * 0.12,
                    ),
                    SizedBox(height: screenHeight * 0.03),

                    // Title
                    Text(
                      'Create New Password',
                      style: TextStyle(
                        fontSize: 24,
                        color: AppColors.mediumGreen,
                        fontFamily: 'Unbounded-Bold',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),

                    // Description
                    Text(
                      'Your new password must be different from previously used password.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.darkGray,
                        fontFamily: 'Outfit-Regular',
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.04),

                    // Password Field
                    PasswordField(
                      hintText: 'Enter Your Password',
                      controller: _passwordController,
                      hasError: _passwordError != null,
                      errorText: _passwordError,
                      textInputAction: TextInputAction.next,
                      onChanged: (value) {
                        if (_passwordError != null) {
                          setState(() {
                            _passwordError = null;
                          });
                        }
                      },
                    ),
                    SizedBox(height: screenHeight * 0.02),

                    // Confirm Password Field
                    PasswordField(
                      hintText: 'Confirm Your Password',
                      controller: _confirmPasswordController,
                      hasError: _confirmPasswordError != null,
                      errorText: _confirmPasswordError,
                      textInputAction: TextInputAction.done,
                      onChanged: (value) {
                        if (_confirmPasswordError != null) {
                          setState(() {
                            _confirmPasswordError = null;
                          });
                        }
                      },
                      onEditingComplete: _submit,
                    ),
                    SizedBox(height: screenHeight * 0.04),

                    // Submit Button
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child:
                          _isLoading
                              ? CircularProgressIndicator(
                                color: AppColors.primaryButton,
                              )
                              : ButtonAble(
                                text: 'RESET PASSWORD',
                                onPressed: _isFormValid ? _submit : null,
                              ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
