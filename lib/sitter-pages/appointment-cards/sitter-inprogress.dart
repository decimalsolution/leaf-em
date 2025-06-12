import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/flow-screens/check-out.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class SitterInProgress extends StatefulWidget {
  const SitterInProgress({super.key});

  @override
  State<SitterInProgress> createState() => _SitterInProgressState();
}

class _SitterInProgressState extends State<SitterInProgress> {
  bool hasInProgressAppointments = true;

  List<Map<String, dynamic>> inProgressAppointments = [
    {
      'appointmentNo': '#12345',
      'parentName': 'Parent Name 1',
      'address': '123 Green Street, City',
      'date': '02/06/2025',
      'time': '12:00 am - 11:00 pm',
      'status': 'In Progress',
    },
    {
      'appointmentNo': '#67890',
      'parentName': 'Parent Name 2',
      'address': '456 Leaf Avenue, City',
      'date': '05/06/2025',
      'time': '10:00 am - 5:00 pm',
      'status': 'In Progress',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -screenWidth * 0.03,
        title: Text(
          'In Progress Appointment',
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
          hasInProgressAppointments
              ? ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.03),
                itemCount: inProgressAppointments.length,
                itemBuilder: (context, index) {
                  var appointment = inProgressAppointments[index];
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
                                  color:
                                      status == 'In Progress'
                                          ? Colors.green[200]
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                ),
                                child: Text(
                                  status == 'In Progress' ? 'IN PROGRESS' : '',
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
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: screenWidth * 0.65,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => CheckOutScreen(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryButton,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.05,
                                      vertical: screenHeight * 0.01,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.02,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'CHECK OUT',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Medium',
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.05,
                                    vertical: screenHeight * 0.01,
                                  ),
                                  side: BorderSide(color: AppColors.darkGreen),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                  ),
                                ),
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
                                child: SvgPicture.asset(
                                  'assets/icons/chat.svg',
                                  color: AppColors.darkGreen,
                                  width: screenWidth * 0.03,
                                  height: screenHeight * 0.03,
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
              : Center(
                child: Column(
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
                  ],
                ),
              ),
    );
  }
}
