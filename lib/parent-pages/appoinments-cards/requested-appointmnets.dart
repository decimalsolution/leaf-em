import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/extras/book-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/widgets/empty-state.dart';

class RequestedAppointment extends StatefulWidget {
  const RequestedAppointment({super.key});

  @override
  State<RequestedAppointment> createState() => _RequestedAppointmentState();
}

class _RequestedAppointmentState extends State<RequestedAppointment> {
  bool hasRequestedAppointment = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> appointments = [];

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_parent',
      appointmentSlotStatus: 'requested',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      print('data: $data');
      setState(() {
        appointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasRequestedAppointment = appointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasRequestedAppointment = false;
      });
    }
  }

  void _showPopupMenu(
    BuildContext context,
    Offset position,
    String status,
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
      if (value == 'cancel') {
        _showCancelDialog(context, appointmentId);
      }
    });
  }

  void _showCancelDialog(BuildContext context, String appointmentId) {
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
            'Refund Policy',
            style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
          ),
          content: Text(
            refundPolicy,
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder:
                      (context) => Center(child: CircularProgressIndicator()),
                );
                final result = await AppointmentService().cancelAppointment(
                  appointmentId,
                  userType: 'parent',
                );
                Navigator.of(context).pop(); // Remove loading
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result['message'] ?? 'Cancelled')),
                );
                if (result['success'] == true) {
                  _fetchAppointments();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => CancelledAppointment(),
                    ),
                  );
                }
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Bold',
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
        titleSpacing: -screenWidth * 0.03,
        title: Text(
          'Requested Appointment',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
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
              : hasRequestedAppointment
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  var appointment = appointments[index];
                  final status =
                      appointment['appointment_slots']['status'] ?? 'pending';
                  final approvalStatus =
                      appointment['appointment_slots']['approval_status'] ??
                      'pending';
                  print("status: $status");
                  print('approvalStatus: $approvalStatus');
                  return Card(
                    margin: EdgeInsets.only(bottom: screenHeight * 0.02),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      side: BorderSide(
                        color: AppColors.darkGreen,
                        width: screenWidth * 0.002,
                      ),
                    ),
                    elevation: 2,
                    color: Colors.white,
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: screenWidth * 0.065,
                                backgroundImage: AssetImage(
                                  'assets/images/profile.png',
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.03),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Appt. # ${appointment['appointmentNo'] ?? (appointment['_id'] != null ? appointment['_id'].substring(0, 6) : '')}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Outfit',
                                        color: Colors.grey[600],
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      maxLines: 1,
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      appointment['plant_sitter'] != null
                                          ? "${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}"
                                          : '',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: 'Outfit-Bold',
                                        color: Colors.black,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.03,
                                      vertical: screenHeight * 0.005,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          approvalStatus == 'pending'
                                              ? Colors.orange[100]
                                              : approvalStatus == 'accepted'
                                              ? AppColors.green.withOpacity(
                                                0.15,
                                              )
                                              : Colors.transparent,
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.02,
                                      ),
                                    ),
                                    child: Text(
                                      approvalStatus == 'pending'
                                          ? 'PENDING'
                                          : approvalStatus == 'accepted'
                                          ? 'ACCEPTED NOT PAID'
                                          : '',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'Outfit-Bold',
                                        color:
                                            approvalStatus == 'pending'
                                                ? AppColors.coral
                                                : approvalStatus == 'accepted'
                                                ? AppColors.coral
                                                : Colors.transparent,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTapDown:
                                        (details) => _showPopupMenu(
                                          context,
                                          details.globalPosition,
                                          approvalStatus,
                                          appointment['_id'],
                                        ),
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Icon(
                                        Icons.more_vert,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.018),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: Colors.grey,
                                size: 20,
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Expanded(
                                child: Text(
                                  (() {
                                    final address =
                                        appointment['appointment_address_id'];
                                    if (address != null) {
                                      String formatted =
                                          (address['street_address']
                                                  ?.toString() ??
                                              '') +
                                          (address['appartment_no']
                                                      ?.toString() !=
                                                  null
                                              ? ' ' +
                                                  address['appartment_no']
                                                      .toString()
                                              : '') +
                                          ', ' +
                                          (address['city']?.toString() ?? '') +
                                          ', ' +
                                          (address['state']?.toString() ?? '');
                                      return formatted.trim().replaceAll(
                                        RegExp(r'^, |, ,'),
                                        '',
                                      );
                                    }
                                    return appointment['location'] ??
                                        'No address';
                                  })(),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit',
                                    color: Colors.black87,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                color: Colors.grey,
                                size: 18,
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Flexible(
                                child: Text(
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
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.03),
                              Icon(
                                Icons.access_time,
                                color: Colors.grey,
                                size: 18,
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Flexible(
                                child: Text(
                                  appointment['appointment_start_date'] !=
                                              null &&
                                          appointment['appointment_end_date'] !=
                                              null
                                      ? "${DateFormat('h:mm a').format(DateTime.parse(appointment['appointment_start_date']))} - ${DateFormat('h:mm a').format(DateTime.parse(appointment['appointment_end_date']))}"
                                      : '',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black87,
                                    fontFamily: 'Outfit',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.018),
                          Divider(),
                          SizedBox(height: screenHeight * 0.012),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty.all(
                                      approvalStatus == 'pending'
                                          ? Colors.grey[300]
                                          : AppColors.primaryButton,
                                    ),
                                    shape: MaterialStateProperty.all(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          screenWidth * 0.03,
                                        ),
                                      ),
                                    ),
                                    padding: MaterialStateProperty.all(
                                      EdgeInsets.symmetric(
                                        vertical: screenHeight * 0.012,
                                      ),
                                    ),
                                  ),
                                  onPressed: () {
                                    if (approvalStatus == 'pending') {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'This appointment is pending sitter confirmation.',
                                          ),
                                        ),
                                      );
                                    } else {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  PaymentOverviewScreen(
                                                    appointmentId:
                                                        appointment['_id'],
                                                  ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text(
                                    'MAKE PAYMENT',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                      color:
                                          approvalStatus == 'pending'
                                              ? Colors.grey[600]
                                              : Colors.white,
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
                                              appointmentId: appointment['_id'],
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
                                        screenWidth * 0.03,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'VIEW DETAILS',
                                    style: TextStyle(
                                      fontSize: 16,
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
                                  onPressed: () {},
                                  icon: SvgPicture.asset(
                                    'assets/icons/chat.svg',
                                    color: AppColors.darkGreen,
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
                    "Your requested appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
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
