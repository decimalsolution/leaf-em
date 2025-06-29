import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-inprogress.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class UpcomingAppointment extends StatefulWidget {
  const UpcomingAppointment({super.key});

  @override
  State<UpcomingAppointment> createState() => _UpcomingAppointmentState();
}

class _UpcomingAppointmentState extends State<UpcomingAppointment> {
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> upcomingAppointments = [];
  int? checkInLoadingIndex;

  @override
  void initState() {
    super.initState();
    _fetchUpcomingAppointments();
  }

  Future<void> _fetchUpcomingAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_sitter',
      appointmentSlotStatus: 'upcoming',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        upcomingAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
      });
    }
  }

  // Show confirmation dialog before check-in
  Future<bool> _showCheckInConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.all(20),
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
                                    AppColors.primaryButton.withOpacity(0.8),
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
                                        () => Navigator.of(context).pop(false),
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      side: BorderSide(
                                        color: AppColors.gray,
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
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
                                        () => Navigator.of(context).pop(true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryButton,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      elevation: 4,
                                      shadowColor: AppColors.primaryButton
                                          .withOpacity(0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check_circle_outline_rounded,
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'Upcoming Appointment',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontFamily: 'Unbounded-Bold',
          color: AppColors.cream,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : errorMessage != null
              ? Center(
                child: Text(
                  errorMessage!,
                  style: TextStyle(fontFamily: 'Outfit'),
                ),
              )
              : upcomingAppointments.isNotEmpty
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: upcomingAppointments.length,
                itemBuilder: (context, index) {
                  var appointment = upcomingAppointments[index];
                  final status = appointment['status'] ?? 'upcoming';

                  return AppointmentCardWidget(
                    appointment: appointment,
                    statusText: status.toUpperCase(),
                    statusColor: AppColors.darkGreen,
                    statusBackgroundColor: Colors.blue[200],
                    statusBorderColor: Colors.blue[300],
                    primaryButtonText:
                        checkInLoadingIndex == index
                            ? 'CHECKING IN...'
                            : 'CHECK IN',
                    secondaryButtonText: 'VIEW DETAILS',
                    showChatButton: true,
                    isPrimaryButtonEnabled: checkInLoadingIndex != index,
                    onPrimaryButtonPressed:
                        checkInLoadingIndex == index
                            ? null
                            : () async {
                              final confirmed =
                                  await _showCheckInConfirmationDialog(context);
                              if (!confirmed) return;

                              setState(() {
                                checkInLoadingIndex = index;
                              });

                              // Get current location before check-in
                              final position = await _getCurrentLocation();
                              if (position == null) {
                                setState(() {
                                  checkInLoadingIndex = null;
                                });
                                return;
                              }

                              final appointmentId = appointment['_id'];
                              final result = await AppointmentService()
                                  .checkInAppointment(
                                    appointmentId,
                                    userType: 'plant_sitter',
                                  );

                              setState(() {
                                checkInLoadingIndex = null;
                              });

                              if (result['success'] == true) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Successfully checked in at location: ${position.latitude}, ${position.longitude}',
                                    ),
                                    backgroundColor: AppColors.primaryButton,
                                  ),
                                );
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => SitterInProgress(),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      result['message'] ?? 'Failed to check in',
                                    ),
                                  ),
                                );
                              }
                            },
                    onSecondaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => SitterAppointmentOverview(
                                appointmentId: appointment['_id'],
                                userType: 'plant_sitter',
                              ),
                        ),
                      );
                    },
                  );
                },
              )
              : EmptyStateSitter(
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
              ),
    );
  }
}
