import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';

class PottedPlants extends StatefulWidget {
  const PottedPlants({super.key});

  @override
  State<PottedPlants> createState() => _PottedPlantsState();
}

class _PottedPlantsState extends State<PottedPlants> {
  String? _selectedOption;
  double _totalCost = 0.0;

  final Map<String, double> _pricing = {
    '1-5 Plants': 10.00,
    '6-10 Plants': 15.00,
    '11-20 Plants': 20.00,
    '21-40 Plants': 30.00,
    '41 And More': 35.00,
    'Boarding At Sitter\'s Home': 15.00,
  };

  void _updateCost(String? option) {
    setState(() {
      _selectedOption = option;
      _totalCost = option != null ? _pricing[option]! : 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Watering Service",
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              "Select No. of Plants:",
              style: TextStyle(
                fontSize: 16,
                color: AppColors.gray,
                fontFamily: 'Outfit',
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            ..._pricing.keys.map((option) {
              return RadioListTile<String>(
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option,
                      style: TextStyle(
                        fontFamily: 'Outfit-Light',
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '\$${(_pricing[option]!).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontFamily: 'Outfit-Light',
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                value: option,
                groupValue: _selectedOption,
                onChanged: (value) => _updateCost(value),
                activeColor: AppColors.primaryButton,
              );
            }).toList(),
            SizedBox(height: screenHeight * 0.02),
            Container(
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.015,
                horizontal: screenWidth * 0.03,
              ),
              decoration: BoxDecoration(
                color: AppColors.neutralBeige,
                border: Border.all(
                  color: AppColors.darkGreen,
                  width: screenWidth * 0.003,
                ),
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Cost:",
                    style: TextStyle(
                      fontFamily: 'Outfit-Light',
                      fontSize: 18,
                      color: AppColors.gray,
                    ),
                  ),
                  Text(
                    '\$${_totalCost.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.primaryButton,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Center(
              child: TextButton.icon(
                onPressed: () {},
                icon: Icon(
                  Icons.add,
                  color: AppColors.darkGreen,
                  size: screenWidth * 0.05,
                ),
                label: Text(
                  "ADD ADDITIONAL SERVICES",
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Bold',
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            ButtonAble(
              text: 'CONTINUE',
              onPressed: () {
                _selectedOption == null ? null : () {};
              },
            ),
            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }
}
