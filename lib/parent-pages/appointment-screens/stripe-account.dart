import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/confirmed-appointments.dart';

class StripeAccount extends StatelessWidget {
  const StripeAccount({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.02,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Bank Account',
          style: TextStyle(
            color: AppColors.cream,
            fontSize: 24,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: screenHeight * 0.03),
            Text(
              'Create/Connect Stripe Account',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              'Click the button below to create or connect your Stripe account.',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return ConfirmedAppointments();
                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: screenHeight * 0.015,
                    horizontal: screenWidth * 0.03,
                  ),
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.mediumGreen,
                  side: BorderSide(
                    color: AppColors.mediumGreen,
                    width: screenWidth * 0.003,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'CONNECT STRIPE ACCOUNT',
                  style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
