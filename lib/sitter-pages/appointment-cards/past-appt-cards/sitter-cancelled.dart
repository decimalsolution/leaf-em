// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class SitterCancelled extends StatelessWidget {
  const SitterCancelled({super.key});

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      config: AppointmentListConfig(
        title: 'Cancelled Appointments',
        userType: 'plant_sitter',
        appointmentSlotStatus: 'cancelled',
        primaryButtonText: 'VIEW DETAILS', // Default, overridden by tabs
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
          // Cancelled by Me Tab
          AppointmentTabConfig(
            tabName: 'Cancelled by Me',
            userType: 'plant_sitter',
            appointmentSlotStatus: 'cancelled',
            cancelledBy: 'plant_sitter',
            statusText: 'Cancelled',
            statusColor: AppColors.coral,
            statusBackgroundColor: AppColors.coral.withOpacity(0.1),
            statusBorderColor: AppColors.coral.withOpacity(0.3),
            primaryButtonText: 'View Details',
            showChatButton: false,
            showMoreMenu: false,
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
            emptyStateConfig: EmptyStateConfig(
              title: "No Appointments Cancelled by You",
              subtitle:
                  "Appointments you cancelled will appear here. Start by finding the perfect plant parent to help!",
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

          // Cancelled by Parent Tab
          AppointmentTabConfig(
            tabName: 'Cancelled by Parent',
            userType: 'plant_sitter',
            appointmentSlotStatus: 'cancelled',
            cancelledBy: 'plant_parent',
            statusText: 'Cancelled',
            statusColor: AppColors.coral,
            statusBackgroundColor: AppColors.coral.withOpacity(0.1),
            statusBorderColor: AppColors.coral.withOpacity(0.3),
            primaryButtonText: 'View Details',
            showChatButton: false,
            showMoreMenu: false,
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
            emptyStateConfig: EmptyStateConfig(
              title: "No Appointments Cancelled by Parent",
              subtitle:
                  "Appointments cancelled by the parent will appear here. Start by finding the perfect plant parent to help!",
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
}
