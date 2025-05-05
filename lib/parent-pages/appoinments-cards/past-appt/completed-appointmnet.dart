import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book-appointment.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CompletedAppointmnet extends StatefulWidget {
  CompletedAppointmnet({super.key});

  @override
  State<CompletedAppointmnet> createState() => _CompletedAppointmnetState();
}

class _CompletedAppointmnetState extends State<CompletedAppointmnet> {
  bool iscompleted = true;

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
          iscompleted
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
                          Spacer(),
                          Icon(Icons.more_vert, color: Colors.grey),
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
                            'Completed',
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit-Bold',
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: screenWidth * 0.7,
                            child: CustomButton(
                              text: 'RESCHEDULE',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) {
                                      return MainScreen(userType: '');
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              shape: BoxShape.rectangle,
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
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //   children: [
                      //     ElevatedButton(
                      //       onPressed: () {},
                      //       style: ElevatedButton.styleFrom(
                      //         backgroundColor: AppColors.primaryButton,
                      //         padding: EdgeInsets.symmetric(
                      //           horizontal: screenWidth * 0.1,
                      //           vertical: screenHeight * 0.01,
                      //         ),
                      //         shape: RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(
                      //             screenWidth * 0.02,
                      //           ),
                      //         ),
                      //       ),
                      //       child: Text(
                      //         'ACCEPT',
                      //         style: TextStyle(
                      //           fontSize: 16,
                      //           fontFamily: 'Outfit-Medium',
                      //           color: Colors.white,
                      //         ),
                      //       ),
                      //     ),
                      //     OutlinedButton(
                      //       onPressed: () {},
                      //       style: OutlinedButton.styleFrom(
                      //         padding: EdgeInsets.symmetric(
                      //           horizontal: screenWidth * 0.1,
                      //           vertical: screenHeight * 0.01,
                      //         ),
                      //         side: BorderSide(color: AppColors.darkGreen),
                      //         shape: RoundedRectangleBorder(
                      //           side: BorderSide(color: AppColors.darkGreen),
                      //           borderRadius: BorderRadius.circular(
                      //             screenWidth * 0.02,
                      //           ),
                      //         ),
                      //       ),
                      //       child: Text(
                      //         'REJECT',
                      //         style: TextStyle(
                      //           fontSize: 16,
                      //           fontFamily: 'Outfit-Medium',
                      //           color: AppColors.darkGreen,
                      //         ),
                      //       ),
                      //     ),
                      // Container(
                      //   decoration: BoxDecoration(
                      //     color: Colors.transparent,
                      //     shape: BoxShape.rectangle,
                      //     borderRadius: BorderRadius.circular(
                      //       screenWidth * 0.02,
                      //     ),
                      //     border: Border.all(
                      //       color: AppColors.darkGreen,
                      //       width: screenWidth * 0.002,
                      //     ),
                      //   ),
                      //   child: IconButton(
                      //     onPressed: () {},
                      //     icon: SvgPicture.asset(
                      //       'assets/icons/chat.svg',
                      //       color: AppColors.darkGreen,
                      //     ),
                      //   ),
                      // ),
                      //   ],
                      // ),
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
