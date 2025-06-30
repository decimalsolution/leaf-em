import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

class RequestedAppointment extends StatefulWidget {
  const RequestedAppointment({super.key});

  @override
  State<RequestedAppointment> createState() => _RequestedAppointmentState();
}

class _RequestedAppointmentState extends State<RequestedAppointment> {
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
        title: 'Requested Appointment',
        userType: 'plant_parent',
        appointmentSlotStatus: 'requested',
        appointmentApprovalStatus: 'pending',
        primaryButtonText: 'Make Payment',
        secondaryButtonText: 'View Details',
        showChatButton: true,
        showMoreMenu: true,
        // Handle button press based on approval status
        onPrimaryButtonPressed: (appointment) {
          final approvalStatus =
              appointment['appointment_slots']['approval_status'] ?? 'pending';

          if (approvalStatus == 'pending') {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'This appointment is pending sitter confirmation.',
                ),
                backgroundColor: Colors.orange,
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => PaymentOverviewScreen(
                      appointmentId: appointment['_id'],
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
                  (context) =>
                      AppointmentOverview(appointmentId: appointment['_id']),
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
          title: "No Appointments Yet",
          subtitle:
              "Your requested appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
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
