import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
// import 'package:leaf_em/parent-pages/appointment-screens/appointments-parent.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book-appointment.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/button-cards.dart';
// import 'package:leaf_em/widgets/bottom-navigation.dart';
// import 'package:leaf_em/widgets/custom-button.dart';
// import 'package:leaf_em/app-colors.dart';
// ignore: depend_on_referenced_packages
// import 'package:pie_chart/pie_chart.dart';
// ignore: depend_on_referenced_packages
// import 'package:flutter_svg/flutter_svg.dart';

class PlantParentSection extends StatefulWidget {
  final Function(int) onTabChange;
  final String userType;

  const PlantParentSection({
    super.key,
    required this.onTabChange,
    required this.userType,
  });

  @override
  _PlantParentSectionState createState() => _PlantParentSectionState();
}

class _PlantParentSectionState extends State<PlantParentSection> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // Map<String, double> dataMap = {
    //   "Completed": 33.33,
    //   "Cancelled": 33.33,
    //   "Refunded": 33.34,
    // };
    // final List<Color> colorList = [
    //   AppColors.teal,
    //   AppColors.coral,
    //   AppColors.yellow,
    // ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // GestureDetector(
        //   onTap: () {
        //     onTabChange(2);
        //   },
        //   child: Card(
        //     elevation: 0,
        //     color: Colors.white,
        //     shape: RoundedRectangleBorder(
        //       side: BorderSide(
        //         color: AppColors.gray,
        //         width: size.width * 0.002,
        //       ),
        //       borderRadius: BorderRadius.circular(size.width * 0.05),
        //     ),
        //     child: Padding(
        //       padding: EdgeInsets.symmetric(
        //         vertical: size.height * 0.02,
        //         horizontal: size.width * 0.03,
        //       ),
        //       child: Row(
        //         mainAxisAlignment: MainAxisAlignment.center,
        //         children: [
        //           SvgPicture.asset(
        //             'assets/icons/plant.svg',
        //             height: size.height * 0.05,
        //             width: size.width * 0.05,
        //             color: AppColors.darkGreen,
        //           ),
        //           // Icon(
        //           //   Icons.add_circle_outline,
        //           //   color: AppColors.darkGreen,
        //           //   size: size.width * 0.07,
        //           // ),
        //           SizedBox(width: size.width * 0.03),
        //           Text(
        //             'Add a Plant \n to get started',
        //             textAlign: TextAlign.center,
        //             style: TextStyle(
        //               fontSize: 18,
        //               fontWeight: FontWeight.w900,
        //               fontFamily: 'Outfit-Medium',
        //               color: AppColors.darkGreen,
        //             ),
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
        // SizedBox(height: size.height * 0.02),
        // Card(
        //   elevation: 0,
        //   color: Colors.white,
        //   shape: RoundedRectangleBorder(
        //     side: BorderSide(color: AppColors.gray, width: size.width * 0.002),
        //     borderRadius: BorderRadius.circular(size.width * 0.05),
        //   ),
        //   child: Padding(
        //     padding: EdgeInsets.symmetric(
        //       vertical: size.height * 0.03,
        //       horizontal: size.width * 0.07,
        //     ),
        //     child: Row(
        //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //       children: [
        //         Column(
        //           crossAxisAlignment: CrossAxisAlignment.start,
        //           children: [
        //             Text(
        //               'Average Rating',
        //               style: TextStyle(
        //                 fontSize: 16,
        //                 fontFamily: 'Outfit-Thin',
        //                 color: Colors.black,
        //                 fontWeight: FontWeight.w900,
        //               ),
        //             ),
        //             SizedBox(height: size.height * 0.005),
        //             Row(
        //               children: [
        //                 Icon(
        //                   Icons.star,
        //                   color: AppColors.yellow,
        //                   size: size.width * 0.07,
        //                 ),
        //                 SizedBox(width: size.width * 0.01),
        //                 Text(
        //                   '0/5',
        //                   style: TextStyle(
        //                     fontSize: 18,
        //                     fontWeight: FontWeight.w900,
        //                     color: Colors.black,
        //                   ),
        //                 ),
        //               ],
        //             ),
        //           ],
        //         ),
        //         Container(
        //           height: size.height * 0.05,
        //           width: size.width * 0.003,
        //           color: Colors.black,
        //         ),
        //         Column(
        //           crossAxisAlignment: CrossAxisAlignment.start,
        //           children: [
        //             Text(
        //               'Number of Reviews',
        //               style: TextStyle(
        //                 fontSize: 16,
        //                 fontFamily: 'Outfit-Thin',
        //                 color: Colors.black,
        //                 fontWeight: FontWeight.w900,
        //               ),
        //             ),
        //             SizedBox(height: size.height * 0.005),
        //             Row(
        //               children: [
        //                 Icon(
        //                   Icons.message,
        //                   color: AppColors.yellow,
        //                   size: size.width * 0.07,
        //                 ),
        //                 SizedBox(width: size.width * 0.02),
        //                 Text(
        //                   '0',
        //                   style: TextStyle(
        //                     fontSize: 18,
        //                     fontWeight: FontWeight.w900,
        //                     color: Colors.black,
        //                   ),
        //                 ),
        //               ],
        //             ),
        //           ],
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
        // SizedBox(height: size.height * 0.02),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Welcome to ",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(width: size.width * 0.01),
            Text(
              "Leaf'Em!",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        SizedBox(height: size.height * 0.02),
        Text(
          "We are here to help you with your plant care needs.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.02),
        Padding(
          padding: EdgeInsets.all(size.width * 0.04),
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => BookAppointmnet()),
                  );
                },
                child: ButtonCards(
                  title: 'Book an Appointment',
                  imagePath: 'assets/icons/calendar-date-schedule.svg',
                  backgroundColor: AppColors.primaryButton,
                ),
              ),
              SizedBox(height: size.height * 0.02),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) => MainScreen(
                            userType: widget.userType,
                            initialIndex: 1,
                          ),
                    ),
                  );
                },
                child: ButtonCards(
                  title: 'Current Appointments',
                  imagePath: 'assets/icons/9653427611715236948.svg',
                  showNumber: true,
                  backgroundColor: AppColors.lightGreen,
                ),
              ),
            ],
          ),
        ),
        // CustomButton(
        //   text: 'Book an Appointment',
        //   onPressed: () {
        //     Navigator.of(
        //       context,
        //     ).push(MaterialPageRoute(builder: (context) => BookAppointmnet()));
        //   },
        // ),
        // SizedBox(height: size.height * 0.02),
        // CustomButton(
        //   text: 'Current Appointments',
        //   onPressed: () {
        //     Navigator.of(context).push(
        //       MaterialPageRoute(
        //         builder:
        //             (context) =>
        //                 MainScreen(userType: widget.userType, initialIndex: 1),
        //       ),
        //     );
        //   },
        // ),
      ],
    );
  }
}

