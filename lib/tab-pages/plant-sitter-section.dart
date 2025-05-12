import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-cancelled.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-completed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-refunded.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/upcoming-appointment.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-screen.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/button-cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ignore: must_be_immutable
class PlantSitterSection extends StatefulWidget {
  final double score;
  final bool isParentViewingSitterSide = false;

  const PlantSitterSection({super.key, required this.score});

  @override
  State<PlantSitterSection> createState() => _PlantSitterSectionState();
}

class _PlantSitterSectionState extends State<PlantSitterSection> {
  double? _quizPercentage;
  // ignore: unused_field
  int? _quizScore;
  String _feedbackMessage = 'No quiz taken yet';

  @override
  void initState() {
    super.initState();
    _loadQuizData();
  }

  Future<void> _loadQuizData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _quizScore = prefs.getInt('quiz_score') ?? 0;
      _quizPercentage = prefs.getDouble('quiz_percentage') ?? 0.0;
      if (_quizPercentage! < 80) {
        _feedbackMessage = 'You need to retake the quiz.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Column(
      children: [
        SizedBox(height: size.height * 0.01),
        Text(
          "Welcome to Leaf'Em!",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.01),
        if (widget.isParentViewingSitterSide) ...[
          Text(
            "You are now viewing the sitter side of the app.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
          ),
        ],
        SizedBox(height: size.height * 0.01),
        if (widget.isParentViewingSitterSide) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Ready to become a sitter?',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Unbounded',
                  color: Colors.black,
                ),
              ),
              SizedBox(width: size.width * 0.02),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SitterBackground(userType: ''),
                    ),
                  );
                },
                child: Text(
                  'Click Here',
                  style: TextStyle(
                    color: AppColors.primaryButton,
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primaryButton,
                    decorationThickness: 2,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.01),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: Colors.grey[700]!,
                width: size.width * 0.002,
              ),
              borderRadius: BorderRadius.circular(size.width * 0.05),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: size.height * 0.03,
                horizontal: size.width * 0.07,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Average Rating',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Thin',
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: size.height * 0.005),
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: AppColors.yellow,
                            size: size.width * 0.07,
                          ),
                          SizedBox(width: size.width * 0.01),
                          Text(
                            '0/5',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    height: size.height * 0.05,
                    width: size.width * 0.003,
                    color: Colors.black,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Number of Reviews',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Thin',
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: size.height * 0.005),
                      Row(
                        children: [
                          Icon(
                            Icons.message,
                            color: AppColors.yellow,
                            size: size.width * 0.07,
                          ),
                          SizedBox(width: size.width * 0.02),
                          Text(
                            '0',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: size.height * 0.02),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: Colors.grey[700]!,
                width: size.width * 0.002,
              ),
              borderRadius: BorderRadius.circular(size.width * 0.05),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: size.height * 0.03,
                horizontal: size.width * 0.04,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Background Check',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    'Make sure you complete your background check in order to start accepting appointments!',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-Medium',
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  InkWell(
                    onTap: () {},
                    child: Text(
                      'Click here to complete your background check through Checkr',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 14,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.darkGreen,
                        decorationThickness: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: size.height * 0.02),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: Colors.grey[700]!,
                width: size.width * 0.002,
              ),
              borderRadius: BorderRadius.circular(size.width * 0.05),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: size.height * 0.03,
                horizontal: size.width * 0.04,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Onboarding Checklist',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Bold',
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  _buildChecklistItem(context, 'Profile Information'),
                  _buildChecklistItem(context, 'Bank Information'),
                  _buildChecklistItem(context, 'Service Area'),
                  _buildChecklistItem(context, 'Set My Rate'),
                  _buildChecklistItem(context, 'Take a Quiz'),
                ],
              ),
            ),
          ),
        ],
        SizedBox(height: size.height * 0.02),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PendingAppointments()),
            );
          },
          child: ButtonCards(
            title: 'Pending Appointment',
            imagePath: 'assets/icons/calendar-date-schedule.svg',
            backgroundColor: Color(0xFF4A6A7C),
            showNumber: true,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterCompletedAppointment(),
              ),
            );
          },
          child: ButtonCards(
            title: 'Completed Appointment',
            imagePath: 'assets/icons/calendar-date-schedule.svg',
            backgroundColor: AppColors.teal,
            showNumber: true,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => UpcomingAppointment()),
            );
          },
          child: ButtonCards(
            title: 'Upcoming Appointment',
            imagePath: 'assets/icons/calendar-date-schedule.svg',
            backgroundColor: AppColors.lightGreen,
            showNumber: true,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SitterCancelled()),
            );
          },
          child: ButtonCards(
            title: 'Cancelled Appointment',
            imagePath: 'assets/icons/calendar-date-schedule.svg',
            backgroundColor: AppColors.coral,
            showNumber: true,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterRefundedAppointment(),
              ),
            );
          },
          child: ButtonCards(
            title: 'Refunded Appointment',
            imagePath: 'assets/icons/calendar-date-schedule.svg',
            backgroundColor: AppColors.yellow,
            showNumber: true,
          ),
        ),
        SizedBox(height: size.height * 0.02),
        if (_quizPercentage != null && _quizPercentage! < 79)
          FutureBuilder<SharedPreferences>(
            future: SharedPreferences.getInstance(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return CircularProgressIndicator();
              }

              final prefs = snapshot.data!;
              final attemptsRemaining =
                  prefs.getInt('quiz_attempts_remaining') ?? 3;
              final lockUntilMillis = prefs.getInt('quiz_lock_until');

              bool isLocked = false;
              String lockMessage = '';

              if (lockUntilMillis != null) {
                final lockUntil = DateTime.fromMillisecondsSinceEpoch(
                  lockUntilMillis,
                );
                isLocked = lockUntil.isAfter(DateTime.now());

                if (isLocked) {
                  final difference = lockUntil.difference(DateTime.now());
                  final hours = difference.inHours;
                  final minutes = difference.inMinutes % 60;

                  lockMessage = 'Quiz available in ${hours}h ${minutes}m';
                }
              }

              return Container(
                width: size.width * 1,
                height: size.height * 0.2,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(size.width * 0.05),
                ),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: size.width * 0.05,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ButtonAble(
                          text: isLocked ? 'QUIZ LOCKED' : 'RETAKE QUIZ',
                          onPressed:
                              isLocked
                                  ? null
                                  : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => TestScreen(),
                                      ),
                                    ).then((_) {
                                      _loadQuizData();
                                    });
                                  },
                        ),
                        SizedBox(height: size.height * 0.02),
                        Text(
                          'Your Score: ${_quizPercentage!.toInt()}%',
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.coral,
                          ),
                        ),
                        SizedBox(height: size.height * 0.01),
                        Text(
                          isLocked
                              ? lockMessage
                              : attemptsRemaining > 0
                              ? '${_feedbackMessage}\nAttempts remaining: $attemptsRemaining'
                              : _feedbackMessage,
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Light',
                            color: AppColors.darkGray,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildChecklistItem(BuildContext context, String title) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.005),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: size.width * 0.02,
                height: size.width * 0.03,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green,
                ),
              ),
              SizedBox(width: size.width * 0.03),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit',
                  color: Colors.black,
                ),
              ),
            ],
          ),
          Image.asset('assets/icons/infoBadg.png', width: size.width * 0.045),
        ],
      ),
    );
  }
}
