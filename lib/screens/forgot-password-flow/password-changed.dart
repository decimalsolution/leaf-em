import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class PasswordChanged extends StatelessWidget {
  const PasswordChanged({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(size.width * 0.03),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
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
                SizedBox(height: size.height * 0.05),
                Image.asset(
                  'assets/images/successforgot.png',
                  width: size.width * 0.3,
                ),
                SizedBox(height: size.height * 0.05),
                Text(
                  'Password Creation \n Successful',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Medium',
                  ),
                ),
                SizedBox(height: size.height * 0.05),
                Padding(
                  padding: EdgeInsets.all(size.width * 0.03),
                  child: CustomButton(
                    text: 'LOGIN',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => SignIn(userType: ''),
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
