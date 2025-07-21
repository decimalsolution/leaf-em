import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/services/book_again_service.dart';

class CancelledAppointment extends StatefulWidget {
  const CancelledAppointment({super.key});

  @override
  State<CancelledAppointment> createState() => _CancelledAppointmentState();
}

class _CancelledAppointmentState extends State<CancelledAppointment> {
  Key _appointmentListKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Cancelled Appointments',
        userType: 'plant_parent',
        appointmentSlotStatus: 'cancelled',
        primaryButtonText: 'Book Again', // Default, overridden by tabs
        showChatButton: false,
        showMoreMenu: false,
        showTabs: true,
        onPrimaryButtonPressed: (appointment) {
          // Default implementation, overridden by tabs
        },
        emptyStateConfig: EmptyStateConfig(
          title: "No Cancelled Appointments",
          subtitle: "Your cancelled appointments will appear here.",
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
        tabs: [
          // Cancelled by Me Tab
          AppointmentTabConfig(
            tabName: 'Cancelled by Me',
            userType: 'plant_parent',
            appointmentSlotStatus: 'cancelled',
            cancelledBy: 'plant_parent',
            statusText: 'Cancelled',
            statusColor: AppColors.coral,
            statusBackgroundColor: AppColors.coral.withOpacity(0.1),
            statusBorderColor: AppColors.coral.withOpacity(0.3),
            primaryButtonText: 'Book Again',
            showChatButton: false,
            showMoreMenu: false,
            onPrimaryButtonPressed: (appointment) async {
              final appointmentId = appointment['_id'] ?? appointment['id'];
              final bookAgainService = BookAgainService();
              final result = await bookAgainService.bookAgainFromAppointmentId(
                appointmentId,
                userType: 'plant_parent',
              );
              if (result['success'] == true) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => Bookappointment(
                          sitterId: ServiceSelectionState().sitterId,
                        ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      result['message'] ?? 'Failed to fetch appointment data',
                    ),
                  ),
                );
              }
            },
            emptyStateConfig: EmptyStateConfig(
              title: "No Appointments Cancelled by You",
              subtitle:
                  "Appointments you cancelled will appear here. Start by finding the perfect plant sitter for your green friends!",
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

          // Cancelled by Sitter Tab
          AppointmentTabConfig(
            tabName: 'Cancelled by Sitter',
            userType: 'plant_parent',
            appointmentSlotStatus: 'cancelled',
            cancelledBy: 'plant_sitter',
            statusText: 'Cancelled',
            statusColor: AppColors.coral,
            statusBackgroundColor: AppColors.coral.withOpacity(0.1),
            statusBorderColor: AppColors.coral.withOpacity(0.3),
            primaryButtonText: 'View Details',
            secondaryButtonText: 'Book Again',
            showChatButton: false,
            showMoreMenu: false,
            onPrimaryButtonPressed: (appointment) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => AppointmentOverview(
                        appointmentId: appointment['_id'],
                      ),
                ),
              );
            },
            onSecondaryButtonPressed: (appointment) async {},
            emptyStateConfig: EmptyStateConfig(
              title: "No Appointments Cancelled by Sitter",
              subtitle:
                  "Appointments cancelled by your sitter will appear here. Start by finding the perfect plant sitter for your green friends!",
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
        ],
      ),
    );
  }
}
