import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-cancelled.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-completed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-refunded.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/upcoming-appointment.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-screen.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/button-cards.dart';
import 'package:leaf_em/widgets/appointment_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ignore: must_be_immutable
class PlantSitterSection extends StatefulWidget {
  final double score;
  final bool isParentViewingSitterSide;

  const PlantSitterSection({
    super.key,
    required this.score,
    this.isParentViewingSitterSide = false,
  });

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
                      builder:
                          (context) => AddresstoCompleteProfile(userType: ''),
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
        _buildAppointmentCardsGrid(context),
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
                              : '$_feedbackMessage${attemptsRemaining > 0 ? '\nAttempts remaining: $attemptsRemaining' : ''}',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                            color:
                                isLocked ? AppColors.coral : AppColors.darkGray,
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

  Widget _buildAppointmentCardsGrid(BuildContext context) {
    final List<AppointmentCardData> appointments = [
      AppointmentCardData(
        title: 'Pending',
        subtitle: 'Pending appointments',
        icon: Icons.pending_actions,
        color: const Color(0xFF4A6A7C),
        count: '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PendingAppointments()),
            ),
      ),
      AppointmentCardData(
        title: 'Completed',
        subtitle: 'Completed appointments',
        icon: Icons.check_circle_outline,
        color: AppColors.teal,
        count: '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterCompletedAppointment(),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Upcoming',
        subtitle: 'Upcoming appointments',
        icon: Icons.schedule,
        color: AppColors.lightGreen,
        count: '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => UpcomingAppointment()),
            ),
      ),
      AppointmentCardData(
        title: 'Cancelled',
        subtitle: 'Cancelled appointments',
        icon: Icons.cancel_outlined,
        color: AppColors.coral,
        count: '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SitterCancelled()),
            ),
      ),
      AppointmentCardData(
        title: 'Refunded',
        subtitle: 'Refunded appointments',
        icon: Icons.money_off,
        color: AppColors.yellow,
        count: '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterRefundedAppointment(),
              ),
            ),
      ),
    ];

    return Column(
      children: [
        for (int i = 0; i < appointments.length; i += 2)
          Padding(
            padding: EdgeInsets.only(
              bottom: i + 2 < appointments.length ? 16 : 0,
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: AppointmentCard(data: appointments[i])),
                  if (i + 1 < appointments.length) ...[
                    const SizedBox(width: 16),
                    Expanded(child: AppointmentCard(data: appointments[i + 1])),
                  ] else
                    Expanded(
                      child: Container(),
                    ), // Empty space if odd number of cards
                ],
              ),
            ),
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
