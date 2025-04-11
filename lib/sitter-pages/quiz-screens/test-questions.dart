import 'package:flutter/material.dart';
import 'dart:async';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quizz-details.dart';
import 'package:leaf_em/widgets/custom-button.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';

class TestScreen extends StatefulWidget {
  @override
  _TestScreenState createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  int _currentQuestionIndex = 0;
  final Map<int, String> _userAnswers = {};
  Timer? _timer;
  int _secondsRemaining = 120;

  final List<Map<String, dynamic>> _questions = [
    {
      'question':
          'What are some of the things you should do if you find pests such as spider mites or mealybugs on plants?',
      'options': [
        'A. Use chemical pesticides',
        'B. Introduce predatory insects to the environment',
        'C. Isolate the infested plant from others',
        'D. Any of the above, depending on the severity of the infestation',
      ],
      'correctAnswer':
          'D. Any of the above, depending on the severity of the infestation',
    },
    {
      'question':
          'Which of the following is essential for photosynthesis in plants?',
      'options': [
        'A. Carbon dioxide',
        'B. Oxygen',
        'C. Nitrogen',
        'D. Hydrogen',
      ],
      'correctAnswer': 'A. Carbon dioxide',
    },
    {
      'question': 'What is the primary source of energy for plants?',
      'options': ['A. Water', 'B. Sunlight', 'C. Soil', 'D. Air'],
      'correctAnswer': 'B. Sunlight',
    },
    {
      'question': 'Which nutrient is most important for leaf growth in plants?',
      'options': ['A. Nitrogen', 'B. Phosphorus', 'C. Potassium', 'D. Calcium'],
      'correctAnswer': 'A. Nitrogen',
    },
    {
      'question': 'What is the best way to water plants to prevent root rot?',
      'options': [
        'A. Water the plants every day',
        'B. Water the plants only when the soil is dry',
        'C. Water the plants from the top',
        'D. Water the plants from the bottom',
      ],
      'correctAnswer': 'B. Water the plants only when the soil is dry',
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _timer?.cancel();
          _showTimeUpDialog(context);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')} min ${remainingSeconds.toString().padLeft(2, '0')} sec';
  }

  void _nextQuestion() {
    setState(() {
      if (_currentQuestionIndex < _questions.length - 1) {
        _currentQuestionIndex++;
      } else {
        _showResults(context);
      }
    });
  }

  void _showTimeUpDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Time Up!',
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 18,
                fontFamily: 'Unbounded-Bold',
              ),
            ),
            content: Text(
              'Your time has expired. Let\'s see how you did.',
              style: TextStyle(
                color: AppColors.darkGray,
                fontFamily: 'Outfit-Medium',
                fontSize: 16,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showResults(context);
                },
                child: Text(
                  'View Results',
                  style: TextStyle(
                    color: AppColors.coral,
                    fontFamily: 'Outfit-Bold',
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  void _restartQuiz() {
    setState(() {
      _currentQuestionIndex = 0;
      _userAnswers.clear();
      _secondsRemaining = 120;
    });
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _timer?.cancel();
          _showTimeUpDialog(context);
        }
      });
    });
    Navigator.pop(context); // Close the results dialog
  }

  void _showResults(BuildContext context) async {
    _timer?.cancel();
    int score = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_userAnswers[i] == _questions[i]['correctAnswer']) {
        score++;
      }
    }
    double percentage = (score / _questions.length) * 100;
    int wrongAnswers = _questions.length - score;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('quiz_score', score);
    await prefs.setDouble('quiz_percentage', percentage);

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final statBoxHeight = screenHeight * 0.1;
    final statBoxWidth = screenWidth * 0.35;
    bool isPassing = percentage >= 80;
    String buttonText = isPassing ? 'DONE' : 'RETAKE QUIZ';
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            contentPadding: EdgeInsets.all(screenWidth * 0.05),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Quiz Completed!',
                  style: TextStyle(
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Medium',
                    fontSize: 24,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  isPassing
                      ? 'Here\'s how you performed in the quiz.'
                      : 'You need to score at least 80% to get appointments.',
                  style: TextStyle(
                    color: Colors.black,
                    fontFamily: 'Outfit-Light',
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: screenHeight * 0.18,
                      width: screenWidth * 0.4,
                      child: CircularProgressIndicator(
                        value: percentage / 100,
                        strokeWidth: screenWidth * 0.025,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isPassing ? AppColors.lightGreen : AppColors.coral,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${percentage.toInt()}%',
                          style: TextStyle(
                            fontSize: 28,
                            fontFamily: 'Outfit-Bold',
                            color: AppColors.coral,
                          ),
                        ),
                        Text(
                          'YOUR SCORE',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                            fontFamily: 'Outfit-Bold',
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.02),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatBox(
                      icon: Icons.check_circle,
                      iconColor: Colors.green,
                      value: '100%',
                      label: 'Completion',
                      height: statBoxHeight,
                      width: statBoxWidth,
                    ),
                    _buildStatBox(
                      icon: Icons.question_answer,
                      iconColor: Colors.cyan,
                      value: '${_questions.length}',
                      label: 'Total Questions',
                      height: statBoxHeight,
                      width: statBoxWidth,
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatBox(
                      icon: Icons.check,
                      iconColor: Colors.red,
                      value: '$score',
                      label: 'Correct',
                      height: statBoxHeight,
                      width: statBoxWidth,
                    ),
                    _buildStatBox(
                      icon: Icons.close,
                      iconColor: Colors.brown,
                      value: '$wrongAnswers',
                      label: 'Wrong',
                      height: statBoxHeight,
                      width: statBoxWidth,
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(top: screenHeight * 0.02),
                  child: CustomButton(
                    text: buttonText,
                    onPressed: () {
                      if (isPassing) {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (context) => MainScreen(
                                  userType: 'plantSitter',
                                  initialIndex: 0,
                                ),
                          ),
                        );
                      } else {
                        _restartQuiz();
                      }
                    },
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) => QuizDetails(
                              questions: _questions,
                              userAnswers: _userAnswers,
                            ),
                      ),
                    );
                  },
                  child: Text(
                    'View Result Detail',
                    style: TextStyle(
                      color: AppColors.coral,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.solid,
                      decorationColor: AppColors.coral,
                      fontFamily: 'Outfit-Bold',
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildStatBox({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required double height,
    required double width,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return SizedBox(
      height: height,
      width: width,
      child: Container(
        padding: EdgeInsets.all(screenWidth * 0.02),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: iconColor, size: screenWidth * 0.06),
                SizedBox(width: screenWidth * 0.02),
                Text(value, style: TextStyle(fontSize: 16)),
              ],
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.darkGray,
                fontFamily: 'Outfit-Medium',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.green),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _currentQuestionIndex == _questions.length - 1
                  ? "Great, You're Almost done!"
                  : 'Test your Plant Sitter Skills',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.lightGreen,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      "${_currentQuestionIndex + 1} of ${_questions.length} questions",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.lightGreen,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.02,
                    vertical: screenHeight * 0.01,
                  ),
                  decoration: BoxDecoration(
                    color:
                        _secondsRemaining <= 60
                            ? AppColors.primaryButton
                            : AppColors.yellow,
                    borderRadius: BorderRadius.circular(screenWidth * 0.01),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.timelapse_sharp,
                        color: Colors.white,
                        size: screenWidth * 0.05,
                      ),
                      SizedBox(width: screenWidth * 0.01),
                      Text(
                        _formatTime(_secondsRemaining),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontFamily: 'Outfit-Light',
                          fontWeight:
                              _secondsRemaining <= 60
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.015),
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / _questions.length,
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.yellow),
              minHeight: 5,
            ),
            SizedBox(height: screenHeight * 0.03),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.02,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    spreadRadius: 2,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${_currentQuestionIndex + 1}. ${_questions[_currentQuestionIndex]['question']}",
                    style: TextStyle(
                      fontFamily: 'Outfit-Bold',
                      fontSize: 18,
                      color: AppColors.mediumGreen,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  ..._questions[_currentQuestionIndex]['options'].map(
                    (option) => RadioListTile<String>(
                      value: option,
                      groupValue: _userAnswers[_currentQuestionIndex],
                      onChanged: (value) {
                        setState(() {
                          _userAnswers[_currentQuestionIndex] = value!;
                        });
                      },
                      title: Text(
                        option,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.darkGray,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                      activeColor: AppColors.coral,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    child: ElevatedButton(
                      onPressed:
                          _userAnswers[_currentQuestionIndex] != null
                              ? _nextQuestion
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                        minimumSize: Size(double.infinity, screenHeight * 0.06),
                      ),
                      child: Text(
                        _currentQuestionIndex == _questions.length - 1
                            ? 'FINISH'
                            : 'CONTINUE',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontFamily: 'Outfit-Bold',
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
  }
}
