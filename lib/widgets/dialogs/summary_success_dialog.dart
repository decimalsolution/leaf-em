import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';

class SummarySuccessDialog {
  static void show(BuildContext context) {
    final size = MediaQuery.of(context).size;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return AnimatedScale(
          scale: 1.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: size.width * 0.05),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: AppColors.mediumGreen.withOpacity(0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header section with gradient background
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(size.width * 0.06),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.mediumGreen.withOpacity(0.05),
                            AppColors.lightGreen.withOpacity(0.1),
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          // Success icon with animated rings
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              // Outer ring
                              Container(
                                width: size.width * 0.24,
                                height: size.width * 0.24,
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(
                                    0.08,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // Middle ring
                              Container(
                                width: size.width * 0.19,
                                height: size.width * 0.19,
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(
                                    0.15,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // Inner ring with icon
                              Container(
                                width: size.width * 0.14,
                                height: size.width * 0.14,
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.mediumGreen.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: size.width * 0.08,
                                  weight: 2.0,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: size.height * 0.025),
                          Text(
                            'Request Sent Successfully!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontFamily: 'Outfit-Bold',
                              color: AppColors.darkGreen,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Content section
                    Padding(
                      padding: EdgeInsets.all(size.width * 0.06),
                      child: Column(
                        children: [
                          // Description
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.03,
                              vertical: size.height * 0.01,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cream.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Your plant sitting request has been sent to the sitter. They will review and respond to your request soon.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit',
                                color: AppColors.gray,
                                height: 1.5,
                              ),
                            ),
                          ),

                          SizedBox(height: size.height * 0.025),

                          // Info badge
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.04,
                              vertical: size.height * 0.01,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mediumGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: AppColors.mediumGreen,
                                ),
                                SizedBox(width: size.width * 0.025),
                                Expanded(
                                  child: Text(
                                    'You\'ll receive notifications about updates',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                      color: AppColors.mediumGreen,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: size.height * 0.03),

                          // Action button
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Container(
                                  height: size.height * 0.055,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(context).pushAndRemoveUntil(
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  const RequestedAppointment(),
                                        ),
                                        (route) => false,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.mediumGreen,
                                      foregroundColor: Colors.white,
                                      elevation: 4,
                                      shadowColor: AppColors.mediumGreen
                                          .withOpacity(0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.assignment_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: size.width * 0.02),
                                        Text(
                                          'VIEW REQUESTS',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontFamily: 'Outfit-SemiBold',
                                            color: Colors.white,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
