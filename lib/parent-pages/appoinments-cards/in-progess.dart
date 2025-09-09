import 'package:flutter/material.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/utils/map_navigation_utils.dart';

class InProgress extends StatefulWidget {
  const InProgress({super.key});

  @override
  State<InProgress> createState() => _InProgressState();
}

class _InProgressState extends State<InProgress> {
  Key _appointmentListKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'In Progress Appointment',
        userType: 'plant_parent',
        appointmentSlotStatus: 'current',
        primaryButtonText: 'View Location',
        secondaryButtonText: 'View Details',
        showChatButton: true,
        showMoreMenu: false,
        onPrimaryButtonPressed: (appointment) async {
          // Use the utility function to extract coordinates
          final coordinates =
              MapNavigationUtils.extractCoordinatesFromAppointment(appointment);

          if (coordinates != null) {
            await MapNavigationUtils.openGoogleMaps(
              coordinates['lat'],
              coordinates['lng'],
              label: coordinates['address'],
            );
          } else {
            // Fallback to default coordinates if none found
            await MapNavigationUtils.openGoogleMaps(
              40.7128,
              -74.0060,
              label: 'Default Location',
            );
          }
        },

        onSecondaryButtonPressed: (appointment) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => AppointmentOverview(
                    appointmentId: appointment['_id'] ?? '',
                  ),
            ),
          );
        },

        emptyStateConfig: EmptyStateConfig(
          title: "No Appointments Yet",
          subtitle:
              "Your in-progress appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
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
