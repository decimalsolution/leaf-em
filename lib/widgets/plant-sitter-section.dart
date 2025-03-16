import 'package:flutter/material.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/sitter-earnings-card.dart';
import 'package:pie_chart/pie_chart.dart';

// ignore: must_be_immutable
class PlantSitterSection extends StatelessWidget {
  Map<String, double> dataMap = {
    "Completed": 33.33,
    "Cancelled": 33.33,
    "Refunded": 33.34,
  };
  final List<Color> colorList = [
    Color(0xFF2DC5D3),
    Color(0xFFED6653),
    Color(0xFFFEBD0B),
  ];
  final List<String> checklistItems = [
    "Profile Information",
    "Bank Information",
    "Service Area",
    "Set my Rate",
    "Take a quiz",
  ];

  PlantSitterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Column(
      children: [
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
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: size.height * 0.005),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: size.width * 0.07,
                        ),
                        SizedBox(width: size.width * 0.01),
                        Text(
                          '0/5',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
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
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: size.height * 0.005),
                    Row(
                      children: [
                        Icon(
                          Icons.message,
                          color: Colors.amber,
                          size: size.width * 0.07,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          '0',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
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
        ), // Card(
        //   elevation: 0,
        //   color: Colors.white,
        //   shape: RoundedRectangleBorder(
        //     side: BorderSide(
        //       color: Colors.grey[700]!,
        //       width: size.width * 0.002,
        //     ),
        //     borderRadius: BorderRadius.circular(size.width * 0.05),
        //   ),
        //   child: Padding(
        //     padding: EdgeInsets.symmetric(
        //       vertical: size.height * 0.03,
        //       horizontal: size.width * 0.04,
        //     ),
        //     child: Column(
        //       mainAxisAlignment: MainAxisAlignment.start,
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Text(
        //           'Background Check',
        //           style: TextStyle(
        //             fontSize: 18,
        //             color: Colors.black,
        //             fontWeight: FontWeight.w700,
        //           ),
        //         ),
        //         SizedBox(height: size.height * 0.01),
        //         Text(
        //           'Make sure you complete your background check in order to start accepting appointments!',
        //           style: TextStyle(
        //             fontSize: 16,
        //             color: Colors.black,
        //             fontWeight: FontWeight.w400,
        //           ),
        //         ),
        //         SizedBox(height: size.height * 0.01),
        //         GestureDetector(
        //           onTap: () {},
        //           child: Text(
        //             'Click here to complete your background check through Checkr',
        //             style: TextStyle(
        //               color: Colors.black,
        //               fontSize: 16,
        //               decoration: TextDecoration.underline,
        //             ),
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
        // SizedBox(height: size.height * 0.02),
        // Card(
        //   elevation: 0,
        //   color: Colors.white,
        //   shape: RoundedRectangleBorder(
        //     side: BorderSide(
        //       color: Colors.grey[700]!,
        //       width: size.width * 0.002,
        //     ),
        //     borderRadius: BorderRadius.circular(size.width * 0.05),
        //   ),
        //   child: Padding(
        //     padding: EdgeInsets.only(
        //       top: size.height * 0.03,
        //       left: size.width * 0.05,
        //       right: size.width * 0.04,
        //       bottom: size.height * 0.02,
        //     ),
        //     child: Column(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Text(
        //           "Onboarding Checklist",
        //           style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        //         ),
        //         SizedBox(height: size.height * 0.001),
        //         Column(
        //           children:
        //               checklistItems.map((item) {
        //                 return ListTile(
        //                   contentPadding: EdgeInsets.zero,
        //                   leading: Icon(
        //                     Icons.circle,
        //                     size: size.width * 0.035,
        //                     color: Colors.green[800],
        //                   ),
        //                   title: Text(
        //                     item,
        //                     style: TextStyle(fontSize: 16, color: Colors.black),
        //                   ),
        //                   trailing: Icon(Icons.info, color: Colors.green[600]),
        //                 );
        //               }).toList(),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
        SizedBox(height: size.height * 0.02),
        Card(
          elevation: 0,
          color: Color(0xFF4A6A7C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size.width * 0.05),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: size.height * 0.025,
              horizontal: size.width * 0.07,
            ),
            child: Row(
              children: [
                Text(
                  '0',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: size.width * 0.03),
                Text(
                  'Pending Appointment Requests',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: size.height * 0.02),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          mainAxisSpacing: size.height * 0.018,
          crossAxisSpacing: size.width * 0.04,
          childAspectRatio: 1.3,
          children: [
            _buildStatsCard(
              context: context,
              count: "00",
              label: "Completed Appointments",
              color: Color(0xFF2DC5D3),
              textColor: Colors.black,
              overlayColor: Colors.white.withOpacity(0.1),
            ),
            _buildStatsCard(
              context: context,
              count: "00",
              label: "Upcoming Appointments",
              color: Color(0xFFA7D676),
              textColor: Colors.black,
              overlayColor: Colors.white.withOpacity(0.1),
            ),
            _buildStatsCard(
              context: context,
              count: "00",
              label: "Cancelled Appointments",
              color: Color(0xFFED6653),
              textColor: Colors.black,
              overlayColor: Colors.white.withOpacity(0.1),
            ),
            _buildStatsCard(
              context: context,
              count: "00",
              label: "Refunded Appointments",
              color: Color(0xFFFEBD0B), // Yellow/gold color
              textColor: Colors.black,
              overlayColor: Colors.white.withOpacity(0.2),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.all(size.width * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Last 30 Days Activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: size.height * 0.2,
                    width: size.width * 0.35,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          dataMap: dataMap,
                          colorList: colorList,
                          chartType: ChartType.ring,
                          ringStrokeWidth: size.width / 25,
                          chartRadius: size.width / 2.3,
                          legendOptions: LegendOptions(showLegends: false),
                          chartValuesOptions: ChartValuesOptions(
                            showChartValues: false,
                          ),
                          totalValue: 100,
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Total Appt.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              '0',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: size.width * 0.2),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      _buildLegendItem(
                        'Completed',
                        '33.33%',
                        Color(0xFF2DC5D3),
                        context,
                      ),
                      SizedBox(height: 16),
                      _buildLegendItem(
                        'Cancelled',
                        '33.33%',
                        Color(0xFFED6653),
                        context,
                      ),
                      SizedBox(height: 16),
                      _buildLegendItem(
                        'Refunded',
                        '33.34%',
                        Color(0xFFFEBD0B),
                        context,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: size.height * 0.02),
              EarningsCard(),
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
                    padding: EdgeInsets.symmetric(
                      horizontal: size.width * 0.05,
                    ),
                    child: CustomButton(text: 'TAKE A QUIZ', onPressed: () {}),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCard({
    required BuildContext context,
    required String count,
    required String label,
    required Color color,
    required Color textColor,
    required Color overlayColor,
  }) {
    final size = MediaQuery.of(context).size;
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size.width * 0.05),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: size.width * 1,
              height: size.height * 0.15,
              decoration: BoxDecoration(
                color: overlayColor,
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(size.width * 1),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(size.width * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
                SizedBox(height: size.height * 0.005),
                Text(
                  label.split(' ')[0],
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
                Text(
                  'Appointments',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildLegendItem(
  String label,
  String percentage,
  Color color,
  BuildContext context,
) {
  final size = MediaQuery.of(context).size;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      Text(
        percentage,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      Container(
        width: size.width * 0.2,
        height: size.height * 0.01,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ],
  );
}
