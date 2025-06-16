import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class InProgress extends StatefulWidget {
  const InProgress({super.key});

  @override
  State<InProgress> createState() => _InProgressState();
}

class _InProgressState extends State<InProgress> {
  bool hasInProgressAppointments = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> inProgressAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchInProgressAppointments();
  }

  Future<void> _fetchInProgressAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_parent',
      appointmentSlotStatus: 'current',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        inProgressAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasInProgressAppointments = inProgressAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasInProgressAppointments = false;
      });
    }
  }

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
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'In Progress Appointments',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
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
              : hasInProgressAppointments
              ? ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.03),
                itemCount: inProgressAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = inProgressAppointments[index];
                  final status = appointment['status'] ?? 'In Progress';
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
                        mainAxisSize: MainAxisSize.min,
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
                              Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.03,
                                  vertical: screenHeight * 0.005,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      status == 'in_progress' ||
                                              status == 'In Progress'
                                          ? Colors.green[200]
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                ),
                                child: Text(
                                  (status == 'in_progress' ||
                                          status == 'In Progress')
                                      ? 'IN PROGRESS'
                                      : '',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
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
                                  appointment['location'] ??
                                      appointment['address'] ??
                                      '',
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
                                    ? appointment['appointment_start_date']
                                    : (appointment['date'] ?? ''),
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
                                appointment['time'] ?? '',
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
                                onPressed: () {
                                  final lat =
                                      appointment['latitude'] ??
                                      (appointment['location_latitude']
                                              ?.toString() ??
                                          '');
                                  final lng =
                                      appointment['longitude'] ??
                                      (appointment['location_longitude']
                                              ?.toString() ??
                                          '');
                                  if (lat.isNotEmpty && lng.isNotEmpty) {
                                    _openGoogleMaps(lat, lng);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryButton,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.08,
                                    vertical: screenHeight * 0.01,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'VIEW LOCATION',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Medium',
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => AppointmentOverview(
                                            showButtonsAndText: false,
                                            appointmentId:
                                                appointment['_id'] ?? '',
                                          ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.01,
                                  ),
                                  side: BorderSide(color: AppColors.darkGreen),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                  ),
                                ),

                                child: SvgPicture.asset(
                                  'assets/icons/chat.svg',
                                  color: AppColors.darkGreen,
                                  width: screenWidth * 0.03,
                                  height: screenHeight * 0.03,
                                ),
                              ),
                              // Container(
                              //   height: screenHeight * 0.04,
                              //   decoration: BoxDecoration(
                              //     color: Colors.transparent,
                              //     borderRadius: BorderRadius.circular(
                              //       screenWidth * 0.02,
                              //     ),
                              //     border: Border.all(
                              //       color: AppColors.darkGreen,
                              //       width: screenWidth * 0.002,
                              //     ),
                              //   ),
                              //   child: IconButton(
                              //     onPressed: () {
                              //       Navigator.of(context).push(
                              //         MaterialPageRoute(
                              //           builder:
                              //               (context) => MainScreen(
                              //                 userType: '',
                              //                 initialIndex: 3,
                              //               ),
                              //         ),
                              //       );
                              //     },
                              //     icon: SvgPicture.asset(
                              //       'assets/icons/chat.svg',
                              //       color: AppColors.darkGreen,
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ],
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
                              return Bookappointment();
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
