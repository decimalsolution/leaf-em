import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class SubmitParentReview extends StatelessWidget {
  const SubmitParentReview({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/appointmentPopup.png',
            width: screenWidth * 0.3,
            height: screenHeight * 0.2,
          ),
          Text(
            'Your Review Has Been Added \n Successfully!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mediumGreen, fontSize: 18),
          ),
          SizedBox(height: screenHeight * 0.02),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) =>
                          MainScreen(userType: 'sitter', initialIndex: 0),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryButton,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'CONTINUE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'Outfit-Bold',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
