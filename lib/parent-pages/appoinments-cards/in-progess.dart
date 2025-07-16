import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:url_launcher/url_launcher.dart';

class InProgress extends StatefulWidget {
  const InProgress({super.key});

  @override
  State<InProgress> createState() => _InProgressState();
}

class _InProgressState extends State<InProgress> {
  Key _appointmentListKey = UniqueKey();

  Future<void> _openGoogleMaps(String latitude, String longitude) async {
    final url = 'https://www.google.com/maps?q=$latitude,$longitude';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not open Google Maps';
    }
  }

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
        onPrimaryButtonPressed: (appointment) {
          final lat =
              appointment['latitude'] ??
              (appointment['location_latitude']?.toString() ?? '');
          final lng =
              appointment['longitude'] ??
              (appointment['location_longitude']?.toString() ?? '');
          if (lat.isNotEmpty && lng.isNotEmpty) {
            _openGoogleMaps(lat, lng);
          } else {
            _openGoogleMaps('73.9662', '-40.5997');
          }
        },

        onSecondaryButtonPressed: (appointment) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => SitterAppointmentOverview(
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
