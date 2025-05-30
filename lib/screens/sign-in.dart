// import 'dart:io' show Platform;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/complete-profile-combine/birthday-gender.dart';
import 'package:leaf_em/screens/forgot-password-flow/forgot-password.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/screens/sign-up.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/password-field.dart';
import 'package:flutter_svg/svg.dart';
// ignore: unused_import
import 'package:leaf_em/utils/validators.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'dart:io' show Platform;

class SignIn extends StatefulWidget {
  final String? userType;
  const SignIn({super.key, required this.userType});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isChecked = false;
  bool _isLoading = false;
  // String? _email;
  // String? _password;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateEmail);
    _passwordController.addListener(_validatePassword);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateEmail() {
    setState(() {
      _emailError = Validators.validateEmail(_emailController.text);
    });
  }

  void _validatePassword() {
    setState(() {
      _passwordError = Validators.validatePassword(_passwordController.text);
    });
  }

  bool _validateForm() {
    _validateEmail();
    _validatePassword();
    return _emailError == null && _passwordError == null;
  }

  void _handleLogin() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });
    final authService = AuthService();
    final result = await authService.login(
      _emailController.text,
      _passwordController.text,
    );
    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;
    if (result['success'] == true) {
      final userJson = result['data']['user'] ?? result['data'];
      final user = User.fromJson(userJson);
      context.read<UserBloc>().add(SetUser(user));

      // Save tokens
      final accessToken = result['data']['accessToken'];
      final refreshToken = result['data']['refreshToken'];
      await AuthStorage().saveTokens(
        accessToken,
        refreshToken,
        rememberMe: isChecked,
      );
      if (user.isOnboarded) {
        final String userType =
            user.role == 'plant_sitter' ? 'sitter' : 'parent';
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (context) => MainScreen(userType: userType, initialIndex: 0),
          ),
        );
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (context) => BirthdayScreen(
                userType:
                    // TODO: Change this to the actual user type
                    user.role == 'plant_sitter'
                        ? 'Plant Sitter'
                        : 'Plant Parent',
              ),
        ),
      );
      _showSuccessDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Login failed')),
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        // User cancelled the sign-in
        setState(() {
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _isLoading = false;
      });
      print("Google sign-in successful: ${googleUser}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Google sign-in successful: ${googleUser.email}'),
        ),
      );
      // TODO: Integrate with your backend and navigate as needed
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Google sign-in failed: $error')));
    }
  }

  Future<void> _handleFacebookSignIn() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        final userData = await FacebookAuth.instance.getUserData();
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Facebook sign-in successful: \\${userData['name']}'),
          ),
        );
        // TODO: Integrate with your backend and navigate as needed
      } else if (result.status == LoginStatus.cancelled) {
        setState(() {
          _isLoading = false;
        });
        // User cancelled the login
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Facebook sign-in failed: \\${result.message}'),
          ),
        );
      }
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Facebook sign-in failed: $error')),
      );
    }
  }

  Future<void> _handleAppleSignIn() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      setState(() {
        _isLoading = false;
      });
      print("Apple sign-in successful: \\${credential}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Apple sign-in successful: \\${credential.email ?? 'No email'}',
          ),
        ),
      );
      // TODO: Integrate with your backend and navigate as needed
    } catch (error) {
      print("Apple sign-in failed: $error");
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Apple sign-in failed: $error')));
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final double screenWidth = MediaQuery.of(context).size.width;
        final double screenHeight = MediaQuery.of(context).size.height;
        return AlertDialog(
          contentPadding: EdgeInsets.all(screenWidth * 0.03),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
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
            "You've successfully logged in. Now you will Complete your profile. After that you can use the app.",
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
                  backgroundColor: AppColors.primaryButton,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/leaf-circle.png',
                  height: screenHeight * 0.12,
                ),
                SizedBox(height: screenHeight * 0.03),
                Text(
                  'Welcome to Leaf\'Em',
                  style: TextStyle(
                    fontSize: 24,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                CustomTextInput(
                  placeholder: 'Enter your Email Address',
                  maxLines: 1,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  hasError: _emailError != null,
                  errorText: _emailError,
                  textInputAction: TextInputAction.next,
                  onChanged: (value) {
                    if (_emailError != null) {
                      setState(() {
                        _emailError = null;
                      });
                    }
                  },
                ),
                PasswordField(
                  hintText: 'Password',
                  controller: _passwordController,
                  hasError: _passwordError != null,
                  errorText: _passwordError,
                  onChanged: (value) {
                    if (_passwordError != null) {
                      setState(() {
                        _passwordError = null;
                      });
                    }
                  },
                  textInputAction: TextInputAction.done,
                  onEditingComplete: _handleLogin,
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: screenWidth * 0.05,
                    top: screenHeight * 0.01,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Transform.scale(
                        scale: 0.9,
                        child: Checkbox(
                          checkColor: Colors.white,
                          activeColor: AppColors.primaryButton,
                          side: BorderSide(width: screenWidth * 0.0025),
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
                          fontSize: 14,
                          color: Color(0xff6C6963),
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                      Spacer(),
                      Padding(
                        padding: EdgeInsets.only(right: screenWidth * 0.07),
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
                                fontSize: 14,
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
                SizedBox(height: screenHeight * 0.02),
                Padding(
                  padding: EdgeInsets.only(
                    left: screenWidth * 0.05,
                    right: screenWidth * 0.05,
                    bottom: screenHeight * 0.02,
                  ),
                  child:
                      _isLoading
                          ? CircularProgressIndicator(
                            color: AppColors.primaryButton,
                          )
                          : CustomButton(
                            text: 'LOGIN',
                            onPressed: _handleLogin,
                          ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        thickness: 0.9,
                        indent: screenWidth * 0.06,
                        color: Colors.black,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'or sign in with',
                        style: TextStyle(
                          color: Color(0xff6C6963),
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        thickness: 0.9,
                        endIndent: screenWidth * 0.06,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.03),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: _isLoading ? null : _handleFacebookSignIn,
                      child: Container(
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SvgPicture.asset(
                          'assets/images/facebook.svg',
                          height: screenHeight * 0.025,
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.03),
                    GestureDetector(
                      onTap: _isLoading ? null : _handleGoogleSignIn,
                      child: Container(
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SvgPicture.asset(
                          'assets/images/google.svg',
                          height: screenHeight * 0.025,
                        ),
                      ),
                    ),
                    // if (Platform.isIOS) ...[
                    //   SizedBox(width: screenWidth * 0.03),
                    //   GestureDetector(
                    //     onTap: _isLoading ? null : _handleAppleSignIn,
                    //     child: Container(
                    //       padding: EdgeInsets.all(15),
                    //       decoration: BoxDecoration(
                    //         color: Colors.white,
                    //         border: Border.all(color: Colors.black),
                    //         borderRadius: BorderRadius.circular(8),
                    //       ),
                    //       child: SvgPicture.asset(
                    //         'assets/images/apple.svg',
                    //         height: screenHeight * 0.025,
                    //       ),
                    //     ),
                    //   ),
                    // ],
                  ],
                ),
                SizedBox(height: screenHeight * 0.06),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'Don\'t have an account yet?',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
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
                              fontSize: 16,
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
      ),
    );
  }
}
