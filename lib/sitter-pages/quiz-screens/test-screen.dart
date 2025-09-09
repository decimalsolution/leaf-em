import 'package:flutter/material.dart';
import 'dart:async';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quiz-timeout-screen.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quizz-details.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/quiz_service.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/exhausted-all-attempts-screen.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  _TestScreenState createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> with TickerProviderStateMixin {
  int _currentQuestionIndex = 0;
  final Map<int, String> _userAnswers = {};
  Timer? _timer;
  int _secondsRemaining = 180;
  int _currentAttempts = 0;
  int _recentAttempts = 0;
  int _totalAllowedRecentAttempts = 0;
  bool _alreadyPassed = false;
  int _totalAttempts = 0;
  DateTime? _lockUntil;
  bool _isLoading = true;
  String? _errorMessage;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  List<Map<String, dynamic>> _questions = [];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
    _loadAttemptsFromApi();
  }

  Future<void> _loadAttemptsFromApi() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final quizService = QuizService();
    final result = await quizService.fetchQuizAttempts();
    if (result['success'] == true && result['data'] != null) {
      final data = result['data'];
      setState(() {
        _currentAttempts = data['current_attempts'] ?? 0;
        _totalAttempts = data['total_attempts'] ?? 6;
        _recentAttempts = data['recent_attempts'] ?? 0;
        _totalAllowedRecentAttempts =
            data['total_allowed_recent_attempts'] ?? 0;
        _alreadyPassed = data['already_passed'] ?? false;
      });

      // Automatically redirect if already passed
      if (_alreadyPassed) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => MainScreen(initialIndex: 0),
            ),
            (route) => false,
          );
        });
        return;
      }

      if (_currentAttempts > _totalAttempts) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => ExhaustedAllAttemptsScreen(),
            ),
            (route) => false,
          );
        });
        return;
      }
      if (_recentAttempts >= _totalAllowedRecentAttempts &&
          _totalAllowedRecentAttempts > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder:
                  (context) => QuizTimeoutScreen(
                    unlockTime: DateTime.now().add(Duration(hours: 12)),
                  ),
            ),
            (route) => false,
          );
        });
        return;
      }
      await _fetchQuestions();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result['message'] ?? 'Failed to load attempts.';
      });
    }
  }

  Future<void> _fetchQuestions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final quizService = QuizService();
    final result = await quizService.fetchQuizQuestions();
    if (result['success'] == true && result['data'] != null) {
      final List apiQuestions = result['data'];
      _questions =
          apiQuestions.map<Map<String, dynamic>>((q) {
            return {
              'question': q['description'],
              'options':
                  (q['answers'] as List)
                      .map((a) => a['title'] as String)
                      .toList(),
              'correctAnswer':
                  (q['answers'] as List).firstWhere(
                    (a) => a['is_correct'] == true,
                  )['title'],
              'raw': q, // keep raw for possible future use
            };
          }).toList();
      setState(() {
        _isLoading = false;
        _currentQuestionIndex = 0;
        _userAnswers.clear();
        _secondsRemaining = 180;
      });
      if (_currentAttempts < _totalAttempts) {
        _startTimer();
        _fadeController.forward();
      }
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result['message'] ?? 'Failed to load questions.';
      });
    }
  }

  void _startTimer() {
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

  Future<void> _saveAttemptData() async {
    // This method is removed as per the instructions
  }

  Future<void> _resetTimeBasedAttempts() async {
    // This method is removed as per the instructions
  }

  Future<bool> _decrementAttempts() async {
    if (_totalAttempts == _currentAttempts) return true;

    setState(() {
      _currentAttempts = _currentAttempts + 1;
    });

    // // Check if all total attempts are exhausted
    // if (_totalAttempts == _currentAttempts) {
    //   _navigateToSignInScreen();
    //   return true;
    // }

    // Check if current time-based attempts are exhausted
    if (_currentAttempts == _totalAttempts) {
      await _lockQuizAndNavigate();
      return true;
    }

    return false;
  }

  Future<void> _lockQuizAndNavigate() async {
    setState(() {
      _lockUntil = DateTime.now().add(Duration(hours: 12));
      _currentAttempts = 0;
    });

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            backgroundColor: Colors.white,
            contentPadding: EdgeInsets.all(screenWidth * 0.06),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.yellow.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(
                    Icons.schedule_rounded,
                    size: screenWidth * 0.12,
                    color: AppColors.yellow,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'Quiz Attempts Exhausted',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 20,
                    fontFamily: 'Unbounded-Bold',
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  'You have used your $_totalAllowedRecentAttempts attempts. You can try again in 12 hours.\n\nTotal attempts remaining: ${_totalAttempts - _currentAttempts}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.gray,
                    fontFamily: 'Outfit-Medium',
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                CustomButton(
                  text: 'UNDERSTOOD',
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                QuizTimeoutScreen(unlockTime: _lockUntil!),
                      ),
                      (route) => false,
                    );
                  },
                  backgroundColor: AppColors.mediumGreen,
                ),
              ],
            ),
          ),
    );
  }

  void _navigateToMainScreen() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => MainScreen(initialIndex: 0)),
      (route) => false,
    );
  }

  void _navigateToSignInScreen() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => SignIn(userType: '')),
      (route) => false,
    );

    // Only show this dialog if total attempts are truly exhausted
    if (_totalAttempts <= 0) {
      final screenWidth = MediaQuery.of(context).size.width;
      final screenHeight = MediaQuery.of(context).size.height;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.05),
              ),
              backgroundColor: Colors.white,
              contentPadding: EdgeInsets.all(screenWidth * 0.06),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(
                      Icons.block_rounded,
                      size: screenWidth * 0.12,
                      color: AppColors.coral,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'All Quiz Attempts Exhausted',
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 20,
                      fontFamily: 'Unbounded-Bold',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'You have used all 6 of your quiz attempts. Please contact support for assistance.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.gray,
                      fontFamily: 'Outfit-Medium',
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  CustomButton(
                    text: 'CONTACT SUPPORT',
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    backgroundColor: AppColors.coral,
                  ),
                ],
              ),
            ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')} min ${remainingSeconds.toString().padLeft(2, '0')} sec';
  }

  void _nextQuestion() {
    _fadeController.reset();
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      _fadeController.forward();
    } else {
      _showResults(context);
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _fadeController.reset();
      setState(() {
        _currentQuestionIndex--;
      });
      _fadeController.forward();
    }
  }

  void _showTimeUpDialog(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            backgroundColor: Colors.white,
            contentPadding: EdgeInsets.all(screenWidth * 0.06),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(
                    Icons.access_time_filled,
                    size: screenWidth * 0.12,
                    color: AppColors.coral,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'Time\'s Up!',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 22,
                    fontFamily: 'Unbounded-Bold',
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  'Your time has expired. Let\'s see how you performed in the quiz.',
                  style: TextStyle(
                    color: AppColors.gray,
                    fontFamily: 'Outfit-Medium',
                    fontSize: 16,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.03),
                CustomButton(
                  text: 'VIEW RESULTS',
                  onPressed: () {
                    Navigator.pop(context);
                    _showResults(context);
                  },
                  backgroundColor: AppColors.coral,
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _restartQuiz() async {
    Navigator.pop(context);
    await _loadAttemptsFromApi();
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
    bool isPassing = percentage >= 80;

    // Prepare answers payload for submission
    List<Map<String, String>> answersPayload = [];
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final userAnswer = _userAnswers[i];
      if (userAnswer != null) {
        final answerObj = (q['raw']['answers'] as List).firstWhere(
          (a) => a['title'] == userAnswer,
          orElse: () => null,
        );
        if (answerObj != null) {
          answersPayload.add({
            'question_id': q['raw']['_id'],
            'answer_id': answerObj['_id'],
          });
        } else {
          answersPayload.add({'question_id': q['raw']['_id'], 'answer_id': ''});
        }
      } else {
        answersPayload.add({'question_id': q['raw']['_id'], 'answer_id': ''});
      }
    }
    int timeElapsed = 180 - _secondsRemaining;

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    // Submit quiz
    final quizService = QuizService();
    final submitResult = await quizService.submitQuiz(
      answers: answersPayload,
      timeElapsed: timeElapsed,
    );

    Navigator.pop(context); // Remove loading dialog

    if (submitResult['success'] != true) {
      // Show improved error dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          final screenWidth = MediaQuery.of(context).size.width;
          final screenHeight = MediaQuery.of(context).size.height;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            backgroundColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.07,
              vertical: screenHeight * 0.04,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  color: AppColors.coral,
                  size: screenWidth * 0.15,
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'Submission Failed',
                  style: TextStyle(
                    color: AppColors.coral,
                    fontFamily: 'Unbounded-Bold',
                    fontSize: 22,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  submitResult['message'] ??
                      'We couldn\'t submit your quiz. Please check your connection or try again shortly.',
                  style: TextStyle(
                    color: AppColors.darkGray,
                    fontFamily: 'Outfit-Medium',
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.03),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coral,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.015,
                        ),
                      ),
                      icon: Icon(Icons.refresh, color: Colors.white),
                      label: Text(
                        'Retry',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                      onPressed: () async {
                        Navigator.pop(context);
                        setState(() {
                          _isLoading = true;
                        });
                        _userAnswers.clear();
                        _currentQuestionIndex = 0;
                        _secondsRemaining = 180;
                        _timer?.cancel();
                        await _fetchQuestions();
                        // _fetchQuestions will set _isLoading = false and start timer if needed
                      },
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Close',
                        style: TextStyle(
                          color: AppColors.coral,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
      return;
    }

    // Capture attempts BEFORE decrement for dialog logic
    int attemptsBefore = _currentAttempts;
    int totalAttemptsBefore = _totalAttempts;
    int recentAttemptsBefore = _recentAttempts;
    int totalAllowedRecentAttemptsBefore = _totalAllowedRecentAttempts;

    if (!isPassing) {
      // Only decrement if the user failed
      bool wasHandled = await _decrementAttempts();
      if (wasHandled) return;
    }

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final statBoxHeight = screenHeight * 0.1;
    final statBoxWidth = screenWidth * 0.35;

    String buttonText =
        isPassing
            ? 'DONE'
            : (recentAttemptsBefore < totalAllowedRecentAttemptsBefore
                ? 'RETAKE QUIZ'
                : attemptsBefore == totalAttemptsBefore
                ? 'SIGN IN'
                : 'TRY AGAIN');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: Colors.white,
            insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: screenHeight * 0.85,
                maxWidth: screenWidth * 0.9,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Compact Header
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors:
                              isPassing
                                  ? [
                                    AppColors.lightGreen,
                                    AppColors.mediumGreen,
                                  ]
                                  : [AppColors.coral, AppColors.primaryButton],
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            isPassing
                                ? Icons.celebration_rounded
                                : Icons.try_sms_star_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                          SizedBox(height: 8),
                          Text(
                            isPassing ? 'Congratulations!' : 'Quiz Completed!',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Unbounded-Bold',
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Content Section
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Compact Score Circle
                          Container(
                            margin: EdgeInsets.only(bottom: 16),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  height: 100,
                                  width: 100,
                                  child: CircularProgressIndicator(
                                    value: percentage / 100,
                                    strokeWidth: 6,
                                    backgroundColor: Colors.grey[200],
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      isPassing
                                          ? AppColors.lightGreen
                                          : AppColors.coral,
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${percentage.toInt()}%',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontFamily: 'Unbounded-Bold',
                                        color:
                                            isPassing
                                                ? AppColors.darkGreen
                                                : AppColors.coral,
                                      ),
                                    ),
                                    Text(
                                      'SCORE',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.gray,
                                        fontFamily: 'Outfit-Bold',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Compact Status Message
                          Container(
                            padding: EdgeInsets.all(12),
                            margin: EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color:
                                  isPassing
                                      ? AppColors.lightGreen.withOpacity(0.1)
                                      : AppColors.coral.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    isPassing
                                        ? AppColors.lightGreen
                                        : AppColors.coral,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              isPassing
                                  ? 'Excellent! You\'ve passed the quiz and can now receive appointments.'
                                  : _currentAttempts > 0
                                  ? 'You need 80% to get appointments.\n$_currentAttempts attempts done, ${_totalAllowedRecentAttempts - _recentAttempts} total remaining.'
                                  : _totalAttempts <= 0
                                  ? 'All 6 quiz attempts used. Contact support for assistance.'
                                  : 'You need 80% to get appointments.\nNo attempts left for 12 hours. (${_totalAttempts - _currentAttempts} total remaining)',
                              style: TextStyle(
                                color:
                                    isPassing
                                        ? AppColors.darkGreen
                                        : AppColors.coral,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 12,
                                height: 1.3,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          // Compact Stats Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildCompactStat(
                                icon: Icons.quiz_rounded,
                                iconColor: AppColors.turquoise,
                                value: '${_questions.length}',
                                label: 'Questions',
                              ),
                              _buildCompactStat(
                                icon: Icons.check_circle_rounded,
                                iconColor: AppColors.lightGreen,
                                value: '$score',
                                label: 'Correct',
                              ),
                              _buildCompactStat(
                                icon: Icons.cancel_rounded,
                                iconColor: AppColors.coral,
                                value: '$wrongAnswers',
                                label: 'Wrong',
                              ),
                              _buildCompactStat(
                                icon: Icons.schedule_rounded,
                                iconColor: AppColors.yellow,
                                value: '${(180 - _secondsRemaining) ~/ 60}m',
                                label: 'Time',
                              ),
                            ],
                          ),

                          SizedBox(height: 20),

                          // Action Buttons
                          CustomButton(
                            text: buttonText,
                            backgroundColor:
                                isPassing
                                    ? AppColors.lightGreen
                                    : AppColors.primaryButton,
                            height: 44,
                            onPressed: () {
                              if (isPassing) {
                                // Update SetupProgressCubit for 'quiz' step
                                final steps =
                                    context.read<SetupProgressCubit>().state;
                                if (!steps.contains('quiz')) {
                                  steps.add('quiz');
                                  if (mounted) {
                                    context
                                        .read<SetupProgressCubit>()
                                        .setCompletedSteps(steps);
                                  }
                                }
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            MainScreen(initialIndex: 0),
                                  ),
                                );
                              } else if (_currentAttempts > 0 &&
                                  _totalAttempts > 0) {
                                _restartQuiz();
                              } else if (_totalAttempts <= 0) {
                                Navigator.pop(context);
                                _navigateToSignInScreen();
                              } else {
                                Navigator.pop(context);
                                _lockQuizAndNavigate();
                              }
                            },
                          ),

                          SizedBox(height: 8),

                          // TextButton(
                          //   onPressed: () {
                          //     Navigator.pop(context);
                          //     Navigator.of(context).push(
                          //       MaterialPageRoute(
                          //         builder:
                          //             (context) => QuizDetails(
                          //               questions: _questions,
                          //               userAnswers: _userAnswers,
                          //             ),
                          //       ),
                          //     );
                          //   },
                          //   child: Text(
                          //     'View Detailed Results',
                          //     style: TextStyle(
                          //       color: AppColors.darkGreen,
                          //       decoration: TextDecoration.underline,
                          //       decorationColor: AppColors.darkGreen,
                          //       fontFamily: 'Outfit-Bold',
                          //       fontSize: 12,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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
    return Container(
      height: height,
      width: width,
      margin: EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, AppColors.cream.withOpacity(0.3)],
        ),
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(icon, color: iconColor, size: screenWidth * 0.05),
            ),
            SizedBox(height: screenHeight * 0.008),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.005),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.gray,
                fontFamily: 'Outfit-Medium',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactStat({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Bold',
            color: AppColors.darkGreen,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.gray,
            fontFamily: 'Outfit-Medium',
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.08),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(screenWidth * 0.05),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkGreen.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.lightGreen,
                      ),
                      strokeWidth: 3,
                    ),
                    SizedBox(height: screenHeight * 0.03),
                    Text(
                      'Loading Quiz...',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 18,
                        fontFamily: 'Outfit-Medium',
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

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: Container(
            margin: EdgeInsets.all(screenWidth * 0.08),
            padding: EdgeInsets.all(screenWidth * 0.06),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
              boxShadow: [
                BoxShadow(
                  color: AppColors.coral.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: screenWidth * 0.15,
                  color: AppColors.coral,
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'Oops! Something went wrong',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 20,
                    fontFamily: 'Unbounded-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: AppColors.gray,
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.03),
                CustomButton(
                  text: 'TRY AGAIN',
                  onPressed: _fetchQuestions,
                  backgroundColor: AppColors.lightGreen,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: Container(
            margin: EdgeInsets.all(screenWidth * 0.08),
            padding: EdgeInsets.all(screenWidth * 0.06),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.quiz_outlined,
                  size: screenWidth * 0.15,
                  color: AppColors.mediumGreen,
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'No Quiz Available',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 20,
                    fontFamily: 'Unbounded-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  'There are no quiz questions available at the moment.',
                  style: TextStyle(
                    color: AppColors.gray,
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Plant Care Quiz',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh, color: Colors.white, size: 16),
                SizedBox(width: 4),
                Text(
                  '$_currentAttempts/$_totalAttempts',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Outfit-Bold',
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Compact Header Section with Gradient
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.darkGreen, AppColors.mediumGreen],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenHeight * 0.015,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Progress Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentQuestionIndex == _questions.length - 1
                                    ? "Almost Done!"
                                    : 'Plant Care Quiz',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'Unbounded-Bold',
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                "Question ${_currentQuestionIndex + 1} of ${_questions.length}",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontFamily: 'Outfit-Medium',
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Timer
                        AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale:
                                  _secondsRemaining <= 60
                                      ? _pulseAnimation.value
                                      : 1.0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      _secondsRemaining <= 60
                                          ? AppColors.coral
                                          : Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow:
                                      _secondsRemaining <= 60
                                          ? [
                                            BoxShadow(
                                              color: AppColors.coral
                                                  .withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                          : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.access_time_rounded,
                                      color:
                                          _secondsRemaining <= 60
                                              ? Colors.white
                                              : Colors.white.withOpacity(0.9),
                                      size: 16,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      _formatTime(_secondsRemaining),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            _secondsRemaining <= 60
                                                ? Colors.white
                                                : Colors.white.withOpacity(0.9),
                                        fontFamily: 'Outfit-Bold',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.012),
                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_currentQuestionIndex + 1) / _questions.length,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.yellow,
                        ),
                        minHeight: 6,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.008),
                    // Skip Button
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          _timer?.cancel();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => MainScreen(initialIndex: 0),
                            ),
                          );
                        },
                        child: Text(
                          'Skip Quiz',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontFamily: 'Outfit-Medium',
                            fontSize: 12,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Question Section
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.015,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(screenWidth * 0.04),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkGreen.withOpacity(0.08),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Compact Question Header
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(screenWidth * 0.04),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen.withOpacity(0.08),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(screenWidth * 0.04),
                              topRight: Radius.circular(screenWidth * 0.04),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.lightGreen,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Text(
                                  'Q${_currentQuestionIndex + 1}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _questions[_currentQuestionIndex]['question'],
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 16,
                                    color: AppColors.darkGreen,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Compact Options Section
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(screenWidth * 0.04),
                            child: Column(
                              children: [
                                Expanded(
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    itemCount:
                                        _questions[_currentQuestionIndex]['options']
                                            .length,
                                    itemBuilder: (context, index) {
                                      final option =
                                          _questions[_currentQuestionIndex]['options'][index];
                                      final isSelected =
                                          _userAnswers[_currentQuestionIndex] ==
                                          option;

                                      return AnimatedContainer(
                                        duration: Duration(milliseconds: 200),
                                        margin: EdgeInsets.only(bottom: 8),
                                        decoration: BoxDecoration(
                                          color:
                                              isSelected
                                                  ? AppColors.lightGreen
                                                      .withOpacity(0.1)
                                                  : Colors.grey[50],
                                          border: Border.all(
                                            color:
                                                isSelected
                                                    ? AppColors.lightGreen
                                                    : Colors.grey[300]!,
                                            width: isSelected ? 2 : 1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow:
                                              isSelected
                                                  ? [
                                                    BoxShadow(
                                                      color: AppColors
                                                          .lightGreen
                                                          .withOpacity(0.15),
                                                      blurRadius: 5,
                                                      offset: const Offset(
                                                        0,
                                                        1,
                                                      ),
                                                    ),
                                                  ]
                                                  : null,
                                        ),
                                        child: RadioListTile<String>(
                                          value: option,
                                          groupValue:
                                              _userAnswers[_currentQuestionIndex],
                                          onChanged: (value) {
                                            setState(() {
                                              _userAnswers[_currentQuestionIndex] =
                                                  value!;
                                            });
                                          },
                                          title: Text(
                                            option,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color:
                                                  isSelected
                                                      ? AppColors.darkGreen
                                                      : AppColors.gray,
                                              fontFamily: 'Outfit-Medium',
                                              fontWeight:
                                                  isSelected
                                                      ? FontWeight.w600
                                                      : FontWeight.normal,
                                            ),
                                          ),
                                          activeColor: AppColors.lightGreen,
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                          dense: true,
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                // Navigation Buttons Row
                                Row(
                                  children: [
                                    // Previous Button
                                    if (_currentQuestionIndex > 0)
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          height: 44,
                                          margin: EdgeInsets.only(right: 8),
                                          child: ElevatedButton.icon(
                                            onPressed: _previousQuestion,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              side: BorderSide(
                                                color: AppColors.lightGreen,
                                                width: 1,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            icon: Icon(
                                              Icons.arrow_back_ios,
                                              size: 16,
                                              color: AppColors.lightGreen,
                                            ),
                                            label: Text(
                                              'BACK',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: AppColors.lightGreen,
                                                fontFamily: 'Outfit-Bold',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                    // Continue/Finish Button
                                    Expanded(
                                      flex: _currentQuestionIndex > 0 ? 2 : 1,
                                      child: Container(
                                        height: 44,
                                        decoration: BoxDecoration(
                                          gradient:
                                              _userAnswers[_currentQuestionIndex] !=
                                                      null
                                                  ? LinearGradient(
                                                    colors: [
                                                      AppColors.primaryButton,
                                                      AppColors.coral,
                                                    ],
                                                  )
                                                  : null,
                                          color:
                                              _userAnswers[_currentQuestionIndex] ==
                                                      null
                                                  ? Colors.grey[300]
                                                  : null,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow:
                                              _userAnswers[_currentQuestionIndex] !=
                                                      null
                                                  ? [
                                                    BoxShadow(
                                                      color: AppColors
                                                          .primaryButton
                                                          .withOpacity(0.2),
                                                      blurRadius: 5,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ]
                                                  : null,
                                        ),
                                        child: ElevatedButton(
                                          onPressed:
                                              _userAnswers[_currentQuestionIndex] !=
                                                      null
                                                  ? _nextQuestion
                                                  : null,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: Text(
                                            _currentQuestionIndex ==
                                                    _questions.length - 1
                                                ? 'FINISH'
                                                : 'CONTINUE',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color:
                                                  _userAnswers[_currentQuestionIndex] !=
                                                          null
                                                      ? Colors.white
                                                      : Colors.grey[600],
                                              fontFamily: 'Outfit-Bold',
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
