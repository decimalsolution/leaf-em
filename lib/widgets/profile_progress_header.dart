import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';

class ProfileProgressHeader extends StatelessWidget {
  final String userType;
  final int currentStep;
  final int totalSteps;
  final String stepTitle;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSkip;
  final VoidCallback? onBack;

  const ProfileProgressHeader({
    Key? key,
    required this.userType,
    required this.currentStep,
    required this.totalSteps,
    required this.stepTitle,
    this.onProfileTap,
    this.onSkip,
    this.onBack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double percent = (currentStep / totalSteps).clamp(0.0, 1.0);
    int percentInt = (percent * 100).round();
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withAlpha(10),
            blurRadius: 10,
            offset: Offset(0, 10),
          ),
        ],
        color: AppColors.cream,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: size.width * 0.05,
          right: size.width * 0.05,
          top: size.height * 0.02,
        ),
        child: Column(
          children: [
            // Top row with title and profile icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    // if (onBack != null) ...[
                    //   IconButton(
                    //     icon: Icon(
                    //       Icons.chevron_left,
                    //       color: AppColors.mediumGreen,
                    //       size: 28,
                    //     ),
                    //     onPressed: onBack,

                    //     constraints: BoxConstraints(
                    //       minWidth: 40,
                    //       minHeight: 40,
                    //     ),
                    //   ),
                    //   SizedBox(width: 8),
                    // ],
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userType == 'Plant Parent'
                              ? 'Parent Profile'
                              : 'Sitter Profile',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.mediumGreen,
                            fontFamily: 'Unbounded-Bold',
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Complete your setup',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.gray,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: SvgPicture.asset(
                    'assets/icons/user-rounded.svg',
                    color: AppColors.lightGreen,
                    width: size.width * 0.06,
                  ),
                  onPressed: onProfileTap,
                ),
              ],
            ),

            SizedBox(height: size.height * 0.02),

            Row(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$currentStep',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontFamily: 'Outfit-Bold',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      stepTitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.mediumGreen,
                        fontFamily: 'Outfit-SemiBold',
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                Row(
                  children: [
                    Text(
                      'Step $currentStep of $totalSteps',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    if (onSkip != null) ...[
                      SizedBox(width: 12),
                      GestureDetector(
                        onTap: onSkip,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.lightGreen,
                            fontFamily: 'Outfit-Medium',
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.lightGreen,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            SizedBox(height: size.height * 0.02),

            // Enhanced Progress Bar
            Container(
              width: double.infinity,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: percent,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.lightGreen,
                        AppColors.lightGreen.withGreen(220),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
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
