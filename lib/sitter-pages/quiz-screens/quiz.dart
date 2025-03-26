import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-questions.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class Quiz extends StatefulWidget {
  final String userType;
  const Quiz({super.key, required this.userType});

  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Text(
              'Ready to take the quiz?',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.lightGreen,
                fontFamily: 'Outfit-Bold',
              ),
            ),
            // Padding(
            //   padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.center,
            //     children: [
            //       Text(
            //         'Ready to take the quiz?',
            //         style: TextStyle(
            //           fontSize: 18,
            //           color: AppColors.lightGreen,
            //           fontFamily: 'Outfit-Bold',
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.015,
              ),
              child: ProgressDivider(userType: widget.userType, currentStep: 6),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: screenHeight * 0.05),
                    Image.asset(
                      'assets/images/plants.png',
                      height: screenHeight * 0.25,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      'Test your knowledge with a quiz!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Unbounded-Bold',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      'You need to score at least 80% to pass the quiz and start accepting appointments. You can retake the quiz as many times as you need to!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Outfit-Thin',
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.05),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.1,
                        vertical: screenHeight * 0.02,
                      ),
                      child: CustomButton(
                        text: 'START QUIZ',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TestScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
