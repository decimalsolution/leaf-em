import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/flow-screens/check-out.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:leaf_em/widgets/reschedule_appointment_modal.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

class UpcomingAppointment extends StatefulWidget {
  const UpcomingAppointment({super.key});

  @override
  State<UpcomingAppointment> createState() => _UpcomingAppointmentState();
}

class _UpcomingAppointmentState extends State<UpcomingAppointment> {
  Key _appointmentListKey = UniqueKey();
  List<CustomPopupMenuController> _controllers = [];

  // Track loading states for each appointment
  Map<String, bool> _checkInLoadingStates = {};
  Map<String, bool> _chatButtonLoadingStates = {};
  Map<String, bool> _secondaryButtonLoadingStates = {};

  bool _isCheckInLoading(String appointmentId) {
    return _checkInLoadingStates[appointmentId] ?? false;
  }

  bool _isChatButtonLoading(String appointmentId) {
    return _chatButtonLoadingStates[appointmentId] ?? false;
  }

  bool _isSecondaryButtonLoading(String appointmentId) {
    return _secondaryButtonLoadingStates[appointmentId] ?? false;
  }

  void _setCheckInLoading(String appointmentId, bool loading) {
    if (mounted) {
      setState(() {
        _checkInLoadingStates[appointmentId] = loading;
      });
    }
  }

  void _setChatButtonLoading(String appointmentId, bool loading) {
    if (mounted) {
      setState(() {
        _chatButtonLoadingStates[appointmentId] = loading;
      });
    }
  }

  void _setSecondaryButtonLoading(String appointmentId, bool loading) {
    if (mounted) {
      setState(() {
        _secondaryButtonLoadingStates[appointmentId] = loading;
      });
    }
  }

  // Method to refresh the appointment list after check-in
  void _refreshAppointmentList() {
    if (mounted) {
      setState(() {
        _appointmentListKey = UniqueKey(); // Force rebuild
      });
    }
  }

