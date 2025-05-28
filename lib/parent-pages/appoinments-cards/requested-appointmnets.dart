import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-date-time.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/extras/book-appointment.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RequestedAppointment extends StatefulWidget {
  const RequestedAppointment({super.key});

  @override
  State<RequestedAppointment> createState() => _RequestedAppointmentState();
}

class _RequestedAppointmentState extends State<RequestedAppointment> {
  bool hasRequestedAppointment = true;

  void _showRescheduleDialog(BuildContext context, String status) {
    if (status == 'pending') {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              'Cannot Reschedule',
              style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
            ),
            content: Text(
              'This appointment is pending sitter confirmation. Please wait for the sitter to accept or reject.',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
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
      return;
    }

    DateTime appointmentDateTime = DateTime(2025, 6, 2, 12, 0);
    DateTime now = DateTime.now();
    Duration difference = appointmentDateTime.difference(now);

    if (difference.inHours >= 48) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              'Reschedule Appointment',
              style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
            ),
            content: Text(
              'You can reschedule this appointment without any penalties.',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Cancel',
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
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AppointmentDateTime(),
                    ),
                  );
                },
                child: Text(
                  'Proceed',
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
    } else {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              'Reschedule with Fee',
              style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
            ),
            content: Text(
              'Rescheduling within 48 hours requires an additional platform fee. Do you want to continue?',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'No, Cancel',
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
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AppointmentDateTime(),
                    ),
                  );
                },
                child: Text(
                  'Yes, Continue',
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
  }

  void _showCancelDialog(BuildContext context, String status) {
    if (status == 'pending') {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              'Cannot Cancel',
              style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
            ),
            content: Text(
              'This appointment is pending sitter confirmation. Please wait for the sitter to accept or reject.',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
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
      return;
    }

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
    List<Map<String, dynamic>> appointments = [
      {
        'appointmentNo': '#12345',
        'sitterName': 'Sitter A',
        'address': '123 Green Street',
        'date': '02/06/2025',
        'time': '12:00 am - 11:00 pm',
        'status': 'pending', // Added status field
      },
      {
        'appointmentNo': '#67890',
        'sitterName': 'Sitter B',
        'address': '456 Leaf Avenue',
        'date': '05/06/2025',
        'time': '10:00 am - 5:00 pm',
        'status': 'accepted', // Added status field
      },
    ];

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
          hasRequestedAppointment
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  var appointment = appointments[index];
                  final status = appointment['status'];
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
                                          'Appointment No. ${appointment['appointmentNo']}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontFamily: 'Outfit',
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        Text(
                                          appointment['sitterName'],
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
                                            ? Colors.green[100]
                                            : Colors.red[100],
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                  ),
                                  child: Text(
                                    status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Bold',
                                      color:
                                          status == 'pending'
                                              ? Colors.orange[800]
                                              : status == 'accepted'
                                              ? Colors.green[800]
                                              : Colors.red[800],
                                    ),
                                  ),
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
                                    appointment['address'],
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
                                  appointment['date'],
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
                                  appointment['time'],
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
                                  onPressed:
                                      status == 'pending'
                                          ? () => _showRescheduleDialog(
                                            context,
                                            status,
                                          )
                                          : () => _showRescheduleDialog(
                                            context,
                                            status,
                                          ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        status == 'pending'
                                            ? Colors.grey[300]
                                            : AppColors.primaryButton,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.1,
                                      vertical: screenHeight * 0.01,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.02,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'RESCHEDULE',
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
                                  onPressed:
                                      status == 'pending'
                                          ? () =>
                                              _showCancelDialog(context, status)
                                          : () => _showCancelDialog(
                                            context,
                                            status,
                                          ),
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.1,
                                      vertical: screenHeight * 0.01,
                                    ),
                                    side: BorderSide(
                                      color:
                                          status == 'pending'
                                              ? (Colors.grey[300] ??
                                                  Colors.grey)
                                              : AppColors.darkGreen,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.03,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'CANCEL',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                      color:
                                          status == 'pending'
                                              ? Colors.grey[600]
                                              : AppColors.darkGreen,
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
