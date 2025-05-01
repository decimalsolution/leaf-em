import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class ProgressDivider extends StatelessWidget {
  final String userType;
  final int currentStep;

  const ProgressDivider({
    Key? key,
    required this.userType,
    required this.currentStep,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final int totalSteps = userType == 'Plant Parent' ? 2 : 5;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: List.generate(totalSteps, (index) {
          final bool isCompleted = index < currentStep;
          return Expanded(
            child: Container(
              height: screenHeight * 0.003,
              margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
              decoration: BoxDecoration(
                color:
                    isCompleted
                        ? (userType == 'Plant Parent'
                            ? AppColors.primaryButton
                            : AppColors.primaryButton)
                        : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(screenWidth * 0.01),
              ),
            ),
          );
        }),
      ),
    );
  }
}
