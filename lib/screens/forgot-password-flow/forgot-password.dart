import 'package:flutter/material.dart';
import 'package:leaf_em/screens/forgot-password-flow/code-confirmation.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class ForgotPassword extends StatelessWidget {
  const ForgotPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_sharp, color: Colors.green[900]),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: size.height * 0.18),
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Leaf',
                        style: TextStyle(
                          fontFamily: 'Unbounded',
                          fontSize: 48,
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
                          child: Text('🍀', style: TextStyle(fontSize: 24)),
                        ),
                      ),
                      TextSpan(
                        text: 'Em',
                        style: TextStyle(
                          fontSize: 48,
                          fontFamily: 'Unbounded',
                          fontWeight: FontWeight.w900,
                          color: Colors.green[400],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: size.height * 0.03),
            Text(
              'Forgot Password?',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: Colors.green[800],
              ),
            ),
            SizedBox(height: size.height * 0.01),
            Text(
              'No worries, we will send you reset instructions.',
              style: TextStyle(
                fontSize: 17,
                color: Colors.black54,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: size.height * 0.03),
            // Padding(
            //   padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
            //   child: TextField(
            //     decoration: InputDecoration(
            //       hintText: 'Enter Your Email Address',
            //       hintStyle: TextStyle(
            //         color: Colors.grey,
            //         fontSize: 18,
            //         fontWeight: FontWeight.w900,
            //         fontFamily: 'Outfit',
            //       ),
            //       contentPadding: EdgeInsets.only(
            //         left: size.width * 0.03,
            //         top: size.height * 0.02,
            //         bottom: size.height * 0.02,
            //       ),
            //       focusedBorder: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(size.width * 0.01),
            //         borderSide: BorderSide(
            //           color: Colors.green[900]!,
            //           width: size.width * 0.003,
            //         ),
            //       ),
            //       border: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(size.width * 0.01),
            //         borderSide: BorderSide(
            //           color: Colors.green[900]!,
            //           width: size.width * 0.002,
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
            CustomTextInput(
              placeholder: 'Enter Your Email Address',
              hasError: false,
              errorText: null,
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: size.height * 0.03),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.06),
              child: CustomButton(
                text: 'GET PASSWORD RESET CODE',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ConfirmCodeScreen(),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: size.height * 0.03),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Back to',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: size.width * 0.01),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => SignIn(userType: 'userTypeValue'),
                      ),
                    );
                  },
                  child: Text(
                    'Login',
                    style: TextStyle(
                      color: Colors.red[900],
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
