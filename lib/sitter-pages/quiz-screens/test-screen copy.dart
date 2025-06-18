import 'package:flutter/material.dart';
import 'dart:async';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quiz-timeout-screen.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quizz-details.dart';
import 'package:leaf_em/widgets/custom-button.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leaf_em/services/quiz_service.dart';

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
  int _attemptsRemaining = 2;
  int _totalAttemptsRemaining = 6;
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
    _initializeQuiz();
  }

  Future<void> _initializeQuiz() async {
    // await _loadAttemptData();
    await _fetchQuestions();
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
      if (_attemptsRemaining > 0 && _totalAttemptsRemaining > 0) {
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

  Future<void> _loadAttemptData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int attempts = prefs.getInt('quiz_attempts_remaining') ?? 2;
      int totalAttempts = prefs.getInt('quiz_total_attempts_remaining') ?? 6;

      // Check if all total attempts are exhausted first
      if (totalAttempts <= 0) {
        setState(() {
          _isLoading = false;
          _attemptsRemaining = 0;
          _totalAttemptsRemaining = 0;
        });
        _navigateToSignInScreen();
        return;
      }

      final lockUntilMillis = prefs.getInt('quiz_lock_until');
      if (lockUntilMillis != null) {
        final lockUntil = DateTime.fromMillisecondsSinceEpoch(lockUntilMillis);
        if (lockUntil.isBefore(DateTime.now())) {
          // Time-based lock expired, reset attempts
          await _resetTimeBasedAttempts();
        } else if (attempts <= 0) {
          // Still in time-lock period
          setState(() {
            _isLoading = false;
            _attemptsRemaining = 0;
            _totalAttemptsRemaining = totalAttempts;
            _lockUntil = lockUntil;
          });
          if (totalAttempts > 0) {
            _navigateToMainScreen();
          } else {
            _navigateToSignInScreen();
          }
          return;
        } else {
          setState(() {
            _attemptsRemaining = attempts;
            _totalAttemptsRemaining = totalAttempts;
            _lockUntil = lockUntil;
          });
        }
      } else {
        setState(() {
          _attemptsRemaining = attempts;
          _totalAttemptsRemaining = totalAttempts;
        });
      }

      setState(() {
        _isLoading = false;
      });

      if (_attemptsRemaining > 0 && _totalAttemptsRemaining > 0) {
        _startTimer();
      } else if (_totalAttemptsRemaining <= 0) {
        _navigateToSignInScreen();
      } else {
        await _lockQuizAndNavigate();
      }
    } catch (e) {
      setState(() {
        _attemptsRemaining = 2;
        _totalAttemptsRemaining = 6;
        _isLoading = false;
      });
      _startTimer();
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
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('quiz_attempts_remaining', _attemptsRemaining);
      await prefs.setInt(
        'quiz_total_attempts_remaining',
        _totalAttemptsRemaining,
      );

      if (_lockUntil != null) {
        await prefs.setInt(
          'quiz_lock_until',
          _lockUntil!.millisecondsSinceEpoch,
        );
      } else if (_attemptsRemaining <= 0) {
        _lockUntil = DateTime.now().add(Duration(hours: 12));
        await prefs.setInt(
          'quiz_lock_until',
          _lockUntil!.millisecondsSinceEpoch,
        );
      }
    } catch (e) {
      print('Error saving attempt data: $e');
    }
  }

  Future<void> _resetTimeBasedAttempts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('quiz_attempts_remaining', 2);
      await prefs.remove('quiz_lock_until');
      setState(() {
        _attemptsRemaining = 2;
        _lockUntil = null;
      });
    } catch (e) {
      print('Error resetting quiz availability: $e');
    }
  }

  Future<bool> _decrementAttempts() async {
    if (_totalAttemptsRemaining <= 0) return true;

    setState(() {
      _attemptsRemaining--;
      _totalAttemptsRemaining--;
    });

    await _saveAttemptData();

    // Check if all total attempts are exhausted
    if (_totalAttemptsRemaining <= 0) {
      _navigateToSignInScreen();
      return true;
    }

    // Check if current time-based attempts are exhausted
    if (_attemptsRemaining <= 0) {
      await _lockQuizAndNavigate();
      return true;
    }

    return false;
  }

  Future<void> _lockQuizAndNavigate() async {
    setState(() {
      _lockUntil = DateTime.now().add(Duration(hours: 12));
      _attemptsRemaining = 0;
    });
    await _saveAttemptData();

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
                  'You have used your 2 attempts. You can try again in 12 hours.\n\nTotal attempts remaining: $_totalAttemptsRemaining',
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
      MaterialPageRoute(
        builder: (context) => MainScreen(userType: 'sitter', initialIndex: 0),
      ),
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
    if (_totalAttemptsRemaining <= 0) {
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
    // Remove this line to prevent double decrement:
    // bool wasHandled = await _decrementAttempts();
    // if (wasHandled) return;
    setState(() {
      _currentQuestionIndex = 0;
      _userAnswers.clear();
      _secondsRemaining = 180; // Reset to initial value
    });

    _timer?.cancel();
    _startTimer();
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('quiz_score', score);
    await prefs.setDouble('quiz_percentage', percentage);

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
    int attemptsBefore = _attemptsRemaining;
    int totalAttemptsBefore = _totalAttemptsRemaining;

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
            : (attemptsBefore > 1
                ? 'RETAKE QUIZ'
                : totalAttemptsBefore <= 1
                ? 'SIGN IN'
                : 'VIEW MAIN SCREEN');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            backgroundColor: Colors.white,
            contentPadding: EdgeInsets.zero,
            content: Container(
              width: screenWidth * 0.9,
              constraints: BoxConstraints(maxHeight: screenHeight * 0.8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.06),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors:
                            isPassing
                                ? [AppColors.lightGreen, AppColors.mediumGreen]
                                : [AppColors.coral, AppColors.primaryButton],
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(screenWidth * 0.05),
                        topRight: Radius.circular(screenWidth * 0.05),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          isPassing
                              ? Icons.celebration_rounded
                              : Icons.try_sms_star_rounded,
                          size: screenWidth * 0.1,
                          color: Colors.white,
                        ),
                        SizedBox(height: 8),
                        Text(
                          isPassing ? 'Congratulations!' : 'Quiz Completed!',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Unbounded-Bold',
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Content Section
                  Padding(
                    padding: EdgeInsets.all(screenWidth * 0.06),
                    child: Column(
                      children: [
                        // Score Circle
                        Container(
                          margin: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.02,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                height: screenHeight * 0.15,
                                width: screenHeight * 0.15,
                                child: CircularProgressIndicator(
                                  value: percentage / 100,
                                  strokeWidth: 8,
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isPassing
                                        ? AppColors.lightGreen
                                        : AppColors.coral,
                                  ),
                                ),
                              ),
                              Column(
                                children: [
                                  Text(
                                    '${percentage.toInt()}%',
                                    style: TextStyle(
                                      fontSize: 28,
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
                                      fontSize: 12,
                                      color: AppColors.gray,
                                      fontFamily: 'Outfit-Bold',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Status Message
                        Container(
                          padding: EdgeInsets.all(16),
                          margin: EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color:
                                isPassing
                                    ? AppColors.lightGreen.withOpacity(0.1)
                                    : AppColors.coral.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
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
                                : _attemptsRemaining > 0
                                ? 'You need to score at least 80% to get appointments.\n$_attemptsRemaining attempts remaining now, $_totalAttemptsRemaining total attempts remaining.'
                                : _totalAttemptsRemaining <= 0
                                ? 'You have used all 6 quiz attempts. Please contact support for assistance.'
                                : 'You need to score at least 80% to get appointments.\nNo attempts remaining for 12 hours. ($_totalAttemptsRemaining total attempts remaining)',
                            style: TextStyle(
                              color:
                                  isPassing
                                      ? AppColors.darkGreen
                                      : AppColors.coral,
                              fontFamily: 'Outfit-Medium',
                              fontSize: 14,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        // Stats Grid
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          childAspectRatio: 1.8,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          children: [
                            _buildStatBox(
                              icon: Icons.quiz_rounded,
                              iconColor: AppColors.turquoise,
                              value: '${_questions.length}',
                              label: 'Questions',
                              height: statBoxHeight * 0.8,
                              width: statBoxWidth,
                            ),
                            _buildStatBox(
                              icon: Icons.check_circle_rounded,
                              iconColor: AppColors.lightGreen,
                              value: '$score',
                              label: 'Correct',
                              height: statBoxHeight * 0.8,
                              width: statBoxWidth,
                            ),
                            _buildStatBox(
                              icon: Icons.cancel_rounded,
                              iconColor: AppColors.coral,
                              value: '$wrongAnswers',
                              label: 'Wrong',
                              height: statBoxHeight * 0.8,
                              width: statBoxWidth,
                            ),
                            _buildStatBox(
                              icon: Icons.schedule_rounded,
                              iconColor: AppColors.yellow,
                              value: '${(180 - _secondsRemaining) ~/ 60}m',
                              label: 'Time Used',
                              height: statBoxHeight * 0.8,
                              width: statBoxWidth,
                            ),
                          ],
                        ),

                        SizedBox(height: screenHeight * 0.02),

                        // Action Buttons
                        CustomButton(
                          text: buttonText,
                          backgroundColor:
                              isPassing
                                  ? AppColors.lightGreen
                                  : AppColors.primaryButton,
                          onPressed: () {
                            if (isPassing) {
                              Navigator.pop(context);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => MainScreen(
                                        userType: 'sitter',
                                        initialIndex: 0,
                                      ),
                                ),
                              );
                            } else if (_attemptsRemaining > 0 &&
                                _totalAttemptsRemaining > 0) {
                              _restartQuiz();
                            } else if (_totalAttemptsRemaining <= 0) {
                              Navigator.pop(context);
                              _navigateToSignInScreen();
                            } else {
                              Navigator.pop(context);
                              _lockQuizAndNavigate();
                            }
                          },
                        ),

                        SizedBox(height: 8),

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
                            'View Detailed Results',
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.darkGreen,
                              fontFamily: 'Outfit-Bold',
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
                  '$_attemptsRemaining/$_totalAttemptsRemaining',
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
      body: Column(
        children: [
          // Header Section with Gradient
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
              padding: EdgeInsets.all(screenWidth * 0.06),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentQuestionIndex == _questions.length - 1
                        ? "Great! You're Almost Done!"
                        : 'Test Your Plant Care Skills',
                    style: TextStyle(
                      fontSize: 24,
                      fontFamily: 'Unbounded-Bold',
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Progress Info
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Progress',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Bold',
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "${_currentQuestionIndex + 1} of ${_questions.length} questions",
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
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
                                horizontal: screenWidth * 0.04,
                                vertical: screenHeight * 0.01,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    _secondsRemaining <= 60
                                        ? AppColors.coral
                                        : Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow:
                                    _secondsRemaining <= 60
                                        ? [
                                          BoxShadow(
                                            color: AppColors.coral.withOpacity(
                                              0.3,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 3),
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
                                    size: 18,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    _formatTime(_secondsRemaining),
                                    style: TextStyle(
                                      fontSize: 14,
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
                  SizedBox(height: screenHeight * 0.02),
                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (_currentQuestionIndex + 1) / _questions.length,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.yellow,
                      ),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Question Section
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.06),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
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
                      // Question Header
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(screenWidth * 0.06),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(screenWidth * 0.05),
                            topRight: Radius.circular(screenWidth * 0.05),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.lightGreen,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Q${_currentQuestionIndex + 1}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _questions[_currentQuestionIndex]['question'],
                                style: TextStyle(
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 18,
                                  color: AppColors.darkGreen,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Options Section
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.06),
                          child: Column(
                            children: [
                              Expanded(
                                child: ListView.builder(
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
                                      margin: EdgeInsets.only(bottom: 12),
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
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow:
                                            isSelected
                                                ? [
                                                  BoxShadow(
                                                    color: AppColors.lightGreen
                                                        .withOpacity(0.2),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 2),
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
                                            fontSize: 16,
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
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              // Continue Button
                              Container(
                                width: double.infinity,
                                height: 56,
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
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow:
                                      _userAnswers[_currentQuestionIndex] !=
                                              null
                                          ? [
                                            BoxShadow(
                                              color: AppColors.primaryButton
                                                  .withOpacity(0.3),
                                              blurRadius: 10,
                                              offset: const Offset(0, 5),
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
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: Text(
                                    _currentQuestionIndex ==
                                            _questions.length - 1
                                        ? 'FINISH QUIZ'
                                        : 'CONTINUE',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color:
                                          _userAnswers[_currentQuestionIndex] !=
                                                  null
                                              ? Colors.white
                                              : Colors.grey[600],
                                      fontFamily: 'Outfit-Bold',
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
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
    );
  }
}
