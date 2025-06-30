import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';

class EmptyStateSitter extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final String buttonText;
  final VoidCallback onButtonPressed;
  final String? buttonIconAsset;
  final String? infoText;
  final IconData? infoIcon;

  const EmptyStateSitter({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.buttonText,
    required this.onButtonPressed,
    this.buttonIconAsset,
    this.infoText,
    this.infoIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Background circle for visual appeal
              Container(
                width: screenWidth * 0.7,
                height: screenWidth * 0.7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.lightGreen.withOpacity(0.1),
                      AppColors.mediumGreen.withOpacity(0.05),
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: screenWidth * 0.5,
                    height: screenWidth * 0.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkGreen.withOpacity(0.1),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child:
                          imageAsset.endsWith('.svg')
                              ? SvgPicture.asset(
                                imageAsset,
                                width: screenWidth * 0.35,
                                height: screenWidth * 0.35,
                                fit: BoxFit.contain,
                              )
                              : Image.asset(
                                imageAsset,
                                width: screenWidth * 0.35,
                                height: screenWidth * 0.35,
                                fit: BoxFit.contain,
                              ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.04),
              // Main title
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  height: 1.2,
                ),
              ),
              SizedBox(height: screenHeight * 0.015),
              // Subtitle
              Container(
                constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit',
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.05),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    infoIcon ?? Icons.info_outline,
                    size: screenWidth * 0.04,
                    color: Colors.grey[500],
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    infoText!,
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit',
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
