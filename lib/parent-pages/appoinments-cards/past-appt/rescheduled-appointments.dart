import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/sitter-pages/rescheduling-screen.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';

class RescheduledAppointments extends StatefulWidget {
  const RescheduledAppointments({super.key});

  @override
  State<RescheduledAppointments> createState() =>
      _RescheduledAppointmentsState();
}

class _RescheduledAppointmentsState extends State<RescheduledAppointments> {
  List<CustomPopupMenuController> _controllers = [];
  Key _appointmentListKey = UniqueKey();

  // Method to refresh the appointment list after cancellation
  void _refreshAppointmentList() {
    if (mounted) {
      setState(() {
        _appointmentListKey = UniqueKey(); // Force rebuild
        _controllers.clear(); // Clear old controllers
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Rescheduled Appointments',
        userType: 'plant_parent',
        appointmentSlotStatus: 'rescheduled',
        primaryButtonText: 'View Details', // This will be set dynamically
        showChatButton: true,
        showMoreMenu: false, // This will be set dynamically
        showRescheduledTime: true,
        onPrimaryButtonPressed: (appointment) {
          // Check who rescheduled the appointment
          bool rescheduledByParent =
              appointment['appointment_slots']['rescheduled_by'] ==
              'plant_parent';

          if (rescheduledByParent) {
            // Show reschedule screen if rescheduled by parent
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (context) => ReschedulingScreen(
                      appointmentId: appointment['_id'] ?? '',
                      appointmentDate:
                          appointment['appointment_start_date'] ?? '',
                      appointmentStartTime:
                          appointment['appointment_start_date'] ?? '',
                      appointmentEndTime:
                          appointment['appointment_end_date'] ?? '',
                      sitterId:
                          appointment['plant_sitter'] != null
                              ? appointment['plant_sitter']['_id'] ?? ''
                              : '',
                    ),
              ),
            );
          } else {
            // Show appointment details if rescheduled by sitter
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => AppointmentOverview(
                      appointmentId: appointment['_id'] ?? '',
                    ),
              ),
            );
          }
        },

        onSecondaryButtonPressed: (appointment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => ReschedulingScreen(
                    appointmentId: appointment['_id'] ?? '',
                    appointmentDate:
                        appointment['appointment_start_date'] ?? '',
                    appointmentStartTime:
                        appointment['appointment_start_date'] ?? '',
                    appointmentEndTime:
                        appointment['appointment_end_date'] ?? '',
                    sitterId:
                        appointment['plant_sitter'] != null
                            ? appointment['plant_sitter']['_id'] ?? ''
                            : '',
                  ),
            ),
          );
        },

        // Custom popup menu builder for rescheduled appointments
        moreMenuBuilder: (appointmentId, index, controllers, appointment) {
          return Container(
            width: 140,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  controllers[index].hideMenu();
                  _showCancelDialog(context);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(Icons.cancel_outlined, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          fontSize: 14,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },

        emptyStateConfig: EmptyStateConfig(
          title: "No Rescheduled Appointments",
          subtitle:
              "Your rescheduled appointments will appear here when you reschedule any appointment.",
          imageAsset: 'assets/images/plant.png',
          buttonText: 'VIEW ALL APPOINTMENTS',
          buttonIconAsset: 'assets/icons/calendar-checkmark-icon.svg',
          onButtonPressed: () {
            Navigator.pop(context);
          },
          infoText: "Need help? Contact our support team",
          infoIcon: Icons.info_outline,
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    DateTime appointmentDateTime = DateTime.now().add(Duration(days: 2));
    DateTime now = DateTime.now();
    Duration difference = appointmentDateTime.difference(now);

    String refundPolicy;
    if (difference.inHours >= 48) {
      refundPolicy =
          'Since the appointment is more than 48 hours away, you will receive a 100% refund of service charges (platform fees retained).';
    } else {
      refundPolicy =
          'Since the appointment is less than 48 hours away, you will receive a 50% refund of service charges. Platform fees are retained, and of the retained service charges, 20% will be kept by the platform and 80% will go to the sitter.';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Confirm Cancellation',
            style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
          ),
          content: Text(
            refundPolicy,
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'No, Keep',
                style: TextStyle(
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Appointment cancelled successfully.'),
                  ),
                );
              },
              child: Text(
                'Yes, Cancel',
                style: TextStyle(
                  fontFamily: 'Outfit-Bold',
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    // Clean up popup menu controllers
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
