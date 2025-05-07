import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class SitterCompletionScreen extends StatelessWidget {
  const SitterCompletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      extendBodyBehindAppBar: false,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Icon(
                  Icons.arrow_back_ios_new,
                  size: screenWidth * 0.045,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Image.asset('assets/images/plants.png', width: screenWidth * 0.6),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Hurray!',
                style: TextStyle(
                  fontSize: 24,
                  color: AppColors.lightGreen,
                  fontFamily: 'Unbounded-Medium',
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                'Your sitter has completed this appointment.',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.gray,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.02),
              Divider(
                color: Colors.grey.shade300,
                thickness: screenWidth * 0.005,
              ),
              SizedBox(height: screenHeight * 0.02),
              Container(
                width: screenWidth * 0.6,
                height: screenWidth * 0.6,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4.0,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  child: Image.asset(
                    'assets/images/profile.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              SizedBox(height: screenHeight * 0.02),
              Text(
                'Kirsten Michelle',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: screenWidth * 0.045,
                  ),
                  SizedBox(width: screenWidth * 0.01),
                  Text(
                    '(0)',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.gray,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                ],
              ),
              Spacer(),
              Divider(
                color: Colors.grey.shade300,
                thickness: screenWidth * 0.005,
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: screenWidth * 0.4,
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.1,
                          vertical: screenHeight * 0.013,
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
                        'LEAVE A TIP',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  SizedBox(
                    width: screenWidth * 0.4,
                    child: CustomButton(
                      text: 'LEAVE A REVIEW',
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}
