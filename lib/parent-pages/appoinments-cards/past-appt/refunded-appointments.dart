import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book-appointment.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class RefundedAppointments extends StatefulWidget {
  const RefundedAppointments({super.key});

  @override
  State<RefundedAppointments> createState() => _RefundedAppointmentsState();
}

class _RefundedAppointmentsState extends State<RefundedAppointments> {
  bool hasRefundedAppointment = true; // Toggle this for testing the empty state

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'Refunded Appointment',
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
          hasRefundedAppointment
              ? Card(
                margin: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
                                'Appointment No. #',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                'Sitter Name',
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
                      SizedBox(height: screenHeight * 0.015),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, color: Colors.grey),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: Text(
                              'Address',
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
                            '02/06/2025',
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
                            '12:00 am - 11:00 pm',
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
                      SizedBox(height: screenHeight * 0.005),
                      Row(
                        children: [
                          Text(
                            'Status:',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Text(
                            'Refunded',
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit-Bold',
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      Center(
                        child: CustomButton(
                          text: 'BOOK AGAIN',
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
                ),
              )
              : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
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
