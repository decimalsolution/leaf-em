import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class AppointmentHeader extends StatelessWidget {
  final String title;
  final int currentStep;
  final int totalSteps;
  final double screenHeight;
  final IconData? icon;
  final VoidCallback? onBackPressed;

  const AppointmentHeader({
    super.key,
    required this.title,
    required this.currentStep,
    required this.totalSteps,
    required this.screenHeight,
    this.icon,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.04),
      margin: EdgeInsets.only(bottom: screenHeight * 0.01),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Row(
            children: [
              if (onBackPressed != null)
                GestureDetector(
                  onTap: onBackPressed,
                  child: Icon(
                    Icons.chevron_left,
                    color: AppColors.darkGreen,
                    size: 24,
                  ),
                ),
              if (onBackPressed != null) SizedBox(width: 12),
              if (icon != null)
                Icon(icon!, color: AppColors.darkGreen, size: 18),
              if (icon != null) SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.darkGreen,
                    fontFamily: 'Unbounded-Bold',
                  ),
                ),
              ),
              Text(
                '$currentStep/$totalSteps',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ProgressDivider(currentStep: currentStep, totalSteps: totalSteps),
        ],
      ),
    );
  }
}
