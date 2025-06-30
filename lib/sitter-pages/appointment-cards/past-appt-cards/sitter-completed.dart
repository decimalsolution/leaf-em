import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/screens/dispute.dart';
import 'package:leaf_em/screens/write-parent-review.dart';
import 'package:leaf_em/screens/completed-appointment%20overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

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

  Widget _buildPopupMenu(String appointmentId, int index) {
    // Ensure we have enough controllers for this index
    while (_controllers.length <= index) {
      _controllers.add(CustomPopupMenuController());
    }

    final popupController = _controllers[index];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      width: 230,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () {
              popupController.hideMenu();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => DisputeScreen(appointmentId: appointmentId),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.report_problem_outlined, size: 18),
                  SizedBox(width: 12),
                  Text(
                    'Dispute',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1),
          InkWell(
            onTap: () {
              popupController.hideMenu();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => CompletedAppointmentOverview(
                        appointmentId: appointmentId,
                        userType: 'plant_sitter',
                      ),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.visibility_outlined, size: 18),
                  SizedBox(width: 12),
                  Text(
                    'View Details',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Completed Appointment',
        userType: 'plant_sitter',
        appointmentSlotStatus: 'completed',
        primaryButtonText: 'WRITE REVIEW',
        secondaryButtonText: 'VIEW DETAILS',
        showChatButton: false,
        showMoreMenu: true,
        onPrimaryButtonPressed: (appointment) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => WriteParentReviewScreen(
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
                  (context) => CompletedAppointmentOverview(
                    appointmentId: appointment['_id'],
                    userType: 'plant_sitter',
                  ),
            ),
          );
        },
        moreMenuBuilder: (appointmentId, index) {
          return _buildPopupMenu(appointmentId, index);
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
