import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-inprogress.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:intl/intl.dart';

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
                        padding: EdgeInsets.all(24),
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

  Widget _buildAppointmentCard(
    Map<String, dynamic> appointment,
    int index,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, AppColors.cream.withOpacity(0.3)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.08),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.primaryButton.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with avatar and status
            Row(
              children: [
                // Enhanced avatar with gradient border
                Container(
                  padding: EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.primaryButton, AppColors.mediumGreen],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: screenWidth * 0.055,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: screenWidth * 0.05,
                      backgroundImage: AssetImage('assets/images/profile.png'),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                // Name and appointment info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment['sitterName'] ??
                            (appointment['plant_sitter'] != null
                                ? "${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}"
                                : ''),
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit-Bold',
                          color: AppColors.darkGreen,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '#${appointment['appointmentNo'] ?? (appointment['_id'] != null ? appointment['_id'].toString().substring(0, 6) : '')}',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryButton,
                        AppColors.primaryButton.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryButton.withOpacity(0.3),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    (appointment['status'] ?? 'upcoming').toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: 'Outfit-Bold',
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Location and time info with modern icons
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cream.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryButton.withOpacity(0.1),
                ),
              ),
              child: Column(
                children: [
                  // Location
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.coral.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          color: AppColors.coral,
                          size: 16,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          appointment['address'] ??
                              appointment['location'] ??
                              'No Location',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.darkGreen,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  // Date and time
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryButton.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.schedule_rounded,
                          color: AppColors.primaryButton,
                          size: 16,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              appointment['appointment_start_date'] != null
                                  ? DateFormat('MMM d').format(
                                    DateTime.parse(
                                      appointment['appointment_start_date'],
                                    ),
                                  )
                                  : '',
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit-Bold',
                                color: AppColors.darkGreen,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              appointment['appointment_start_date'] != null &&
                                      appointment['appointment_end_date'] !=
                                          null
                                  ? "${DateFormat('h:mm a').format(DateTime.parse(appointment['appointment_start_date']))} - " +
                                      "${DateFormat('h:mm a').format(DateTime.parse(appointment['appointment_end_date']))}"
                                  : '',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.mediumGreen,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Action buttons with modern design
            Row(
              children: [
                // Check in button
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryButton,
                          AppColors.primaryButton.withOpacity(0.8),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryButton.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed:
                          checkInLoadingIndex == index
                              ? null
                              : () async {
                                final confirmed =
                                    await _showCheckInConfirmationDialog(
                                      context,
                                    );
                                if (!confirmed) return;
                                setState(() {
                                  checkInLoadingIndex = index;
                                });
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
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => SitterInProgress(),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        result['message'] ??
                                            'Failed to check in',
                                      ),
                                    ),
                                  );
                                }
                              },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child:
                          checkInLoadingIndex == index
                              ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                              : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.location_searching_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'CHECK IN',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontFamily: 'Outfit-Bold',
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                    ),
                  ),
                ),

                SizedBox(width: 8),

                // View details button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => SitterAppointmentOverview(
                                showAcceptRejectButtons: false,
                                appointmentId: appointment['_id'],
                                userType: 'plant_sitter',
                              ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(
                        color: AppColors.mediumGreen,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'DETAILS',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.mediumGreen,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 8),

                // Chat button
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.mediumGreen,
                      width: 1.5,
                    ),
                  ),
                  child: IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  MainScreen(userType: '', initialIndex: 3),
                        ),
                      );
                    },
                    icon: SvgPicture.asset(
                      'assets/icons/chat.svg',
                      color: AppColors.mediumGreen,
                      width: 18,
                      height: 18,
                    ),
                    style: IconButton.styleFrom(padding: EdgeInsets.all(8)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
                padding: EdgeInsets.all(screenWidth * 0.03),
                itemCount: upcomingAppointments.length,
                itemBuilder: (context, index) {
                  var appointment = upcomingAppointments[index];
                  return _buildAppointmentCard(
                    appointment,
                    index,
                    screenWidth,
                    screenHeight,
                  );
                },
              )
              : EmptyState(
                title: "No Appointments Yet",
                subtitle:
                    "Your upcoming appointments will appear here. Start by finding the perfect plant parent to help!",
                imageAsset: 'assets/images/plant.png',
                buttonText: 'FIND A PARENT',
                buttonIconAsset: 'assets/icons/plant.svg',
                onButtonPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              MainScreen(userType: 'sitter', initialIndex: 0),
                    ),
                  );
                },
                infoText: "Need help? Contact our support team",
                infoIcon: Icons.info_outline,
              ),
    );
  }
}
