import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/extras/book-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';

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
    final result = await AppointmentService().fetchAppointments();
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
        _showCancelDialog(context);
      }
    });
  }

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
            'Refund Policy',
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
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CancelledAppointment(),
                  ),
                );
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
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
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
              : hasRequestedAppointment
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  var appointment = appointments[index];
                  final status = appointment['status'] ?? 'pending';
                  return InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AppointmentOverview(),
                        ),
                      );
                    },
                    child: Card(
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
                                          'Appointment No. ${appointment['appointmentNo'] ?? appointment['_id'].substring(0, 6) ?? ''}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontFamily: 'Outfit',
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        Text(
                                          appointment['plant_sitter'] != null
                                              ? "${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}"
                                              : '',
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
                                            status == 'pending'
                                                ? Colors.orange[100]
                                                : status == 'accepted'
                                                ? AppColors.green
                                                : Colors.transparent,
                                        borderRadius: BorderRadius.circular(
                                          screenWidth * 0.02,
                                        ),
                                      ),
                                      child: Text(
                                        status == 'pending'
                                            ? 'PENDING'
                                            : status == 'accepted'
                                            ? 'ACCEPTED NOT PAID'
                                            : '',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontFamily: 'Outfit-Bold',
                                          color:
                                              status == 'pending'
                                                  ? AppColors.coral
                                                  : status == 'accepted'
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
                                            status,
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
                                    appointment['location'] ?? 'No address',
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
                                  appointment['appointment_start_date'] !=
                                              null &&
                                          appointment['appointment_start_date'] !=
                                              '' &&
                                          appointment['appointment_end_date'] !=
                                              null &&
                                          appointment['appointment_end_date'] !=
                                              ''
                                      ? "${DateFormat('MMM d, yyyy').format(DateTime.parse(appointment['appointment_start_date']))} - ${DateFormat('MMM d, yyyy').format(DateTime.parse(appointment['appointment_end_date']))}"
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
                                  appointment['time'] ?? '08:00 AM - 05:00 PM',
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ElevatedButton(
                                  style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty.all(
                                      status == 'pending'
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
                                  ),
                                  onPressed: () {
                                    if (status == 'pending') {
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
                                                  PaymentOverviewScreen(),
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
                                          status == 'pending'
                                              ? Colors.grey[600]
                                              : Colors.white,
                                    ),
                                  ),
                                ),
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => AppointmentOverview(),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.06,
                                      vertical: screenHeight * 0.01,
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
                                Container(
                                  height: screenHeight * 0.04,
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
                    ),
                  );
                },
              )
              : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/plant.png',
                    width: screenWidth * 0.9,
                    height: screenHeight * 0.2,
                  ),
                  Text(
                    "You don't have any \n appointments yet!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                    ),
                    child: CustomButton(
                      text: 'FIND A SITTER',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return BookAppointmnet();
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
    );
  }
}
