import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class EarningsCard extends StatelessWidget {
  final String title;
  final double totalEarnings;

  const EarningsCard({
    Key? key,
    this.title = "Your Earnings",
    this.totalEarnings = 0.00,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final yAxisValues = [0, 2, 4, 6, 8, 10];
    final dayLabels = ["Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon"];

    return Container(
      height: size.height * 0.32,
      padding: EdgeInsets.all(size.width * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.02),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
              fontFamily: 'Outfit-Thin',
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            "\$${totalEarnings.toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              fontFamily: 'Outfit-Medium',
            ),
          ),
          Divider(color: AppColors.neutralBeige),
          SizedBox(
            height: size.height * 0.2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...yAxisValues.reversed.map(
                  (value) => Expanded(
                    child: Row(
                      children: [
                        SizedBox(
                          width: size.width * 0.05,
                          child: Text(
                            value.toString(),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                              fontFamily: 'Outfit-Thin',
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: size.height * 0.001,
                            color: Colors.grey.shade200,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: size.height * 0.01),
                Row(
                  children: [
                    SizedBox(width: size.width * 0.05),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children:
                            dayLabels
                                .map(
                                  (day) => Text(
                                    day,
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Thin',
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
