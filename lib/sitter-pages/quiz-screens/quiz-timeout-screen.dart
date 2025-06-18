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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.cream, AppColors.neutralBeige],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
            child: Column(
              children: [
                // App Bar with Back Button
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.darkGreen,
                        size: 24,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Quiz Status',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontFamily: 'Unbounded-Bold',
                          fontSize: 20,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(width: 48), // Balance the back button
                  ],
                ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Main Content Card
                          Container(
                            padding: EdgeInsets.all(screenWidth * 0.08),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.darkGray.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Lock Icon with Background
                                Container(
                                  padding: EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: AppColors.coral.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.schedule,
                                    color: AppColors.coral,
                                    size: screenWidth * 0.2,
                                  ),
                                ),

                                SizedBox(height: screenHeight * 0.03),

                                // Title
                                Text(
                                  'Quiz Temporarily\nLocked',
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontFamily: 'Unbounded-Bold',
                                    fontSize: 26,
                                    height: 1.2,
                                  ),
                                  textAlign: TextAlign.center,
                                ),

                                SizedBox(height: screenHeight * 0.02),

                                // Description
                                Text(
                                  'You have used all your quiz attempts for this period. Don\'t worry, you can try again soon!',
                                  style: TextStyle(
                                    color: AppColors.gray,
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 16,
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.03),

                          // Unlock Time Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(screenWidth * 0.06),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.mediumGreen,
                                  AppColors.lightGreen,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.mediumGreen.withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Available Again',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'Outfit-Bold',
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 8),

                                Text(
                                  _formatUnlockTime(unlockTime),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'Unbounded-Bold',
                                    fontSize: 18,
                                    height: 1.3,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.04),

                          // Contact Support Button
                          Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.mediumGreen,
                                width: 2,
                              ),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () async {
                                  const supportEmail = 'support@leafemapp.com';
                                  final mailto =
                                      'mailto:$supportEmail?subject=Quiz%20Timeout%20Support';
                                  if (await canLaunchUrl(Uri.parse(mailto))) {
                                    await launchUrl(Uri.parse(mailto));
                                  }
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.support_agent,
                                        color: AppColors.mediumGreen,
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Contact Support',
                                        style: TextStyle(
                                          color: AppColors.mediumGreen,
                                          fontFamily: 'Outfit-Bold',
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.02),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
