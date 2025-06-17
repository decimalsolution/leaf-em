import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class SitterMissedAppointment extends StatefulWidget {
  const SitterMissedAppointment({super.key});

  @override
  State<SitterMissedAppointment> createState() =>
      _SitterMissedAppointmentState();
}

class _SitterMissedAppointmentState extends State<SitterMissedAppointment> {
  bool hasMissedAppointments = true;

  List<Map<String, dynamic>> missedAppointments = [
    {
      'appointmentNo': '#12345',
      'parentName': 'John Doe',
      'address': '123 Leaf Street, Green City',
      'date': '02/06/2025',
      'time': '12:00 am - 11:00 pm',
      'status': 'missed',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'Missed Appointment',
          style: TextStyle(
            fontSize: 24,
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
          hasMissedAppointments
              ? ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.03),
                itemCount: missedAppointments.length,
                itemBuilder: (context, index) {
                  var appointment = missedAppointments[index];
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
                                    'Appointment No. ${appointment['appointmentNo']}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit',
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    appointment['parentName'],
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
                                  color: AppColors.coral.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                ),
                                child: Text(
                                  'Missed',
                                  style: TextStyle(
                                    color: AppColors.coral,
                                    fontSize: 12,
                                    fontFamily: 'Outfit-Bold',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.02),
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
                                    fontSize: 14,
                                    fontFamily: 'Outfit',
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.015),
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
                        ],
                      ),
                    ),
                  );
                },
              )
              : EmptyState(
                title: "No Appointments Yet",
                subtitle:
                    "Your missed appointments will appear here. Start by finding the perfect plant parent to help!",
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
