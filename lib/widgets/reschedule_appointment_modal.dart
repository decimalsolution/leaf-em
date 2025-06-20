import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/sitter-rescheduling.dart';

class RescheduleAppointmentModal {
  static Future<void> show({
    required BuildContext context,
    required String appointmentId,
    required DateTime appointmentStartDateTime,
    required DateTime appointmentEndDateTime,
    required String userType, // 'parent' or 'sitter'
    String? appointmentDateStr,
    String? appointmentStartTimeStr,
    String? appointmentEndTimeStr,
  }) async {
    DateTime now = DateTime.now();
    Duration difference = appointmentStartDateTime.difference(now);

    String message = '';
    String feeInfo = '';
    Color statusColor = AppColors.darkGreen;
    IconData statusIcon = Icons.check_circle_outline;

    if (difference.inHours >= 48) {
      message = 'No additional fees';
      feeInfo =
          'You can reschedule without any platform fee deduction. Are you sure you want to proceed?';
      statusColor = AppColors.darkGreen;
      statusIcon = Icons.check_circle_outline;
    } else {
      message = 'Platform fee applies';
      feeInfo =
          'Rescheduling within 48 hours will incur a platform fee. The platform fee is 10% of the service charges.';
      statusColor = Colors.orange;
      statusIcon = Icons.warning_amber_outlined;
    }

    final screenWidth = MediaQuery.of(context).size.width;

    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 16,
          child: Container(
            width: screenWidth * 0.9,
            constraints: BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header section with improved design
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(32, 32, 32, 24),
                  decoration: BoxDecoration(
                    color: AppColors.darkGreen.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Enhanced icon with gradient background
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.darkGreen,
                              AppColors.darkGreen.withValues(alpha: 0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGreen.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.schedule_rounded,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Enhanced title
                      Text(
                        'Reschedule Appointment',
                        style: TextStyle(
                          fontFamily: 'Unbounded-Bold',
                          fontSize: 20,
                          color: Colors.black87,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),

                      Text(
                        'Choose a new time that works for you',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Content section
                Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      // Enhanced status container
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.2),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    statusIcon,
                                    color: statusColor,
                                    size: 20,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    message,
                                    style: TextStyle(
                                      fontFamily: 'Outfit-Bold',
                                      fontSize: 16,
                                      color: statusColor,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Text(
                              feeInfo,
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 14,
                                color: Colors.grey[700],
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 32),

                      // Enhanced action buttons
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: Colors.grey[300]!,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  backgroundColor: Colors.grey[50],
                                ),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontFamily: 'Outfit-SemiBold',
                                    fontSize: 15,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryButton,
                                  elevation: 2,
                                  shadowColor: AppColors.primaryButton
                                      .withValues(alpha: 0.3),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => ReschedulingScreen(
                                            appointmentId: appointmentId,
                                            appointmentDate:
                                                userType == 'sitter'
                                                    ? (appointmentDateStr ??
                                                        appointmentStartDateTime
                                                            .toString())
                                                    : appointmentStartDateTime
                                                        .toString(),
                                            appointmentStartTime:
                                                userType == 'sitter'
                                                    ? (appointmentStartTimeStr ??
                                                        appointmentStartDateTime
                                                            .toString())
                                                    : appointmentStartDateTime
                                                        .toString(),
                                            appointmentEndTime:
                                                userType == 'sitter'
                                                    ? (appointmentEndTimeStr ??
                                                        appointmentEndDateTime
                                                            .toString())
                                                    : appointmentEndDateTime
                                                        .toString(),
                                            userType: userType,
                                          ),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Continue',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Bold',
                                    color: Colors.white,
                                    fontSize: 15,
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
              ],
            ),
          ),
        );
      },
    );
  }
}
