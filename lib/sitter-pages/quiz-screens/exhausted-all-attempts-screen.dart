import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:url_launcher/url_launcher.dart';

class ExhaustedAllAttemptsScreen extends StatelessWidget {
  const ExhaustedAllAttemptsScreen({Key? key}) : super(key: key);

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
                    SizedBox(width: 48),
                  ],
                ),

                SizedBox(height: screenHeight * 0.02),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Main Content Card
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.06),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGray.withOpacity(0.1),
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Block Icon with Background
                            Container(
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.coral.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.block,
                                color: AppColors.coral,
                                size: screenWidth * 0.15,
                              ),
                            ),

                            SizedBox(height: screenHeight * 0.02),

                            // Title
                            Text(
                              'All Attempts\nExhausted',
                              style: TextStyle(
                                color: AppColors.darkGreen,
                                fontFamily: 'Unbounded-Bold',
                                fontSize: 22,
                                height: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            SizedBox(height: screenHeight * 0.015),

                            // Description
                            Text(
                              'You have used all available quiz attempts and cannot continue as a plant sitter at this time.',
                              style: TextStyle(
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 14,
                                height: 1.3,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.02),

                      // Combined Support & Info Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(screenWidth * 0.05),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.coral.withOpacity(0.8),
                              AppColors.coral.withOpacity(0.6),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.coral.withOpacity(0.2),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Need Help?',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Contact support if you believe this is a mistake',
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 12,
                                height: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.025),

                      // Contact Support Button
                      Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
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
                                  'mailto:$supportEmail?subject=Quiz%20Attempts%20Exhausted%20-%20Support%20Request';
                              if (await canLaunchUrl(Uri.parse(mailto))) {
                                await launchUrl(Uri.parse(mailto));
                              }
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.support_agent,
                                  color: AppColors.mediumGreen,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Contact Support',
                                  style: TextStyle(
                                    color: AppColors.mediumGreen,
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.02),

                      // Alternative Options Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.02,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.gray.withOpacity(0.2),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGray.withOpacity(0.03),
                              blurRadius: 5,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: AppColors.mediumGreen,
                              size: 20,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Alternative Options',
                                    style: TextStyle(
                                      color: AppColors.darkGreen,
                                      fontFamily: 'Outfit-Bold',
                                      fontSize: 13,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'You can still use the app as a plant parent',
                                    style: TextStyle(
                                      color: AppColors.gray,
                                      fontFamily: 'Outfit-Medium',
                                      fontSize: 12,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
