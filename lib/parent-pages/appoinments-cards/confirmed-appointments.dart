import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:leaf_em/widgets/reschedule_appointment_modal.dart';

class ConfirmedAppointments extends StatefulWidget {
  const ConfirmedAppointments({super.key});

  @override
  State<ConfirmedAppointments> createState() => _ConfirmedAppointmentsState();
}

class _ConfirmedAppointmentsState extends State<ConfirmedAppointments> {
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
        userType: 'plant_parent',
        appointmentSlotStatus: 'confirmed',
        primaryButtonText: 'Reschedule',
        secondaryButtonText: 'View Details',
        showChatButton: true,
        showMoreMenu: true,
        onPrimaryButtonPressed: (appointment) {
          print(appointment);

          // Extract sub_total and calculate 10% deduction amount
          double deductionAmount = 0.0;
          if (appointment['appointment_slot_service_summaries'] != null) {
            List summaries = appointment['appointment_slot_service_summaries'];
            var subTotalSummary = summaries.firstWhere(
              (summary) => summary['type'] == 'sub_total',
              orElse: () => null,
            );
            if (subTotalSummary != null) {
              double subTotal = (subTotalSummary['value'] ?? 0).toDouble();
              deductionAmount = subTotal * 0.10; // 10% of sub_total
            }
          }

          RescheduleAppointmentModal.show(
            context: context,
            appointmentId: appointment['_id'] ?? '',
            appointmentStartDateTime: DateTime.parse(
              appointment['appointment_start_date'],
            ),
            appointmentEndDateTime: DateTime.parse(
              appointment['appointment_end_date'],
            ),
            userType: 'parent',
            deductionAmount: deductionAmount,
            sitterId:
                appointment['plant_sitter'] != null
                    ? appointment['plant_sitter']['_id'] ?? ''
                    : '',
          );
        },

        onSecondaryButtonPressed: (appointment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => AppointmentOverview(
                    appointmentId: appointment['_id'] ?? '',
                  ),
            ),
          );
        },

        // Custom popup menu builder for cancel functionality
        moreMenuBuilder: (appointmentId, index, controllers, appointment) {
          return AppointmentPopupMenus.buildCancelAppointmentMenu(
            context: context,
            appointmentId: appointmentId,
            index: index,
            controllers: controllers,
            onAppointmentCancelled: _refreshAppointmentList,
          );
        },

        emptyStateConfig: EmptyStateConfig(
          title: "No Appointments Yet",
          subtitle:
              "Your confirmed appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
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

      onBackPressed: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => MainScreen()),
          (route) => false,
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
