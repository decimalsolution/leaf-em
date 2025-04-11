import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-questions.dart';
import 'package:leaf_em/widgets/button-cards.dart';
import 'package:leaf_em/widgets/custom-button.dart';
// import 'package:leaf_em/widgets/sitter-earnings-card.dart';
// ignore: depend_on_referenced_packages
// import 'package:pie_chart/pie_chart.dart';

// ignore: must_be_immutable
class PlantSitterSection extends StatelessWidget {
  final double score;
  Map<String, double> dataMap = {
    "Completed": 33.33,
    "Cancelled": 33.33,
    "Refunded": 33.34,
  };
  final List<Color> colorList = [
    AppColors.teal,
    AppColors.primaryButton,
    AppColors.yellow,
  ];

  PlantSitterSection({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Column(
      children: [
        SizedBox(height: size.height * 0.01),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Ready to become a sitter?',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Unbounded',
                color: Colors.black,
              ),
            ),
            SizedBox(width: size.width * 0.02),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => AddresstoCompleteProfile(userType: ''),
                  ),
                );
              },
              child: Text(
                'Click Here',
                style: TextStyle(
                  color: AppColors.primaryButton,
                  fontSize: 14,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.primaryButton,
                  decorationThickness: 2,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: size.height * 0.01),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: Colors.grey[700]!,
              width: size.width * 0.002,
            ),
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: size.height * 0.03,
              horizontal: size.width * 0.07,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Average Rating',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Thin',
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: size.height * 0.005),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: AppColors.yellow,
                          size: size.width * 0.07,
                        ),
                        SizedBox(width: size.width * 0.01),
                        Text(
                          '0/5',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  height: size.height * 0.05,
                  width: size.width * 0.003,
                  color: Colors.black,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Number of Reviews',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Thin',
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: size.height * 0.005),
                    Row(
                      children: [
                        Icon(
                          Icons.message,
                          color: AppColors.yellow,
                          size: size.width * 0.07,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          '0',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: size.height * 0.02),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: Colors.grey[700]!,
              width: size.width * 0.002,
            ),
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: size.height * 0.03,
              horizontal: size.width * 0.04,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Background Check',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: size.height * 0.01),
                Text(
                  'Make sure you complete your background check in order to start accepting appointments!',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: size.height * 0.01),
                // InkWell(
                //   onTap: () {},
                //   child: Text(
                //     'Click here to complete your background check through Checkr',
                //     style: TextStyle(
                //       color: AppColors.darkGreen,
                //       fontSize: 14,
                //       decoration: TextDecoration.underline,
                //       decorationColor: AppColors.darkGreen,
                //       decorationThickness: 2,
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        ),
        SizedBox(height: size.height * 0.02),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: Colors.grey[700]!,
              width: size.width * 0.002,
            ),
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: size.height * 0.03,
              horizontal: size.width * 0.04,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Onboarding Checklist',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Bold',
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: size.height * 0.02),
                _buildChecklistItem(context, 'Profile Information'),
                _buildChecklistItem(context, 'Bank Information'),
                _buildChecklistItem(context, 'Service Area'),
                _buildChecklistItem(context, 'Set My Rate'),
                _buildChecklistItem(context, 'Take a Quiz'),
              ],
            ),
          ),
        ),
        SizedBox(height: size.height * 0.02),
        // Container(
        //   decoration: BoxDecoration(
        //     color: Color(0xFF4A6A7C),
        //     borderRadius: BorderRadius.circular(size.width * 0.05),
        //   ),
        //   child: Stack(
        //     children: [
        //       Positioned(
        //         top: 0,
        //         right: 0,
        //         child: Container(
        //           width: size.width * 0.3,
        //           height: size.height * 0.08,
        //           decoration: BoxDecoration(
        //             color: Colors.white.withOpacity(0.1),
        //             borderRadius: BorderRadius.only(
        //               topRight: Radius.circular(size.width * 0.05),
        //               bottomLeft: Radius.circular(size.width * 0.15),
        //             ),
        //           ),
        //         ),
        //       ),
        //       Padding(
        //         padding: EdgeInsets.symmetric(
        //           vertical: size.height * 0.025,
        //           horizontal: size.width * 0.07,
        //         ),
        //         child: Row(
        //           children: [
        //             Text(
        //               '0',
        //               style: TextStyle(
        //                 fontSize: 32,
        //                 fontWeight: FontWeight.w900,
        //                 fontFamily: 'Outfit-Medium',
        //                 color: Colors.white,
        //               ),
        //             ),
        //             SizedBox(width: size.width * 0.03),
        //             Text(
        //               'Pending Appointment Requests',
        //               style: TextStyle(
        //                 fontSize: 16,
        //                 fontFamily: 'Outfit-Medium',
        //                 color: Colors.white,
        //               ),
        //             ),
        //           ],
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        // SizedBox(height: size.height * 0.02),
        // GridView.count(
        //   crossAxisCount: 2,
        //   shrinkWrap: true,
        //   physics: NeverScrollableScrollPhysics(),
        //   mainAxisSpacing: size.height * 0.018,
        //   crossAxisSpacing: size.width * 0.04,
        //   childAspectRatio: 1.3,
        //   children: [
        //     _buildStatsCard(
        //       context: context,
        //       count: "00",
        //       label: "Completed Appointments",
        //       color: Color(0xFF2DC5D3),
        //       textColor: Colors.black,
        //       overlayColor: Colors.white.withOpacity(0.1),
        //     ),
        //     _buildStatsCard(
        //       context: context,
        //       count: "00",
        //       label: "Upcoming Appointments",
        //       color: Color(0xFFA7D676),
        //       textColor: Colors.black,
        //       overlayColor: Colors.white.withOpacity(0.1),
        //     ),
        //     _buildStatsCard(
        //       context: context,
        //       count: "00",
        //       label: "Cancelled Appointments",
        //       color: Color(0xFFED6653),
        //       textColor: Colors.black,
        //       overlayColor: Colors.white.withOpacity(0.1),
        //     ),
        //     _buildStatsCard(
        //       context: context,
        //       count: "00",
        //       label: "Refunded Appointments",
        //       color: Color(0xFFFEBD0B),
        //       textColor: Colors.black,
        //       overlayColor: Colors.white.withOpacity(0.2),
        //     ),
        //   ],
        // ),
        ButtonCards(
          title: 'Pending Appointment',
          imagePath: 'assets/icons/calendar-date-schedule.svg',
          backgroundColor: Color(0xFF4A6A7C),
          showNumber: true,
        ),
        SizedBox(height: size.height * 0.015),
        ButtonCards(
          title: 'Completed Appointment',
          imagePath: 'assets/icons/calendar-date-schedule.svg',
          backgroundColor: AppColors.teal,
          showNumber: true,
        ),
        SizedBox(height: size.height * 0.015),
        ButtonCards(
          title: 'Upcoming Appointment',
          imagePath: 'assets/icons/calendar-date-schedule.svg',
          backgroundColor: AppColors.lightGreen,
          showNumber: true,
        ),
        SizedBox(height: size.height * 0.015),
        ButtonCards(
          title: 'Cancelled Appointment',
          imagePath: 'assets/icons/calendar-date-schedule.svg',
          backgroundColor: AppColors.coral,
          showNumber: true,
        ),
        SizedBox(height: size.height * 0.015),
        ButtonCards(
          title: 'Refunded Appointment',
          imagePath: 'assets/icons/calendar-date-schedule.svg',
          backgroundColor: AppColors.yellow,
          showNumber: true,
        ),
        // SizedBox(height: size.height * 0.015),
        // Padding(
        //   padding: EdgeInsets.all(size.width * 0.04),
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       Text(
        //         'Last 30 Days Activity',
        //         style: TextStyle(
        //           fontSize: 16,
        //           fontFamily: 'Outfit-Medium',
        //           color: Colors.black,
        //         ),
        //       ),
        //       Row(
        //         mainAxisAlignment: MainAxisAlignment.start,
        //         mainAxisSize: MainAxisSize.min,
        //         children: [
        //           SizedBox(
        //             height: size.height * 0.2,
        //             width: size.width * 0.37,
        //             child: Stack(
        //               alignment: Alignment.center,
        //               children: [
        //                 PieChart(
        //                   dataMap: dataMap,
        //                   colorList: colorList,
        //                   chartType: ChartType.ring,
        //                   ringStrokeWidth: size.width / 25,
        //                   chartRadius: size.width / 2.3,
        //                   legendOptions: LegendOptions(showLegends: false),
        //                   chartValuesOptions: ChartValuesOptions(
        //                     showChartValues: false,
        //                   ),
        //                   totalValue: 100,
        //                 ),
        //                 Column(
        //                   mainAxisSize: MainAxisSize.min,
        //                   mainAxisAlignment: MainAxisAlignment.center,
        //                   children: [
        //                     Text(
        //                       'Total Appt.',
        //                       style: TextStyle(
        //                         fontSize: 16,
        //                         color: Colors.black,
        //                         fontFamily: 'Outfit-Thin',
        //                         fontWeight: FontWeight.w900,
        //                       ),
        //                     ),
        //                     Text(
        //                       '0',
        //                       style: TextStyle(
        //                         fontSize: 34,
        //                         fontWeight: FontWeight.w700,
        //                         fontFamily: 'Outfit-Medium',
        //                       ),
        //                     ),
        //                   ],
        //                 ),
        //               ],
        //             ),
        //           ),
        //           SizedBox(width: size.width * 0.2),
        //           Column(
        //             mainAxisAlignment: MainAxisAlignment.start,
        //             children: [
        //               _buildLegendItem(
        //                 'Completed',
        //                 '33.33%',
        //                 Color(0xFF2DC5D3),
        //                 context,
        //               ),
        //               SizedBox(height: 16),
        //               _buildLegendItem(
        //                 'Cancelled',
        //                 '33.33%',
        //                 Color(0xFFED6653),
        //                 context,
        //               ),
        //               SizedBox(height: 16),
        //               _buildLegendItem(
        //                 'Refunded',
        //                 '33.34%',
        //                 Color(0xFFFEBD0B),
        //                 context,
        //               ),
        //             ],
        //           ),
        //         ],
        //       ),
        //     ],
        //   ),
        // ),
        // SizedBox(height: size.height * 0.02),
        // EarningsCard(),
        SizedBox(height: size.height * 0.02),
        Container(
          width: size.width * 1,
          height: size.height * 0.15,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomButton(
                    text: 'TAKE A QUIZ',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TestScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Widget _buildStatsCard({
  //   required BuildContext context,
  //   required String count,
  //   required String label,
  //   required Color color,
  //   required Color textColor,
  //   required Color overlayColor,
  // }) {
  //   final size = MediaQuery.of(context).size;
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: color,
  //       borderRadius: BorderRadius.circular(size.width * 0.05),
  //     ),
  //     child: Stack(
  //       children: [
  //         Positioned(
  //           top: 0,
  //           right: 0,
  //           child: Container(
  //             width: size.width * 1,
  //             height: size.height * 0.15,
  //             decoration: BoxDecoration(
  //               color: overlayColor,
  //               borderRadius: BorderRadius.only(
  //                 bottomRight: Radius.circular(size.width * 1),
  //                 bottomLeft: Radius.circular(size.width * 0.15),
  //               ),
  //             ),
  //           ),
  //         ),
  //         Padding(
  //           padding: EdgeInsets.all(size.width * 0.04),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               Text(
  //                 count,
  //                 style: TextStyle(
  //                   fontSize: 36,
  //                   fontFamily: 'Outfit-Medium',
  //                   fontWeight: FontWeight.w900,
  //                   color: textColor,
  //                 ),
  //               ),
  //               SizedBox(height: size.height * 0.003),
  //               Text(
  //                 label.split(' ')[0],
  //                 style: TextStyle(
  //                   fontSize: 14,
  //                   fontFamily: 'Outfit-Medium',
  //                   fontWeight: FontWeight.w500,
  //                   color: textColor,
  //                 ),
  //               ),
  //               Text(
  //                 'Appointments',
  //                 style: TextStyle(
  //                   fontSize: 15,
  //                   fontFamily: 'Outfit-Medium',
  //                   fontWeight: FontWeight.w500,
  //                   color: textColor,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildLegendItem(
  //   String label,
  //   String percentage,
  //   Color color,
  //   BuildContext context,
  // ) {
  //   final size = MediaQuery.of(context).size;
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         label,
  //         style: const TextStyle(
  //           fontSize: 14,
  //           fontWeight: FontWeight.w900,
  //           fontFamily: 'Outfit-Thin',
  //         ),
  //       ),
  //       Text(
  //         percentage,
  //         style: const TextStyle(fontSize: 14, fontFamily: 'Outfit-Bold'),
  //       ),
  //       Container(
  //         width: size.width * 0.2,
  //         height: size.height * 0.01,
  //         decoration: BoxDecoration(
  //           color: color,
  //           borderRadius: BorderRadius.circular(size.width * 0.02),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildChecklistItem(BuildContext context, String title) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.005),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: size.width * 0.02,
                height: size.width * 0.03,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green,
                ),
              ),
              SizedBox(width: size.width * 0.03),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit',
                  color: Colors.black,
                ),
              ),
            ],
          ),
          Image.asset('assets/icons/infoBadg.png', width: size.width * 0.045),
        ],
      ),
    );
  }
}
