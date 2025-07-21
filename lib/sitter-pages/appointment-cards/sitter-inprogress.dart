import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/flow-screens/check-out.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class SitterInProgress extends StatelessWidget {
  const SitterInProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      config: AppointmentListConfig(
        title: 'In Progress Appointment',
        userType: 'plant_sitter',
        appointmentSlotStatus: 'current',
        primaryButtonText: 'Add Photos & Checkout',
        showChatButton: true,
        showMoreMenu: false,
        onPrimaryButtonPressed: (appointment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => CheckOutScreen(
                    appointmentId: appointment['_id'].toString(),
                  ),
            ),
          );
        },
        emptyStateConfig: EmptyStateConfig(
          title: "No Appointments Yet",
          subtitle:
              "Your in-progress appointments will appear here. You can check out the appointment details and chat with the plant parent to get started!",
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
