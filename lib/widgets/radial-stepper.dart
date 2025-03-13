import 'package:flutter/material.dart';

class RadialStepper extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final Color progressColor;
  final Color backgroundColor;
  final double size;
  final TextStyle textStyle;

  const RadialStepper({
    Key? key,
    required this.currentStep,
    required this.totalSteps,
    this.progressColor = const Color(0xFF76AF2A), // Green color from image
    this.backgroundColor = Colors.grey,
    this.size = 50.0,
    this.textStyle = const TextStyle(
      color: Colors.black,
      fontSize: 12,
      fontWeight: FontWeight.bold,
    ),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      child: Stack(
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 4.0,
              valueColor: AlwaysStoppedAnimation<Color>(
                backgroundColor.withOpacity(0.3),
              ),
              backgroundColor: Colors.transparent,
            ),
          ),
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: currentStep / totalSteps,
              strokeWidth: 4.0,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              backgroundColor: Colors.transparent,
            ),
          ),
          Center(child: Text('$currentStep of $totalSteps', style: textStyle)),
        ],
      ),
    );
  }
}
