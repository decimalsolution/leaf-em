import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class Notifications extends StatelessWidget {
  const Notifications({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        actionsPadding:
            screenWidth > 600
                ? EdgeInsets.only(right: screenWidth * 0.05)
                : EdgeInsets.only(right: screenWidth * 0.02),
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        titleSpacing: -screenWidth * 0.02,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.mediumGreen,
            size: screenWidth * 0.04,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.mediumGreen,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Handle clear all action
            },
            child: Text(
              'Mark all as read',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.coral,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: screenHeight * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Text(
                'You have no notifications yet',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.darkGray,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
