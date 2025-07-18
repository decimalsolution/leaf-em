import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

class PendingAppointments extends StatelessWidget {
  final String userType;
  const PendingAppointments({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      config: AppointmentListConfig(
        title: 'Pending Appointments',
        userType: userType,
        appointmentSlotStatus: 'requested', // Default, overridden by tabs
        primaryButtonText: 'View Details', // Default, overridden by tabs
        showTabs: true,
        onPrimaryButtonPressed: (appointment) {
          // Default implementation, overridden by tabs
        },
        emptyStateConfig: EmptyStateConfig(
          title: "No Pending Appointments",
          subtitle: "Your pending appointments will appear here.",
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
        tabs: [
          // Accepted Appointments Tab
          AppointmentTabConfig(
            tabName: 'Accepted',
            userType: userType,
            appointmentSlotStatus: 'requested',
            appointmentApprovalStatus: 'accepted',
            statusText: 'Payment Due',
            statusColor: Color(0xFF27AE60),
            statusBackgroundColor: Color(0xFFE8F5E8),
            statusBorderColor: AppColors.green.withOpacity(0.4),
            primaryButtonText:
                userType == 'plant_sitter' ? 'View Details' : 'Make Payment',
            secondaryButtonText:
                userType == 'plant_sitter' ? null : 'View Details',
            showChatButton: true,
            showMoreMenu: true,
            isPrimaryButtonEnabled: true,
            moreMenuBuilder: (appointmentId, index, controllers, appointment) {
              return AppointmentPopupMenus.buildCancelAppointmentMenu(
                context: context,
                appointmentId: appointmentId,
                index: index,
                controllers: controllers,
                onAppointmentCancelled: () {
                  // Handle refresh - this could be enhanced to trigger a specific tab refresh
                },
              );
            },
            onPrimaryButtonPressed: (appointment) {
              if (userType == 'plant_sitter') {
                // For sitters, primary button is "View Details"
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (context) => AppointmentOverview(
                          appointmentId: appointment['_id'],
                        ),
                  ),
                );
              } else {
                // For parents, primary button is "Make Payment"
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
            onSecondaryButtonPressed:
                userType == 'plant_sitter'
                    ? null
                    : (appointment) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => AppointmentOverview(
                                appointmentId: appointment['_id'],
                              ),
                        ),
                      );
                    },
            emptyStateConfig: EmptyStateConfig(
              title: "No Accepted Appointments",
              subtitle:
                  "Your accepted appointments will appear here. Start by finding the perfect plant parent to help!",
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

          // Negotiated Appointments Tab
          AppointmentTabConfig(
            tabName: 'Negotiated',
            userType: userType,
            appointmentSlotStatus: 'negotiated',
            appointmentApprovalStatus: 'pending',
            statusText: 'NEGOTIATED',
            statusColor: Colors.blue[700],
            statusBackgroundColor: Colors.blue[200],
            statusBorderColor: Colors.blue[300],
            primaryButtonText: 'View Details',
            secondaryButtonText: 'Cancel',
            showChatButton: true,
            showMoreMenu: true,
            moreMenuBuilder: (appointmentId, index, controllers, appointment) {
              return AppointmentPopupMenus.buildCancelAppointmentMenu(
                context: context,
                appointmentId: appointmentId,
                index: index,
                controllers: controllers,
                onAppointmentCancelled: () {
                  // Handle refresh - this could be enhanced to trigger a specific tab refresh
                },
              );
            },
            onPrimaryButtonPressed: (appointment) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => AppointmentOverview(
                        appointmentId: appointment['_id'],
                      ),
                ),
              );
            },
            onSecondaryButtonPressed: (appointment) {
              _showCancelConfirmationDialog(context);
            },
            emptyStateConfig: EmptyStateConfig(
              title: "No Negotiated Appointments",
              subtitle:
                  "Your negotiated appointments will appear here. Start by finding the perfect plant parent to help!",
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
        ],
      ),
    );
  }

  void _showCancelConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Cancel Appointment',
            style: TextStyle(
              fontFamily: 'Unbounded-Medium',
              fontSize: 18,
              color: AppColors.mediumGreen,
            ),
          ),
          content: Text(
            'Are you sure you want to cancel this appointment?',
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'NO',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Handle cancellation - you may want to implement actual cancellation logic here
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Appointment cancelled')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              child: Text(
                'CANCEL',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
