import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/screens/register-screen.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/widgets/custom-button.dart';
// import 'package:leaf_em/widgets/dialogue-box-delete-acc.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    'assets/images/home-back.jpg',
                    width: size.width * 1,
                    height: size.height * 0.55,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    bottom: size.height * -0.05,
                    left: size.width * 0.5 - 40,
                    top: size.height * 0.5,
                    child: Container(
                      height: size.height * 0.1,
                      width: size.width * 0.22,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(66),
                        image: DecorationImage(
                          image: AssetImage('assets/images/icon.png'),
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: size.height * 0.06),
              Text(
                'Leaf\'Em With US!',
                style: TextStyle(
                  fontSize: 30,
                  color: Colors.green[600],
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: size.height * 0.02),
              Padding(
                padding: EdgeInsets.only(
                  left: size.width * 0.05,
                  right: size.width * 0.05,
                  bottom: size.height * 0.02,
                ),
                child: CustomButton(
                  text: 'REGISTER',
                  onPressed: () {
                    // showDialog(
                    //   context: context,
                    //   builder: (BuildContext context) {
                    //     return const DeleteAccountDialog();
                    //   },
                    // );
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => Registerscreen()),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Already have an account?',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                      children: [
                        TextSpan(
                          recognizer:
                              TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              SignIn(userType: 'userTypeValue'),
                                    ),
                                  );
                                },
                          text: ' Login',
                          style: TextStyle(
                            // color: Color(0xFF784516),
                            color: Color(0xFFC45632),
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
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
    );
  }
}
