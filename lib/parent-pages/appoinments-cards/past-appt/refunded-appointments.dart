import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';

class RefundedAppointments extends StatefulWidget {
  const RefundedAppointments({super.key});

  @override
  State<RefundedAppointments> createState() => _RefundedAppointmentsState();
}

class _RefundedAppointmentsState extends State<RefundedAppointments> {
  Key _appointmentListKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Refunded Appointment',
        userType: 'plant_parent',
        appointmentSlotStatus: 'refunded',
        primaryButtonText: 'BOOK AGAIN',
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
              "Your refunded appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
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
