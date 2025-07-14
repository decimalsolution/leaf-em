import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

// Modern Info Box
class ModernInfoBox extends StatelessWidget {
  final VoidCallback onClose;
  final double screenWidth;
  final double screenHeight;

  const ModernInfoBox({
    super.key,
    required this.onClose,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lightbulb_rounded,
                  color: AppColors.lightGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Tip',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-Bold',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.008),
                    Text(
                      "Select a saved address to use your entry instructions automatically. This helps your sitter access your property easily!",
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.darkGreen.withOpacity(0.8),
                        fontFamily: 'Outfit-Medium',
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              GestureDetector(
                onTap: onClose,
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.gray,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
