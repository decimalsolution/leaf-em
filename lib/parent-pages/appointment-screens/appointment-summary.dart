import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppointmentSummary extends StatelessWidget {
  const AppointmentSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.mediumGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Summary",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.03,
          vertical: screenHeight * 0.02,
        ),
        child: Column(
          children: [
            Card(
              elevation: 2,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
              ),
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.03),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Potted',
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'Unbounded-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('1-5 Plants', style: TextStyle(fontSize: 16)),
                        Text('\$10.00', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      'Beds & Garden',
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'Unbounded-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('1-100 Sq.ft.', style: TextStyle(fontSize: 16)),
                        Text('\$10.00', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    Divider(height: screenHeight * 0.03),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal', style: TextStyle(fontSize: 16)),
                        Text('\$20.00', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Platform Service Fee',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text('\$2.00', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    Divider(height: screenHeight * 0.03),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TOTAL',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$22.00',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.03),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/coupon.svg',
                    height: screenHeight * 0.03,
                    color: AppColors.darkGreen,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    'Apply Coupon Code',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.mediumGreen,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            CustomTextInput(
              placeholder: 'Enter Coupon Code',
              maxLines: 1,
              keyboardType: TextInputType.text,
            ),
            Spacer(),
            CustomButton(
              text: 'SEND YOUR REQUEST',
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            MainScreen(userType: 'parent', initialIndex: 1),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
