import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class ProgressDivider extends StatelessWidget {
  final int currentStep;
  final int? totalSteps;
  final String? userType;
  final Color? completedColor;
  final Color? incompleteColor;

  const ProgressDivider({
    super.key,
    required this.currentStep,
    this.totalSteps,
    this.userType,
    this.completedColor,
    this.incompleteColor,
  });

  @override
  Widget build(BuildContext context) {
    final int steps = totalSteps ?? (userType == 'Plant Parent' ? 2 : 5);

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: double.infinity,
      child: Row(
        children: List.generate(steps, (index) {
          final bool isCompleted = index < currentStep;
          return Expanded(
            child: Container(
              height: screenHeight * 0.003,
              margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
              decoration: BoxDecoration(
                color:
                    isCompleted
                        ? (completedColor ?? AppColors.primaryButton)
                        : (incompleteColor ?? Colors.grey.shade300),
                borderRadius: BorderRadius.circular(screenWidth * 0.01),
              ),
            ),
          );
        }),
      ),
    );
  }
}
