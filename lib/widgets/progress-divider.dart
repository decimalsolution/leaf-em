import 'package:flutter/material.dart';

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
    final int totalSteps = userType == 'Plant Parent' ? 2 : 4;

    return SizedBox(
      width: double.infinity,
      height: 4.0,
      child: Row(
        children: List.generate(totalSteps, (index) {
          final bool isCompleted = index < currentStep;
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color:
                    isCompleted
                        ? (userType == 'Plant Parent'
                            ? Color(0xFFC45632)
                            : Color(0xFFC45632))
                        : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.0),
              ),
            ),
          );
        }),
      ),
    );
  }
}
