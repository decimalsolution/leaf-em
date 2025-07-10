import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/screens/dispute.dart';
import 'package:leaf_em/screens/completed-appointment%20overview.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/dialogue-boxes/cancel_appointment_dialog.dart';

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
                    CancelAppointmentDialog.show(
                      context: context,
                      appointmentId: appointmentId,
                      onAppointmentCancelled: onAppointmentCancelled,
                      userType: userType,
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
                        CancelAppointmentDialog.show(
                          context: context,
                          appointmentId: appointmentId,
                          onAppointmentCancelled: onAppointmentCancelled,
                          userType: userType,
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
}
