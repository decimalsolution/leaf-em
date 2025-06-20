import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/screens/completed-appointment%20overview.dart';
import 'package:leaf_em/screens/dispute.dart';
import 'package:leaf_em/screens/write-review.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:intl/intl.dart';

class CompletedAppointmnet extends StatefulWidget {
  const CompletedAppointmnet({super.key});

  @override
  State<CompletedAppointmnet> createState() => _CompletedAppointmnetState();
}

class _CompletedAppointmnetState extends State<CompletedAppointmnet> {
  bool isLoading = true;
  String? errorMessage;
  bool isCompleted = true;
  List<Map<String, dynamic>> completedAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchCompletedAppointments();
  }

  Future<void> _fetchCompletedAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_parent',
      appointmentSlotStatus: 'completed',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        completedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        isCompleted = completedAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        isCompleted = false;
      });
    }
  }

  void _showPopupMenu(
    BuildContext context,
    Offset offset,
    Map<String, dynamic> appointment,
  ) async {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    await showMenu(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromPoints(offset, offset),
        Rect.fromPoints(Offset.zero, overlay.size.bottomRight(Offset.zero)),
      ),
      color: Colors.white,
      items: [
        PopupMenuItem(
          value: 'dispute',
          child: Text(
            'Dispute',
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
        ),
        PopupMenuItem(
          value: 'view_details',
          child: Text(
            'View Details',
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
        ),
      ],
    ).then((value) {
      if (value == 'dispute') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DisputeScreen()),
        );
      } else if (value == 'view_details') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => CompletedAppointmentOverview(
                  appointmentId: appointment['_id'],
                ),
          ),
        );
      }
    });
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
          'Completed Appointment',
          style: TextStyle(
            fontSize: 20,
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
              : isCompleted
              ? ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.03),
                itemCount: completedAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = completedAppointments[index];
                  final status = appointment['status'] ?? 'completed';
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
                            children: [
                              CircleAvatar(
                                radius: screenWidth * 0.065,
                                backgroundImage: AssetImage(
                                  'assets/images/profile.png',
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.03),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                    appointment['sitterName'] ??
                                        (appointment['plant_sitter'] != null
                                            ? "${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}"
                                            : ''),
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Bold',
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.03,
                                  vertical: screenHeight * 0.005,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      status == 'completed'
                                          ? Colors.green[100]
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                ),
                                child: Text(
                                  status == 'completed' ? 'COMPLETED' : '',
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
                                      appointment,
                                    ),
                                child: Icon(
                                  Icons.more_vert,
                                  color: Colors.grey,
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
                                    return appointment['address'] ??
                                        appointment['location'] ??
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
                                  fontFamily: 'Outfit',
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryButton,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.12,
                                    vertical: screenHeight * 0.01,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => WriteReviewScreen(
                                            appointmentId:
                                                appointment['_id'].toString(),
                                            revieweeId:
                                                appointment['plant_sitter']['_id']
                                                    .toString(),
                                            revieweeName:
                                                '${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}',
                                          ),
                                    ),
                                  );
                                },
                                child: Text(
                                  'REVIEW & TIP',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit-Medium',
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => Bookappointment(),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.12,
                                    vertical: screenHeight * 0.01,
                                  ),
                                  side: BorderSide(color: AppColors.darkGreen),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'BOOK AGAIN',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit-Medium',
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
                    "Your completed appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
                imageAsset: 'assets/images/plant.png',
                buttonText: 'FIND A SITTER',
                buttonIconAsset: 'assets/icons/plant.svg',
                onButtonPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Bookappointment()),
                  );
                },
                infoText: "Need help? Contact our support team",
                infoIcon: Icons.info_outline,
              ),
    );
  }
}
