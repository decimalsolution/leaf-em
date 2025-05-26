import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';

class SitterRequestedAppointment extends StatefulWidget {
  const SitterRequestedAppointment({super.key});

  @override
  State<SitterRequestedAppointment> createState() =>
      _SitterRequestedAppointmentState();
}

class _SitterRequestedAppointmentState
    extends State<SitterRequestedAppointment> {
  bool hasrequuestedAppointment = true;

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
          hasrequuestedAppointment
              ? InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => SitterAppointmentOverview(),
                    ),
                  );
                },
                child: Card(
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
                                  'Parent Name',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Outfit-Bold',
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            // Spacer(),
                            // IconButton(
                            //   icon: Icon(Icons.more_vert_sharp),
                            //   onPressed: () {},
                            // ),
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
                        SizedBox(height: screenHeight * 0.015),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryButton,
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
                                'ACCEPT',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Medium',
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.1,
                                  vertical: screenHeight * 0.01,
                                ),
                                side: BorderSide(color: AppColors.darkGreen),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(color: AppColors.darkGreen),
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                ),
                              ),
                              child: Text(
                                'REJECT',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ),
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
                      ],
                    ),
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
                ],
              ),
    );
  }
}
