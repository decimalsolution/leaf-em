import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';

class MissedAppointment extends StatefulWidget {
  const MissedAppointment({super.key});

  @override
  State<MissedAppointment> createState() => _MissedAppointmentState();
}

class _MissedAppointmentState extends State<MissedAppointment> {
  Key _appointmentListKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Missed Appointment',
        userType: 'plant_parent',
        appointmentSlotStatus: 'missed',
        primaryButtonText: 'Book Again',
        showChatButton: false,
        showMoreMenu: false,
        onPrimaryButtonPressed: (appointment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) =>
                      Bookappointment(sitterId: appointment['plant_sitter_id']),
            ),
          );
        },

        emptyStateConfig: EmptyStateConfig(
          title: "No Appointments Yet",
          subtitle:
              "Your missed appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
          imageAsset: 'assets/images/plant.png',
          buttonText: 'FIND A SITTER',
          buttonIconAsset: 'assets/icons/plant.svg',
          onButtonPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Bookappointment()),
            );
          },
          infoText: "Need help? Contact our support team",
          infoIcon: Icons.info_outline,
        ),
      ),
    );
  }
}
