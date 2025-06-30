import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class SitterRequestedAppointment extends StatelessWidget {
  const SitterRequestedAppointment({super.key});

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      config: AppointmentListConfig(
        title: 'Requested Appointment',
        userType: 'plant_sitter',
        appointmentSlotStatus: 'requested',
        appointmentApprovalStatus: 'pending',
        primaryButtonText: 'VIEW DETAILS',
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
        emptyStateConfig: EmptyStateConfig(
          title: "No Appointments Yet",
          subtitle:
              "Your upcoming appointments will appear here. Start by finding the perfect plant parent to help!",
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
