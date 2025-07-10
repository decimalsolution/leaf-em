import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/screens/dispute.dart';
import 'package:leaf_em/screens/completed-appointment%20overview.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

class AppointmentPopupMenus {
  // Cancel appointment popup menu for requested appointments
  static Widget buildCancelAppointmentMenu({
    required BuildContext context,
    required String appointmentId,
    required int index,
    required List<CustomPopupMenuController> controllers,
    required VoidCallback onAppointmentCancelled,
    String userType = 'parent',
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 200),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(
            opacity: value,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15 * value),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    controllers[index].hideMenu();
                    _showCancelDialog(
                      context,
                      appointmentId,
                      onAppointmentCancelled,
                      userType,
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.cancel_outlined,
                            color: Colors.red[600],
                            size: 18,
                          ),
                        ),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Cancel Appointment',
                              style: TextStyle(
                                fontFamily: 'Outfit-SemiBold',
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Cancel this appointment',
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 12,
                                color: Colors.grey[600],
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Combined reschedule and cancel appointment menu
  static Widget buildUpcomingAppointmentMenu({
    required BuildContext context,
    required String appointmentId,
    required int index,
    required List<CustomPopupMenuController> controllers,
    required Function(String, DateTime, DateTime, String) onReschedulePressed,
    required VoidCallback onAppointmentCancelled,
    DateTime? appointmentStartDateTime,
    DateTime? appointmentEndDateTime,
    String userType = 'parent',
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 200),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(
            opacity: value,
            child: Container(
              width: 230,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15 * value),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Reschedule option
                    InkWell(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      onTap: () {
                        controllers[index].hideMenu();
                        onReschedulePressed(
                          appointmentId,
                          appointmentStartDateTime ?? DateTime.now(),
                          appointmentEndDateTime ?? DateTime.now(),
                          userType,
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryButton.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.schedule_rounded,
                                color: AppColors.primaryButton,
                                size: 18,
                              ),
                            ),
                            SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Reschedule',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-SemiBold',
                                    fontSize: 14,
                                    color: Colors.black87,
                                    height: 1.2,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Change appointment time',
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Divider
                    Divider(height: 1, color: Colors.grey[200]),

                    // Cancel option
                    InkWell(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      onTap: () {
                        controllers[index].hideMenu();
                        _showCancelDialog(
                          context,
                          appointmentId,
                          onAppointmentCancelled,
                          userType,
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.cancel_outlined,
                                color: Colors.red[600],
                                size: 18,
                              ),
                            ),
                            SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Cancel Appointment',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-SemiBold',
                                    fontSize: 14,
                                    color: Colors.black87,
                                    height: 1.2,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Cancel this appointment',
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    height: 1.1,
                                  ),
                                ),
                              ],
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
        );
      },
    );
  }

  // More options menu for completed appointments
  static Widget buildCompletedAppointmentMenu({
    required BuildContext context,
    required String appointmentId,
    required CustomPopupMenuController controller,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      width: 230,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () {
              controller.hideMenu();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DisputeScreen(appointmentId: appointmentId),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.report_problem_outlined, size: 18),
                  SizedBox(width: 12),
                  Text(
                    'Dispute',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1),
          InkWell(
            onTap: () {
              controller.hideMenu();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => CompletedAppointmentOverview(
                        appointmentId: appointmentId,
                      ),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.visibility_outlined, size: 18),
                  SizedBox(width: 12),
                  Text(
                    'View Details',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _showCancelDialog(
    BuildContext context,
    String appointmentId,
    VoidCallback onAppointmentCancelled,
    String userType,
  ) {
    final size = MediaQuery.of(context).size;
    bool isLoading = false;
    String? cancellationReason;

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return WillPopScope(
              onWillPop: () async => !isLoading,
              child: Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.08,
                  vertical: 24,
                ),
                child: SingleChildScrollView(
                  child: GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: Container(
                      constraints: BoxConstraints(maxHeight: size.height * 0.8),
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
                                  AppColors.coral.withOpacity(0.05),
                                  AppColors.coral.withOpacity(0.025),
                                ],
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(24),
                                topRight: Radius.circular(24),
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.coral.withOpacity(0.2),
                                        AppColors.coral.withOpacity(0.1),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.coral.withOpacity(0.2),
                                        blurRadius: 15,
                                        offset: Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.cancel_outlined,
                                    size: 40,
                                    color: AppColors.coral,
                                  ),
                                ),
                                SizedBox(height: 20),
                                Text(
                                  "Cancel Appointment",
                                  style: TextStyle(
                                    fontFamily: 'Unbounded-Bold',
                                    fontSize: 20,
                                    color: AppColors.darkGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),

                          // Content
                          Flexible(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(24, 24, 24, 32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Are you sure you want to cancel this appointment request? This action cannot be undone.",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Outfit-Regular',
                                      fontSize: 14,
                                      color: AppColors.darkGray,
                                      height: 1.5,
                                    ),
                                  ),
                                  SizedBox(height: 24),
                                  // Add cancellation reason text field
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey[50],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.gray.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: TextField(
                                      onChanged: (value) {
                                        cancellationReason =
                                            value.trim().isEmpty ? null : value;
                                      },
                                      maxLines: 3,
                                      decoration: InputDecoration(
                                        hintText:
                                            'Reason for cancellation (optional)',
                                        hintStyle: TextStyle(
                                          fontFamily: 'Outfit-Regular',
                                          fontSize: 14,
                                          color: Colors.grey[400],
                                        ),
                                        contentPadding: EdgeInsets.all(16),
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 32),
                                  Column(
                                    children: [
                                      SizedBox(
                                        width: double.infinity,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                AppColors.coral,
                                                AppColors.coral.withOpacity(
                                                  0.8,
                                                ),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.coral
                                                    .withOpacity(0.3),
                                                blurRadius: 8,
                                                offset: Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: ElevatedButton(
                                            onPressed:
                                                isLoading
                                                    ? null
                                                    : () async {
                                                      setState(() {
                                                        isLoading = true;
                                                      });

                                                      try {
                                                        final result = await AppointmentService()
                                                            .cancelAppointment(
                                                              appointmentId,
                                                              userType:
                                                                  userType,
                                                              rejectAll: false,
                                                              cancellationReason:
                                                                  cancellationReason,
                                                            );

                                                        if (!context.mounted)
                                                          return;

                                                        Navigator.of(
                                                          context,
                                                        ).pop();

                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                              result['message'] ??
                                                                  'Cancelled',
                                                            ),
                                                          ),
                                                        );

                                                        if (result['success'] ==
                                                            true) {
                                                          onAppointmentCancelled();
                                                          Navigator.of(
                                                            context,
                                                          ).push(
                                                            MaterialPageRoute(
                                                              builder:
                                                                  (context) =>
                                                                      CancelledAppointment(),
                                                            ),
                                                          );
                                                        }
                                                      } catch (e) {
                                                        if (context.mounted) {
                                                          setState(() {
                                                            isLoading = false;
                                                          });
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'An error occurred: $e',
                                                              ),
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.transparent,
                                              shadowColor: Colors.transparent,
                                              padding: EdgeInsets.symmetric(
                                                vertical: 16,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              elevation: 0,
                                            ),
                                            child: Text(
                                              "Yes, Cancel Appointment",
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
                                      SizedBox(
                                        width: double.infinity,
                                        child: TextButton(
                                          onPressed:
                                              isLoading
                                                  ? null
                                                  : () =>
                                                      Navigator.of(
                                                        context,
                                                      ).pop(),
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              side: BorderSide(
                                                color:
                                                    isLoading
                                                        ? Colors.grey
                                                            .withOpacity(0.3)
                                                        : AppColors.gray
                                                            .withOpacity(0.3),
                                                width: 1,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            "Keep Appointment",
                                            style: TextStyle(
                                              fontFamily: 'Outfit-Medium',
                                              fontSize: 16,
                                              color:
                                                  isLoading
                                                      ? Colors.grey
                                                      : AppColors.darkGray,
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
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
