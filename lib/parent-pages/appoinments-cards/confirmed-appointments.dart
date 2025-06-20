import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/sitter-rescheduling.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:intl/intl.dart';

// ignore: must_be_immutable
class ConfirmedAppointments extends StatefulWidget {
  const ConfirmedAppointments({super.key});

  @override
  State<ConfirmedAppointments> createState() => _ConfirmedAppointmentsState();
}

class _ConfirmedAppointmentsState extends State<ConfirmedAppointments> {
  bool hasAppointments = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> appointments = [];

  @override
  void initState() {
    super.initState();
    _fetchConfirmedAppointments();
  }

  Future<void> _fetchConfirmedAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_parent',
      appointmentSlotStatus: 'confirmed',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        appointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasAppointments = appointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasAppointments = false;
      });
    }
  }

  // Adding the popup menu for More Options
  void _showPopupMenu(
    BuildContext context,
    Offset position,
    String sitterId,
    DateTime appointmentStartDateTime,
    DateTime appointmentEndDateTime,
    String appointmentId,
  ) async {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    await showMenu(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromPoints(position, position),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(
          value: 'cancel',
          child: Text('Cancel', style: TextStyle(fontFamily: 'Outfit')),
        ),
      ],
      elevation: 8.0,
    ).then((value) {
      if (value == 'reschedule') {
        _showRescheduleDialog(
          context,
          sitterId,
          DateTime.parse(appointmentStartDateTime.toString()),
          DateTime.parse(appointmentEndDateTime.toString()),
          sitterId,
        );
      } else if (value == 'cancel') {
        _showCancelDialog(context);
      }
    });
  }

  // Reschedule dialog logic
  void _showRescheduleDialog(
    BuildContext context,
    String sitterId,
    DateTime appointmentStartDateTime,
    DateTime appointmentEndDateTime,
    String appointmentId,
  ) {
    DateTime now = DateTime.now();
    Duration difference = appointmentStartDateTime.difference(now);

    String message = '';
    String feeInfo = '';
    Color statusColor = AppColors.darkGreen;
    IconData statusIcon = Icons.check_circle_outline;

    if (difference.inHours >= 48) {
      message = 'No additional fees';
      feeInfo =
          'You can reschedule without any platform fee deduction. Are you sure you want to proceed?';
      statusColor = AppColors.darkGreen;
      statusIcon = Icons.check_circle_outline;
    } else {
      message = 'Platform fee applies';
      feeInfo =
          'Rescheduling within 48 hours will incur a platform fee. The platform fee is 10% of the service charges.';
      statusColor = Colors.orange;
      statusIcon = Icons.warning_amber_outlined;
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: screenWidth * 0.85,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.darkGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.schedule,
                    size: 40,
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: 20),

                // Title
                Text(
                  'Reschedule Appointment',
                  style: TextStyle(
                    fontFamily: 'Unbounded-Bold',
                    fontSize: 22,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),

                // Status container
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: statusColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(statusIcon, color: statusColor, size: 24),
                                SizedBox(width: 12),
                                Text(
                                  message,
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 16,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                            Text(
                              feeInfo,
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(
                            color: Colors.grey[400]!,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontFamily: 'Outfit-Bold',
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => ReschedulingScreen(
                                    appointmentId: appointmentId,
                                    appointmentDate:
                                        appointmentStartDateTime.toString(),
                                    appointmentStartTime:
                                        appointmentStartDateTime.toString(),
                                    appointmentEndTime:
                                        appointmentEndDateTime.toString(),
                                    userType: 'parent',
                                  ),
                            ),
                          );
                        },
                        child: Text(
                          'Continue',
                          style: TextStyle(
                            fontFamily: 'Outfit-Bold',
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Cancel dialog logic
  void _showCancelDialog(BuildContext context) {
    DateTime appointmentDateTime = DateTime(2025, 6, 2, 12, 0);
    DateTime now = DateTime.now();
    Duration difference = appointmentDateTime.difference(now);

    String refundPolicy;
    if (difference.inHours >= 48) {
      refundPolicy =
          'Since the appointment is more than 48 hours away, you will receive a 100% refund of service charges (platform fees retained).';
    } else {
      refundPolicy =
          'Since the appointment is less than 48 hours away, you will receive a 50% refund of service charges. Platform fees are retained, and of the retained service charges, 20% will be kept by the platform and 80% will go to the sitter.';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Confirm Cancellation',
            style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
          ),
          content: Text(
            refundPolicy,
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'No, Keep',
                style: TextStyle(
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Appointment cancelled successfully.'),
                  ),
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CancelledAppointment(),
                  ),
                );
              },
              child: Text(
                'Yes, Cancel',
                style: TextStyle(
                  fontFamily: 'Outfit-Bold',
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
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
          'Confirmed Appointment',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => MainScreen(userType: 'parent'),
              ),
              (route) => false,
            );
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
              : hasAppointments
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  var appointment = appointments[index];
                  final status = appointment['status'] ?? 'confirmed';
                  return Card(
                    margin: EdgeInsets.only(bottom: screenHeight * 0.015),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      side: BorderSide(
                        color: AppColors.darkGreen,
                        width: screenWidth * 0.002,
                      ),
                    ),
                    color: Colors.white,
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: screenWidth * 0.065,
                                    backgroundImage: AssetImage(
                                      'assets/images/profile.png',
                                    ),
                                  ),
                                  SizedBox(width: screenWidth * 0.03),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Appointment No. ${appointment['appointmentNo'] ?? (appointment['_id'] != null ? appointment['_id'].toString().substring(0, 6) : '')}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontFamily: 'Outfit',
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Text(
                                        appointment['plant_sitter'] != null
                                            ? "${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}"
                                            : (appointment['sitterName'] ?? ''),
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontFamily: 'Outfit-Bold',
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              // Display appointment status
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.03,
                                      vertical: screenHeight * 0.005,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          status == 'confirmed' ||
                                                  status == 'paid'
                                              ? Colors.green[200]
                                              : Colors.transparent,
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.02,
                                      ),
                                    ),
                                    child: Text(
                                      status == 'confirmed' || status == 'paid'
                                          ? 'CONFIRMED'
                                          : '',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'Outfit-Bold',
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTapDown:
                                        (details) => _showPopupMenu(
                                          context,
                                          details.globalPosition,
                                          appointment['plant_sitter']['_id'],
                                          DateTime.parse(
                                            appointment['appointment_start_date'],
                                          ),
                                          DateTime.parse(
                                            appointment['appointment_end_date'],
                                          ),
                                          appointment['_id'] ?? '',
                                        ),
                                    child: Icon(
                                      Icons.more_vert,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: Colors.grey,
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Expanded(
                                child: Text(
                                  (() {
                                    final addr =
                                        appointment['appointment_address_id'];
                                    if (addr != null) {
                                      String formatted =
                                          (addr['street_address']?.toString() ??
                                              '') +
                                          (addr['appartment_no']?.toString() !=
                                                  null
                                              ? ' ' +
                                                  addr['appartment_no']
                                                      .toString()
                                              : '') +
                                          ', ' +
                                          (addr['city']?.toString() ?? '') +
                                          ', ' +
                                          (addr['state']?.toString() ?? '');
                                      return formatted.trim().replaceAll(
                                        RegExp(r'^, |, ,'),
                                        '',
                                      );
                                    }
                                    return appointment['location'] ??
                                        appointment['address'] ??
                                        'No Location';
                                  })(),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit',
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.007),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                color: Colors.grey,
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Text(
                                appointment['appointment_start_date'] != null
                                    ? DateFormat('MMM d, yyyy').format(
                                      DateTime.parse(
                                        appointment['appointment_start_date'],
                                      ),
                                    )
                                    : '',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.03),
                              Icon(Icons.access_time, color: Colors.grey),
                              SizedBox(width: screenWidth * 0.02),
                              Text(
                                appointment['appointment_start_date'] != null &&
                                        appointment['appointment_end_date'] !=
                                            null
                                    ? "${DateFormat('h:mm a').format(DateTime.parse(appointment['appointment_start_date']))} - ${DateFormat('h:mm a').format(DateTime.parse(appointment['appointment_end_date']))}"
                                    : '',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          Divider(),
                          SizedBox(height: screenHeight * 0.015),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryButton,
                                    padding: EdgeInsets.symmetric(
                                      vertical: screenHeight * 0.012,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.02,
                                      ),
                                    ),
                                  ),
                                  onPressed: () {
                                    _showRescheduleDialog(
                                      context,
                                      appointment['plant_sitter']['_id'],
                                      DateTime.parse(
                                        appointment['appointment_start_date'],
                                      ),
                                      DateTime.parse(
                                        appointment['appointment_end_date'],
                                      ),
                                      appointment['_id'] ?? '',
                                    );
                                  },
                                  child: Text(
                                    'RESCHEDULE',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Medium',
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => AppointmentOverview(
                                              appointmentId:
                                                  appointment['_id'] ?? '',
                                            ),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      vertical: screenHeight * 0.012,
                                    ),
                                    side: BorderSide(
                                      color: AppColors.darkGreen,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.02,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'VIEW DETAILS',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Medium',
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                height: screenHeight * 0.048,
                                width: screenHeight * 0.048,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                  border: Border.all(
                                    color: AppColors.darkGreen,
                                    width: screenWidth * 0.002,
                                  ),
                                ),
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder:
                                            (context) => MainScreen(
                                              userType: '',
                                              initialIndex: 3,
                                            ),
                                      ),
                                    );
                                  },
                                  icon: SvgPicture.asset(
                                    'assets/icons/chat.svg',
                                    color: AppColors.darkGreen,
                                    width: screenWidth * 0.03,
                                    height: screenHeight * 0.03,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              )
              : EmptyState(
                title: "No Appointments Yet",
                subtitle:
                    "Your confirmed appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
                imageAsset: 'assets/images/plant.png',
                buttonText: 'FIND A SITTER',
                buttonIconAsset: 'assets/icons/plant.svg',
                onButtonPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return Bookappointment();
                      },
                    ),
                  );
                },
                infoText: "Need help? Contact our support team",
                infoIcon: Icons.info_outline,
              ),
    );
  }
}
