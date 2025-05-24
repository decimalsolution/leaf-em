import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/forgot-password-flow/password-changed.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/widgets/custom-button.dart';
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
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(size.width * 0.03),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: size.height * 0.2),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Leaf',
                        style: TextStyle(
                          fontFamily: 'Unbounded-Medium',
                          fontSize: 32,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      WidgetSpan(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.005,
                            vertical: size.height * 0.015,
                          ),
                          child: Text('🍀', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      TextSpan(
                        text: 'Em',
                        style: TextStyle(
                          fontSize: 32,
                          fontFamily: 'Unbounded-Medium',
                          color: AppColors.lightGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: size.height * 0.03),
                Text(
                  'Create New Password',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Medium',
                  ),
                ),
                SizedBox(height: size.height * 0.015),
                Text(
                  'Your new password must be different from previously used password.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.gray,
                    fontSize: 14,
                    fontFamily: 'Outfit-Regular',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: size.height * 0.03),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: size.width * 0.03),
                      child: Text(
                        'Password ',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                        ),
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
                PasswordField(
                  hintText: 'Enter Your Password',
                  controller: _passwordController,
                  hasError: _passwordError != null,
                  errorText: _passwordError,
                  onChanged: (value) {
                    _validatePassword();
                  },
                ),
                SizedBox(height: size.height * 0.02),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: size.width * 0.03),
                      child: Text(
                        'Confirm Password ',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                        ),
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
                PasswordField(
                  hintText: 'Confirm Your Password',
                  controller: _confirmPasswordController,
                  hasError: _confirmPasswordError != null,
                  errorText: _confirmPasswordError,
                  onChanged: (value) {
                    _validateConfirmPassword();
                  },
                ),
                SizedBox(height: size.height * 0.02),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
                  child:
                      _isLoading
                          ? Center(child: CircularProgressIndicator())
                          : CustomButton(
                            text: 'RESET PASSWORD',
                            onPressed: () {
                              _submit();
                            },
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
