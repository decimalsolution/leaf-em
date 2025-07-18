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
import 'package:leaf_em/models/user.dart' as userModel;
import 'package:leaf_em/services/auth_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'dart:io' show Platform;
import 'package:leaf_em/utils/auth_navigator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:device_info_plus/device_info_plus.dart';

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

  /// Gets the Firebase FCM token
  Future<String?> _getFirebaseToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      return token;
    } catch (e) {
      print('Error getting Firebase token: $e');
      return null;
    }
  }

  /// Gets the device ID
  Future<String?> _getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor;
      } else if (Platform.isMacOS) {
        final macInfo = await deviceInfo.macOsInfo;
        return macInfo.systemGUID;
      } else if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        return windowsInfo.deviceId;
      } else if (Platform.isLinux) {
        final linuxInfo = await deviceInfo.linuxInfo;
        return linuxInfo.machineId;
      } else {
        return null;
      }
    } catch (e) {
      print('Error obtaining device id: $e');
      return null;
    }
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
      final user = userModel.User.fromJson(userJson);
      context.read<UserBloc>().add(SetUser(user));

      // Save tokens
      final accessToken = result['data']['accessToken'];
      final refreshToken = result['data']['refreshToken'];

      await AuthStorage().saveTokens(
        accessToken,
        refreshToken,
        rememberMe: isChecked,
      );
      await checkAuthAndNavigate(
        context,
        user: user,
        signInDelay: Duration.zero,
        loadFromStorage: false,
      );

      // Only show success dialog if user is not onboarded
      if (!user.isOnboarded) {
        _showSuccessDialog();
      }
    } else {
      // Dismiss keyboard first to ensure SnackBar is visible
      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Login failed'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 16,
            right: 16,
          ),
          backgroundColor: Colors.red.shade600,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final loggedIn = await GoogleSignIn().isSignedIn();
      if (loggedIn) {
        await GoogleSignIn().signOut();
      }
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      final googleAuth = await googleUser?.authentication;
      print("googleAuth: ${googleAuth?.accessToken}");
      final idToken = googleAuth?.idToken;
      print("idToken: $idToken");

      UserCredential? userCredential;

      if (Platform.isAndroid) {
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth?.accessToken,
          idToken: idToken,
        );

        userCredential = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );
      }

      if ((googleUser == null || idToken == null) && Platform.isIOS) {
        // User cancelled or token unavailable
        setState(() => _isLoading = false);
        return;
      }

      // Get Firebase token and device ID
      final firebaseToken = await _getFirebaseToken();
      final deviceId = await _getDeviceId();

      final authService = AuthService();
      final result = await authService.loginWithSocial(
        idToken ?? '',
        'google',
        Platform.isIOS,
        email: userCredential?.user?.email,
        firstName: userCredential?.additionalUserInfo?.profile?['given_name'],
        lastName: userCredential?.additionalUserInfo?.profile?['family_name'],
        idToken: userCredential?.additionalUserInfo?.profile?['id'],
        firebaseToken: firebaseToken,
        deviceId: deviceId,
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (result['success'] == true) {
        final userJson = result['data']['user'] ?? result['data'];
        final user = userModel.User.fromJson(userJson);
        context.read<UserBloc>().add(SetUser(user));

        final accessToken = result['data']['accessToken'];
        final refreshToken = result['data']['refreshToken'];

        await AuthStorage().saveTokens(
          accessToken,
          refreshToken,
          rememberMe: true,
        );

        await checkAuthAndNavigate(
          context,
          user: user,
          signInDelay: Duration.zero,
          loadFromStorage: false,
        );

        // Only show success dialog if user is not onboarded
        if (!user.isOnboarded) {
          _showSuccessDialog();
        }
      } else {
        // Dismiss keyboard first to ensure SnackBar is visible
        FocusScope.of(context).unfocus();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Google login failed'),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              left: 16,
              right: 16,
            ),
            backgroundColor: Colors.red.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (error) {
      setState(() => _isLoading = false);
      // Dismiss keyboard first to ensure SnackBar is visible
      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Google sign-in failed: $error'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 16,
            right: 16,
          ),
          backgroundColor: Colors.red.shade600,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Future<void> _handleFacebookSignIn() async {
    setState(() => _isLoading = true);
    try {
      final LoginResult fbResult = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (fbResult.status == LoginStatus.success) {
        final AccessToken fbToken = fbResult.accessToken!;

        print("fbToken: ${fbToken.tokenString}");

        // Get Firebase token and device ID
        final firebaseToken = await _getFirebaseToken();
        final deviceId = await _getDeviceId();

        final authService = AuthService();
        final result = await authService.loginWithSocial(
          fbToken.tokenString,
          'facebook',
          Platform.isIOS,
          firebaseToken: firebaseToken,
          deviceId: deviceId,
        );

        setState(() => _isLoading = false);

        if (!mounted) return;

        if (result['success'] == true) {
          final userJson = result['data']['user'] ?? result['data'];
          final user = userModel.User.fromJson(userJson);
          context.read<UserBloc>().add(SetUser(user));

          final accessToken = result['data']['accessToken'];
          final refreshToken = result['data']['refreshToken'];

          await AuthStorage().saveTokens(
            accessToken,
            refreshToken,
            rememberMe: true,
          );

          await checkAuthAndNavigate(
            context,
            user: user,
            signInDelay: Duration.zero,
            loadFromStorage: false,
          );

          // Only show success dialog if user is not onboarded
          if (!user.isOnboarded) {
            _showSuccessDialog();
          }
        } else {
          // Dismiss keyboard first to ensure SnackBar is visible
          FocusScope.of(context).unfocus();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Facebook login failed'),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 16,
                right: 16,
              ),
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      } else {
        setState(() => _isLoading = false);
        if (fbResult.status != LoginStatus.cancelled) {
          // Dismiss keyboard first to ensure SnackBar is visible
          FocusScope.of(context).unfocus();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Facebook sign-in failed: ${fbResult.message ?? 'Unknown error'}',
              ),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 16,
                right: 16,
              ),
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      }
    } catch (error) {
      setState(() => _isLoading = false);
      // Dismiss keyboard first to ensure SnackBar is visible
      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Facebook sign-in failed: $error'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 16,
            right: 16,
          ),
          backgroundColor: Colors.red.shade600,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Future<void> _handleAppleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final idToken = credential.identityToken;
      if (idToken == null) {
        setState(() => _isLoading = false);
        // Dismiss keyboard first to ensure SnackBar is visible
        FocusScope.of(context).unfocus();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Apple sign-in failed: No token'),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              left: 16,
              right: 16,
            ),
            backgroundColor: Colors.red.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
        return;
      }

      // Get Firebase token and device ID
      final firebaseToken = await _getFirebaseToken();
      final deviceId = await _getDeviceId();

      final authService = AuthService();
      final result = await authService.loginWithSocial(
        idToken,
        'apple',
        Platform.isIOS,
        firstName: credential.givenName,
        lastName: credential.familyName,
        firebaseToken: firebaseToken,
        deviceId: deviceId,
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (result['success'] == true) {
        final userJson = result['data']['user'] ?? result['data'];
        final user = userModel.User.fromJson(userJson);
        context.read<UserBloc>().add(SetUser(user));

        final accessToken = result['data']['accessToken'];
        final refreshToken = result['data']['refreshToken'];

        await AuthStorage().saveTokens(
          accessToken,
          refreshToken,
          rememberMe: true,
        );

        await checkAuthAndNavigate(
          context,
          user: user,
          signInDelay: Duration.zero,
          loadFromStorage: false,
        );

        // Only show success dialog if user is not onboarded
        if (!user.isOnboarded) {
          _showSuccessDialog();
        }
      } else {
        // Dismiss keyboard first to ensure SnackBar is visible
        FocusScope.of(context).unfocus();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Apple login failed'),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              left: 16,
              right: 16,
            ),
            backgroundColor: Colors.red.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (error) {
      setState(() => _isLoading = false);
      // Dismiss keyboard first to ensure SnackBar is visible
      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Apple sign-in failed: $error'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 16,
            right: 16,
          ),
          backgroundColor: Colors.red.shade600,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (BuildContext context) {
        final double screenWidth = MediaQuery.of(context).size.width;
        final double screenHeight = MediaQuery.of(context).size.height;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 16,
          backgroundColor: Colors.transparent,
          child: Container(
            width: screenWidth * 0.9,
            constraints: BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success header with gradient background
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.03),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.mediumGreen, AppColors.lightGreen],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Success icon with layered design
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: Container(
                          margin: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(27),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: AppColors.mediumGreen,
                            size: 32,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      Text(
                        'Login Successful!',
                        style: TextStyle(
                          fontSize: 22,
                          fontFamily: 'Unbounded-Bold',
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Content section
                Padding(
                  padding: EdgeInsets.all(screenWidth * 0.06),
                  child: Column(
                    children: [
                      // Welcome illustration
                      Container(
                        width: screenWidth * 0.2,
                        height: screenWidth * 0.2,
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/icons/leaf-circle.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.02),

                      // Success message
                      Text(
                        'Welcome to Leaf\'Em!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit-Bold',
                          color: AppColors.darkGreen,
                          height: 1.3,
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.01),

                      // Description
                      Text(
                        'You\'ve successfully logged in. Complete your profile to start using the app.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'Outfit-Regular',
                          color: AppColors.darkGray,
                          height: 1.4,
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.03),

                      // Action button
                      Container(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.mediumGreen,
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shadowColor: AppColors.mediumGreen.withOpacity(0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.018,
                            ),
                          ),
                          child: Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
                SizedBox(height: screenHeight * 0.01),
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
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isChecked = !isChecked;
                    });
                  },
                  child: Padding(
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
                    if (Platform.isIOS) ...[
                      SizedBox(width: screenWidth * 0.03),
                      GestureDetector(
                        onTap: _isLoading ? null : _handleAppleSignIn,
                        child: Container(
                          padding: EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SvgPicture.asset(
                            'assets/images/apple.svg',
                            height: screenHeight * 0.025,
                          ),
                        ),
                      ),
                    ],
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