//   Widget _buildStatsCard({
//     required BuildContext context,
//     required String count,
//     required String label,
//     required Color color,
//     required Color textColor,
//     required Color overlayColor,
//   }) {
//     final size = MediaQuery.of(context).size;
//     return Container(
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: BorderRadius.circular(size.width * 0.05),
//       ),
//       child: Stack(
//         children: [
//           Positioned(
//             top: 0,
//             right: 0,
//             child: Container(
//               width: size.width * 1,
//               height: size.height * 0.15,
//               decoration: BoxDecoration(
//                 color: overlayColor,
//                 borderRadius: BorderRadius.only(
//                   bottomRight: Radius.circular(size.width * 1),
//                   bottomLeft: Radius.circular(size.width * 0.15),
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: EdgeInsets.all(size.width * 0.04),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   count,
//                   style: TextStyle(
//                     fontSize: 36,
//                     fontFamily: 'Outfit-Medium',
//                     fontWeight: FontWeight.w900,
//                     color: textColor,
//                   ),
//                 ),
//                 SizedBox(height: size.height * 0.003),
//                 Text(
//                   label.split(' ')[0],
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontFamily: 'Outfit-Medium',
//                     fontWeight: FontWeight.w500,
//                     color: textColor,
//                   ),
//                 ),
//                 Text(
//                   'Appointments',
//                   style: TextStyle(
//                     fontSize: 15,
//                     fontFamily: 'Outfit-Medium',
//                     fontWeight: FontWeight.w500,
//                     color: textColor,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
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
