import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:url_launcher/url_launcher.dart';

class QuizTimeoutScreen extends StatelessWidget {
  final DateTime unlockTime;

  const QuizTimeoutScreen({Key? key, required this.unlockTime})
    : super(key: key);

  String _formatUnlockTime(DateTime time) {
    // Format as: Monday, 12 June 2024, 3:45 PM
    return '${_weekday(time.weekday)}, ${time.day} ${_month(time.month)} ${time.year}, ${_formatTime(time)}';
  }

  static String _weekday(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[(weekday - 1) % 7];
  }

  static String _month(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[(month - 1) % 12];
  }

  static String _formatTime(DateTime time) {
    int hour = time.hour;
    String ampm = 'AM';
    if (hour >= 12) {
      ampm = 'PM';
      if (hour > 12) hour -= 12;
    }
    if (hour == 0) hour = 12;
    String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_clock,
                color: AppColors.coral,
                size: screenWidth * 0.25,
              ),
              SizedBox(height: screenHeight * 0.04),
              Text(
                'Quiz Temporarily Locked',
                style: TextStyle(
                  color: AppColors.coral,
                  fontFamily: 'Unbounded-Bold',
                  fontSize: 28,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'You cannot take the quiz right now because you have used all your attempts for this period.',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontFamily: 'Outfit-Medium',
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.03),
              Text(
                'You will be able to take the quiz again after:',
                style: TextStyle(
                  color: AppColors.mediumGreen,
                  fontFamily: 'Outfit-Bold',
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                _formatUnlockTime(unlockTime),
                style: TextStyle(
                  color: AppColors.primaryButton,
                  fontFamily: 'Outfit-Bold',
                  fontSize: 20,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.04),
              OutlinedButton(
                onPressed: () async {
                  const supportEmail = 'support@leafemapp.com';
                  final mailto =
                      'mailto:$supportEmail?subject=Quiz%20Timeout%20Support';
                  if (await canLaunchUrl(Uri.parse(mailto))) {
                    await launchUrl(Uri.parse(mailto));
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.mediumGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.1,
                    vertical: screenHeight * 0.02,
                  ),
                ),
                child: Text(
                  'Contact Support',
                  style: TextStyle(
                    color: AppColors.mediumGreen,
                    fontFamily: 'Outfit-Bold',
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
