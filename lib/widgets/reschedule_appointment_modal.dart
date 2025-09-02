import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/rescheduling-screen.dart';
import 'package:leaf_em/utils/app_config.dart';

class RescheduleAppointmentModal {
  static Future<void> show({
    required BuildContext context,
    required String appointmentId,
    required DateTime appointmentStartDateTime,
    required DateTime appointmentEndDateTime,
    required String userType, // 'parent' or 'sitter'
    required String sitterId,
    String? appointmentDateStr,
    String? appointmentStartTimeStr,
    String? appointmentEndTimeStr,
    double? deductionAmount,
  }) async {
    // Refresh AppConfig before using it
    try {
      await AppConfig().refresh();
    } catch (e) {
      print('Error refreshing app config: $e');
    }

    DateTime now = DateTime.now();
    Duration difference = appointmentStartDateTime.difference(now);

    final size = MediaQuery.of(context).size;
    bool isWithin48Hours =
        difference.inHours < (AppConfig().appointmentReschedulePeriod);

    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with gradient background
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(24, 32, 24, 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.darkGreen.withOpacity(0.05),
                          AppColors.darkGreen.withOpacity(0.025),
                        ],
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Animated reschedule icon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.darkGreen.withOpacity(0.2),
                                AppColors.darkGreen.withOpacity(0.1),
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.darkGreen.withOpacity(0.2),
                                blurRadius: 15,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.schedule_rounded,
                            size: 40,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          "Reschedule Appointment",
                          style: TextStyle(
                            fontFamily: 'Unbounded-Bold',
                            fontSize: 20,
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Choose a new time that works for you',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 14,
                            color: AppColors.mediumGreen,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Content section
                  Padding(
                    padding: EdgeInsets.fromLTRB(24, 12, 24, 32),
                    child: Column(
                      children: [
                        // Fee policy information
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color:
                                isWithin48Hours
                                    ? Colors.orange.withOpacity(0.05)
                                    : Colors.green.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  isWithin48Hours
                                      ? Colors.orange.withOpacity(0.2)
                                      : Colors.green.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                isWithin48Hours
                                    ? Icons.warning_amber_outlined
                                    : Icons.check_circle_outline,
                                color:
                                    isWithin48Hours
                                        ? Colors.orange[700]
                                        : Colors.green[700],
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isWithin48Hours
                                          ? "Platform fee applies"
                                          : "No additional fees",
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Bold',
                                        fontSize: 14,
                                        color:
                                            isWithin48Hours
                                                ? Colors.orange[700]
                                                : Colors.green[700],
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    isWithin48Hours &&
                                            deductionAmount != null &&
                                            deductionAmount > 0
                                        ? RichText(
                                          text: TextSpan(
                                            style: TextStyle(
                                              fontFamily: 'Outfit-Regular',
                                              fontSize: 12,
                                              color: Colors.orange[600],
                                              height: 1.4,
                                            ),
                                            children: [
                                              TextSpan(
                                                text:
                                                    "Rescheduling within ${AppConfig().appointmentReschedulePeriod} hours will incur a platform fee of ",
                                              ),
                                              TextSpan(
                                                text:
                                                    "\$${deductionAmount.toStringAsFixed(2)}",
                                                style: TextStyle(
                                                  fontFamily: 'Outfit-Bold',
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.orange[700],
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    " (${AppConfig().appointmentRescheduleCharges}% of the service charges).",
                                              ),
                                            ],
                                          ),
                                        )
                                        : Text(
                                          isWithin48Hours
                                              ? "Rescheduling within ${AppConfig().appointmentReschedulePeriod} hours will incur a platform fee of ${AppConfig().appointmentRescheduleCharges}% of the service charges."
                                              : "You can reschedule without any platform fee deduction since your appointment is more than 48 hours away.",
                                          style: TextStyle(
                                            fontFamily: 'Outfit-Regular',
                                            fontSize: 12,
                                            color:
                                                isWithin48Hours
                                                    ? Colors.orange[600]
                                                    : Colors.green[600],
                                            height: 1.4,
                                          ),
                                        ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),

                        // Main message
                        Text(
                          "Are you sure you want to proceed with rescheduling? You'll be able to select a new date and time.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Outfit-Regular',
                            fontSize: 14,
                            color: AppColors.darkGray,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 32),

                        // Action buttons
                        Column(
                          children: [
                            // Continue button (primary action)
                            SizedBox(
                              width: double.infinity,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.darkGreen,
                                      AppColors.darkGreen.withOpacity(0.9),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.darkGreen.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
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
                                              sitterId: sitterId,
                                            ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(
                                    "Continue to Reschedule",
                                    style: TextStyle(
                                      fontFamily: 'Outfit-Bold',
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 12),

                            // Cancel button (secondary action)
                            SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: AppColors.gray.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  "Cancel",
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 16,
                                    color: AppColors.darkGray,
                                    fontWeight: FontWeight.w500,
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
        );
      },
    );
  }
}
