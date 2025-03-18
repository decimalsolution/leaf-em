import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/forgot-password-flow/password-changed.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/password-field.dart';

class CreatePasswordScreen extends StatefulWidget {
  @override
  _CreatePasswordScreenState createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: Colors.green[900],
                      size: size.width * 0.06,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(height: size.height * 0.05),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Leaf',
                        style: TextStyle(
                          fontFamily: 'Unbounded',
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: Colors.green[900],
                        ),
                      ),
                      WidgetSpan(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.005,
                            vertical: size.height * 0.015,
                          ),
                          child: Text('🍀', style: TextStyle(fontSize: 20)),
                        ),
                      ),
                      TextSpan(
                        text: 'Em',
                        style: TextStyle(
                          fontSize: 40,
                          fontFamily: 'Unbounded',
                          fontWeight: FontWeight.w900,
                          color: AppColors.lightGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: size.height * 0.05),
                Text(
                  'Create New Password',
                  style: TextStyle(
                    fontSize: 24,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Semibold',
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: size.height * 0.015),
                Text(
                  'Your new password must be different from previously used password.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.gray,
                    fontSize: 16,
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
                        'Password',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Regular',
                        ),
                      ),
                    ),
                    Text(
                      '*',
                      style: TextStyle(color: Colors.red, fontSize: 18),
                    ),
                  ],
                ),
                PasswordField(
                  hintText: 'Enter Your Password',
                  controller: _passwordController,
                ),
                SizedBox(height: size.height * 0.02),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: size.width * 0.03),
                      child: Text(
                        'Confirm Password',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Regular',
                        ),
                      ),
                    ),
                    Text(
                      '*',
                      style: TextStyle(color: Colors.red, fontSize: 18),
                    ),
                  ],
                ),
                PasswordField(
                  hintText: 'Confirm Your Password',
                  controller: _confirmPasswordController,
                ),
                SizedBox(height: size.height * 0.03),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
                  child: CustomButton(
                    text: 'RESET PASSWORD',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => PasswordChanged(),
                        ),
                      );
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
