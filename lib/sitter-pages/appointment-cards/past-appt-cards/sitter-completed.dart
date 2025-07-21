import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/screens/write-parent-review.dart';
import 'package:leaf_em/screens/write-review.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';

class SitterCompletedAppointment extends StatefulWidget {
  const SitterCompletedAppointment({super.key});

  @override
  State<SitterCompletedAppointment> createState() =>
      _SitterCompletedAppointmentState();
}

class _SitterCompletedAppointmentState
    extends State<SitterCompletedAppointment> {
  List<CustomPopupMenuController> _controllers = [];
  Key _appointmentListKey = UniqueKey();

  // Method to refresh the appointment list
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
        title: 'Completed Appointment',
        userType: 'plant_sitter',
        appointmentSlotStatus: 'completed',
        primaryButtonText: 'Write Review',
        secondaryButtonText: 'View Details',
        showChatButton: false,
        showMoreMenu: true,
        onPrimaryButtonPressed: (appointment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => WriteReviewScreen(
                    appointmentId: appointment['_id'],
                    revieweeId: appointment['plant_parent']['_id'],
                    revieweeName:
                        '${appointment['plant_parent']['first_name']} ${appointment['plant_parent']['last_name']}',
                  ),
            ),
          );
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
        moreMenuBuilder: (appointmentId, index, controllers, appointment) {
          return AppointmentPopupMenus.buildCompletedAppointmentMenu(
            context: context,
            appointmentId: appointmentId,
            controller: controllers[index],
          );
        },
        emptyStateConfig: EmptyStateConfig(
          title: "No Completed Appointments",
          subtitle:
              "Your completed appointments will appear here. Start by finding the perfect plant parent to help!",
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