  // Show confirmation dialog before check-in
  // Show confirmation dialog before check-in
  Future<bool> _showCheckInConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header with gradient background
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(24),
                                topRight: Radius.circular(24),
                              ),
                            ),
                            padding: EdgeInsets.all(24),
                            child: Column(
                              children: [
                                // Main icon with animated background
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.primaryButton,
                                        AppColors.primaryButton.withOpacity(
                                          0.8,
                                        ),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.location_on_rounded,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                ),
                                SizedBox(height: 16),
                                // Title
                                Text(
                                  'Ready to Check In?',
                                  style: TextStyle(
                                    fontFamily: 'Unbounded-Bold',
                                    fontSize: 24,
                                    color: AppColors.darkGreen,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8),
                                // Subtitle
                                Text(
                                  'Make sure you\'re at the right location',
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 16,
                                    color: AppColors.mediumGreen,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),

                          // Content section
                          Padding(
                            padding: EdgeInsets.only(
                              left: 24,
                              right: 24,
                              top: 0,
                              bottom: 24,
                            ),
                            child: Column(
                              children: [
                                // Important notice
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.coral.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.coral.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline_rounded,
                                        color: AppColors.coral,
                                        size: 24,
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Once you check in, you cannot go back',
                                          style: TextStyle(
                                            fontFamily: 'Outfit-Medium',
                                            fontSize: 14,
                                            color: AppColors.coral,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(height: 20),

                                // Feature list
                                Column(
                                  children: [
                                    _buildFeatureItem(
                                      icon: Icons.my_location_rounded,
                                      title: 'Location Sharing',
                                      description:
                                          'Your real-time location will be shared with the plant parent',
                                      color: AppColors.primaryButton,
                                    ),
                                    SizedBox(height: 16),
                                    _buildFeatureItem(
                                      icon: Icons.verified_user_rounded,
                                      title: 'Location Verification',
                                      description:
                                          'We\'ll verify you\'re at the correct appointment location',
                                      color: AppColors.mediumGreen,
                                    ),
                                    SizedBox(height: 16),
                                    _buildFeatureItem(
                                      icon: Icons.schedule_rounded,
                                      title: 'Timer Starts',
                                      description:
                                          'Your appointment session will begin immediately',
                                      color: AppColors.darkGreen,
                                    ),
                                  ],
                                ),

                                SizedBox(height: 32),

                                // Action buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed:
                                            () => Navigator.of(
                                              context,
                                            ).pop(false),
                                        style: OutlinedButton.styleFrom(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          side: BorderSide(
                                            color: AppColors.gray,
                                            width: 1.5,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Not Yet',
                                          style: TextStyle(
                                            fontFamily: 'Outfit-Medium',
                                            fontSize: 16,
                                            color: AppColors.gray,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Expanded(
                                      flex: 2,
                                      child: ElevatedButton(
                                        onPressed:
                                            () =>
                                                Navigator.of(context).pop(true),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.primaryButton,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          elevation: 4,
                                          shadowColor: AppColors.primaryButton
                                              .withOpacity(0.3),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons
                                                  .check_circle_outline_rounded,
                                              size: 20,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Check In Now',
                                              style: TextStyle(
                                                fontFamily: 'Outfit-Bold',
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        ) ??
        false;
  }

  // Helper widget for feature items
  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Outfit-Medium',
                  fontSize: 16,
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 14,
                  color: AppColors.mediumGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Add this method to handle location permissions and get current location
  Future<Position?> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Location services are disabled. Please enable location services.',
          ),
          backgroundColor: AppColors.coral,
        ),
      );
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Location permissions are denied. Please grant location access.',
            ),
            backgroundColor: AppColors.coral,
          ),
        );
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Location permissions are permanently denied. Please enable them in settings.',
          ),
          backgroundColor: AppColors.coral,
          action: SnackBarAction(
            label: 'Settings',
            onPressed: () {
              openAppSettings();
            },
          ),
        ),
      );
      return null;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );

      print('Current Location:');
      print('Latitude: ${position.latitude}');
      print('Longitude: ${position.longitude}');
      print('Accuracy: ${position.accuracy} meters');
      print('Altitude: ${position.altitude} meters');
      print('Speed: ${position.speed} m/s');
      print('Timestamp: ${position.timestamp}');

      return position;
    } catch (e) {
      print('Error getting location: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to get current location. Please try again.'),
          backgroundColor: AppColors.coral,
        ),
      );
      return null;
    }
  }

  Future<void> _handleCheckIn(Map<String, dynamic> appointment) async {
    final appointmentId = appointment['_id'] ?? appointment['id'];

    // Prevent multiple check-ins for the same appointment
    if (_isCheckInLoading(appointmentId)) return;

    // Show confirmation dialog first
    bool confirmed = await _showCheckInConfirmationDialog(context);

    if (!confirmed) return;

    _setCheckInLoading(appointmentId, true);

    try {
      Position? position = await _getCurrentLocation();
      if (position == null) {
        throw Exception('Location permission is required for check-in');
      }

      // Call check-in API
      final result = await AppointmentService().checkInAppointment(
        appointment['_id'],
        userType: 'plant_sitter',
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully checked in!'),
            backgroundColor: AppColors.darkGreen,
          ),
        );
        _refreshAppointmentList();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (context) => CheckOutScreen(appointmentId: appointment['_id']),
          ),
        );
      } else {
        throw Exception(result['message'] ?? 'Check-in failed');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Check-in failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        _setCheckInLoading(appointmentId, false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Upcoming Appointment',
        userType: 'plant_sitter',
        appointmentSlotStatus: 'upcoming',
        primaryButtonText: 'Check In',
        secondaryButtonText: 'View Details',
        showChatButton: true,
        showMoreMenu: true,
        onPrimaryButtonPressed: (appointment) {
          _handleCheckIn(appointment);
        },
        isPrimaryButtonLoading: (appointment) {
          // Return true if this specific appointment is being checked in
          final appointmentId = appointment['_id'] ?? appointment['id'];
          return _isCheckInLoading(appointmentId);
        },

        isSecondaryButtonLoading: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          return _isSecondaryButtonLoading(appointmentId);
        },

        isChatButtonLoading: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          return _isChatButtonLoading(appointmentId);
        },
        onSecondaryButtonPressed: (appointment) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) =>
                      AppointmentOverview(appointmentId: appointment['_id']),
            ),
          );
        },
        moreMenuBuilder: (appointmentId, index, controllers, appointment) {
          print(appointment);
          return AppointmentPopupMenus.buildUpcomingAppointmentMenu(
            context: context,
            appointmentId: appointmentId,
            index: index,
            controllers: controllers,
            appointmentStartDateTime: DateTime.parse(
              appointment['appointment_start_date'],
            ),
            appointmentEndDateTime: DateTime.parse(
              appointment['appointment_end_date'],
            ),
            onReschedulePressed: (
              appointmentId,
              startDateTime,
              endDateTime,
              userType,
            ) {
              RescheduleAppointmentModal.show(
                context: context,
                appointmentId: appointmentId,
                appointmentStartDateTime: startDateTime,
                appointmentEndDateTime: endDateTime,
                userType: userType,
                sitterId:
                    appointment['plant_sitter'] != null
                        ? appointment['plant_sitter']['_id'] ?? ''
                        : '',
              ).then((_) => _refreshAppointmentList());
            },
            onAppointmentCancelled: _refreshAppointmentList,
            userType: 'plant_sitter',
          );
        },
        emptyStateConfig: EmptyStateConfig(
          title: "No Appointments Yet",
          subtitle:
              "Your upcoming appointments will appear here. Start by finding the perfect plant parent to help!",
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
}
