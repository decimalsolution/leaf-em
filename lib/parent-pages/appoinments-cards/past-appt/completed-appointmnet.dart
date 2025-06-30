import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/screens/write-review.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

class CompletedAppointmnet extends StatefulWidget {
  const CompletedAppointmnet({super.key});

  @override
  State<CompletedAppointmnet> createState() => _CompletedAppointmnetState();
}

class _CompletedAppointmnetState extends State<CompletedAppointmnet> {
  List<CustomPopupMenuController> _controllers = [];
  Key _appointmentListKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Completed Appointment',
        userType: 'plant_parent',
        appointmentSlotStatus: 'completed',
        primaryButtonText: 'Review & Tip',
        secondaryButtonText: 'Book Again',
        showChatButton: false,
        showMoreMenu: true,
        onPrimaryButtonPressed: (appointment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => WriteReviewScreen(
                    appointmentId: appointment['_id'].toString(),
                    revieweeId: appointment['plant_sitter']['_id'].toString(),
                    revieweeName:
                        '${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}',
                  ),
            ),
          );
        },

        onSecondaryButtonPressed: (appointment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) =>
                      Bookappointment(sitterId: appointment['plant_sitter_id']),
            ),
          );
        },

        // Custom popup menu builder for completed appointments
        moreMenuBuilder: (appointmentId, index) {
          // Ensure we have enough controllers for this index
          while (_controllers.length <= index) {
            _controllers.add(CustomPopupMenuController());
          }

          return AppointmentPopupMenus.buildCompletedAppointmentMenu(
            context: context,
            appointmentId: appointmentId,
            controller: _controllers[index],
          );
        },

        emptyStateConfig: EmptyStateConfig(
          title: "No Appointments Yet",
          subtitle:
              "Your completed appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
          imageAsset: 'assets/images/plant.png',
          buttonText: 'FIND A SITTER',
          buttonIconAsset: 'assets/icons/plant.svg',
          onButtonPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => Bookappointment()),
            );
          },
          infoText: "Need help? Contact our support team",
          infoIcon: Icons.info_outline,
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
