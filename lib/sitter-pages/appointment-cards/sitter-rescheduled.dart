import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class SitterRescheduledAppointments extends StatelessWidget {
  const SitterRescheduledAppointments({super.key});

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      config: AppointmentListConfig(
        title: 'Rescheduled Appointments',
        userType: 'plant_sitter',
        appointmentSlotStatus: 'rescheduled',
        primaryButtonText: 'VIEW DETAILS',
        secondaryButtonText: 'RESCHEDULE',
        showChatButton: true,
        showMoreMenu: false,
        onPrimaryButtonPressed: (appointment) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => SitterAppointmentOverview(
                    appointmentId: appointment['_id'],
                    userType: 'plant_sitter',
                  ),
            ),
          );
        },
        onSecondaryButtonPressed: (appointment) {
          // Check who rescheduled the appointment
          bool rescheduledBySitter =
              appointment['appointment_slots']['rescheduled_by'] ==
              'plant_sitter';

          if (rescheduledBySitter) {
            // Show reschedule functionality if rescheduled by sitter
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (context) => SitterAppointmentOverview(
                      appointmentId: appointment['_id'],
                      userType: 'plant_sitter',
                    ),
              ),
            );
          }
        },
        emptyStateConfig: EmptyStateConfig(
          title: "No Rescheduled Appointments",
          subtitle:
              "Your rescheduled appointments will appear here. Start by finding the perfect plant parent to help!",
          imageAsset: 'assets/images/plant.png',
          buttonText: 'FIND A PARENT',
          buttonIconAsset: 'assets/icons/plant.svg',
          onButtonPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => MainScreen(initialIndex: 0),
              ),
            );
          },
          infoText: "Need help? Contact our support team",
          infoIcon: Icons.info_outline,
          isSitterEmptyState: true,
        ),
      ),
    );
  }
}
