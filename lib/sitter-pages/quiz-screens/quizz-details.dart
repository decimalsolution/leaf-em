import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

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
          final isCorrect = userAnswer == correctAnswer;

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
                    color: AppColors.mediumGreen,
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
                Text(
                  'Your Answer:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Bold',
                    color: isCorrect ? Colors.green : Colors.red,
                  ),
                ),
                Text(
                  userAnswer ?? 'No answer',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                    color: isCorrect ? Colors.green : Colors.red,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  'Correct Answer:',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.lightGreen,
                  ),
                ),
                Text(
                  correctAnswer,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.lightGreen,
                  ),
                ),
                if (!isCorrect)
                  Padding(
                    padding: EdgeInsets.only(top: screenHeight * 0.01),
                    child: Text(
                      'Incorrect',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Bold',
                        color: Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
