import 'package:flutter/material.dart';
import 'dart:async';

import 'package:leaf_em/app-colors.dart';

class TestScreen extends StatefulWidget {
  @override
  _TestScreenState createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  int _currentQuestionIndex = 0;
  final Map<int, String> _userAnswers = {};
  Timer? _timer;
  int _secondsRemaining = 30;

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
    // {
    //   'question': 'Which nutrient is most important for leaf growth in plants?',
    //   'options': ['A. Nitrogen', 'B. Phosphorus', 'C. Potassium', 'D. Calcium'],
    //   'correctAnswer': 'A. Nitrogen',
    // },
    // {
    //   'question':
    //       "What should you do if your plant's leaves are turning yellow?",
    //   'options': [
    //     'A. Water it more',
    //     'B. Check for overwatering or nutrient deficiency',
    //     'C. Move it to a darker spot',
    //     'D. Ignore it',
    //   ],
    //   'correctAnswer': 'B. Check for overwatering or nutrient deficiency',
    // },
    // {
    //   'question': 'Which type of soil is best for most indoor plants?',
    //   'options': [
    //     'A. Sandy soil',
    //     'B. Clay soil',
    //     'C. Well-draining potting mix',
    //     'D. Pure compost',
    //   ],
    //   'correctAnswer': 'C. Well-draining potting mix',
    // },
    // {
    //   'question': 'How can you tell if a plant needs water?',
    //   'options': [
    //     'A. The leaves are turning brown and crispy',
    //     'B. The soil feels dry to the touch',
    //     'C. The plant is drooping',
    //     'D. All of the above',
    //   ],
    //   'correctAnswer': 'D. All of the above',
    // },
    // {
    //   'question': 'What is a common sign of too much sunlight for a plant?',
    //   'options': [
    //     'A. Leaves turning pale or scorched',
    //     'B. Leaves growing larger',
    //     'C. Plant growing taller',
    //     'D. Leaves becoming greener',
    //   ],
    //   'correctAnswer': 'A. Leaves turning pale or scorched',
    // },
    // {
    //   'question': 'Which of these plants thrives in low light conditions?',
    //   'options': [
    //     'A. Snake plant',
    //     'B. Cactus',
    //     'C. Sunflower',
    //     'D. Tomato plant',
    //   ],
    //   'correctAnswer': 'A. Snake plant',
    // },
    // {
    //   'question':
    //       'How often should you fertilize indoor plants during their active growing season?',
    //   'options': [
    //     'A. Once a month',
    //     'B. Every two weeks',
    //     'C. Every time you water the plant',
    //     'D. Frequency can vary depending on the type of plant, its size, the type of fertilizer use, light conditions, and more',
    //   ],
    //   'correctAnswer':
    //       'D. Frequency can vary depending on the type of plant, its size, the type of fertilizer use, light conditions, and more',
    // },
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

  void _showResults(BuildContext context) {
    _timer?.cancel();
    int score = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_userAnswers[i] == _questions[i]['correctAnswer']) {
        score++;
      }
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Quiz Results',
              style: TextStyle(
                color: Colors.black,
                fontFamily: 'Outfit-Medium',
                fontSize: 18,
              ),
            ),
            content: Text(
              'You scored $score out of ${_questions.length}!',
              style: TextStyle(
                color: Colors.black,
                fontFamily: 'Outfit-Light',
                fontSize: 16,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text(
                  'OK',
                  style: TextStyle(color: AppColors.darkGreen, fontSize: 14),
                ),
              ),
            ],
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
                        color: Colors.blue.shade900,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      "${_currentQuestionIndex + 1} of ${_questions.length} questions",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                        color: Colors.blue.shade900,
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
                      color: Colors.blue.shade900,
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
