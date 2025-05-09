import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
// import 'package:leaf_em/screens/main-navigation.dart';
// import 'package:leaf_em/widgets/custom-button.dart';

class QuizDetails extends StatefulWidget {
  final List<Map<String, dynamic>> questions;
  final Map<int, String> userAnswers;

  const QuizDetails({
    super.key,
    required this.questions,
    required this.userAnswers,
  });

  @override
  State<QuizDetails> createState() => _QuizDetailsState();
}

class _QuizDetailsState extends State<QuizDetails> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Quiz Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(screenWidth * 0.04),
        itemCount: widget.questions.length,
        itemBuilder: (context, index) {
          final question = widget.questions[index];
          final userAnswer = widget.userAnswers[index];
          final correctAnswer = question['correctAnswer'];
          final options = question['options'];
          return Container(
            margin: EdgeInsets.only(bottom: screenHeight * 0.02),
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  spreadRadius: 1,
                  blurRadius: 5,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Question ${index + 1}',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  question['question'],
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                ...options.map((option) {
                  bool isUserAnswer = userAnswer == option;
                  bool isCorrectAnswer = correctAnswer == option;
                  bool isWrongAnswer = userAnswer != correctAnswer;

                  return Container(
                    margin: EdgeInsets.only(bottom: screenHeight * 0.01),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            isUserAnswer
                                ? (isCorrectAnswer ? Colors.green : Colors.red)
                                : (isCorrectAnswer && isWrongAnswer
                                    ? Colors.green
                                    : AppColors.gray),
                        width: screenWidth * 0.003,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      title: Text(
                        option,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color:
                              isUserAnswer
                                  ? (isCorrectAnswer
                                      ? Colors.green
                                      : Colors.red)
                                  : (isCorrectAnswer && isWrongAnswer
                                      ? Colors.green
                                      : Colors.black),
                        ),
                      ),
                      trailing:
                          isUserAnswer
                              ? Icon(
                                isCorrectAnswer ? null : Icons.cancel,
                                color:
                                    isCorrectAnswer ? Colors.green : Colors.red,
                              )
                              : (isCorrectAnswer && isWrongAnswer
                                  ? Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  )
                                  : null),
                    ),
                  );
                }),
                if (userAnswer != correctAnswer)
                  Padding(
                    padding: EdgeInsets.only(top: screenHeight * 0.01),
                    child: Text(
                      'Correct Answer: $correctAnswer',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: CustomButton(
          text: 'NEXT',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (context) =>
                        MainScreen(userType: 'sitter', initialIndex: 0),
              ),
            );
          },
        ),
      ),
    );
  }
}
