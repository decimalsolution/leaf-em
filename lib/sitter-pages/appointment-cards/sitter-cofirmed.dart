import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/widgets/reschedule_appointment_modal.dart';

class SitterConfirmedAppointment extends StatefulWidget {
  const SitterConfirmedAppointment({super.key});

  @override
  State<SitterConfirmedAppointment> createState() =>
      _SitterConfirmedAppointmentState();
}

class _SitterConfirmedAppointmentState
    extends State<SitterConfirmedAppointment> {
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
        title: 'Confirmed Appointment',
        userType: 'plant_sitter',
        appointmentSlotStatus: 'confirmed',
        primaryButtonText: 'RESCHEDULE',
        secondaryButtonText: 'VIEW DETAILS',
        showChatButton: true,
        showMoreMenu: true,
        onPrimaryButtonPressed: (appointment) {
          RescheduleAppointmentModal.show(
            context: context,
            appointmentId: appointment['_id'] ?? '',
            appointmentStartDateTime: DateTime.parse(
              appointment['appointment_start_date'],
            ),
            appointmentEndDateTime: DateTime.parse(
              appointment['appointment_end_date'],
            ),
            userType: 'sitter',
          );
        },
        onSecondaryButtonPressed: (appointment) {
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
        // Custom popup menu builder for cancel functionality
        moreMenuBuilder: (appointmentId, index) {
          // Ensure we have enough controllers for this index
          while (_controllers.length <= index) {
            _controllers.add(CustomPopupMenuController());
          }

          return AppointmentPopupMenus.buildCancelAppointmentMenu(
            context: context,
            appointmentId: appointmentId,
            index: index,
            controllers: _controllers,
            onAppointmentCancelled: _refreshAppointmentList,
          );
        },
        emptyStateConfig: EmptyStateConfig(
          title: "No Confirmed Appointments",
          subtitle:
              "Your confirmed appointments will appear here. Start by finding the perfect plant parent to help!",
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

  @override
  void dispose() {
    // Clean up popup menu controllers
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
