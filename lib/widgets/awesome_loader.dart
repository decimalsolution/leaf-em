import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class AwesomeLoader extends StatelessWidget {
  final String message;
  final List<Color>? loadingColors;
  const AwesomeLoader({
    Key? key,
    this.message = 'Loading...',
    this.loadingColors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Center(
      child: Container(
        padding: EdgeInsets.all(screenHeight * 0.025),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Gradient circular progress container
            Container(
              width: screenHeight * 0.07,
              height: screenHeight * 0.07,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors:
                      loadingColors ??
                      [AppColors.lightGreen, AppColors.mediumGreen],
                ),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: EdgeInsets.all(screenHeight * 0.015),
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: screenHeight * 0.02,
                color:
                    loadingColors != null
                        ? loadingColors![0]
                        : AppColors.darkGreen,
                fontFamily: 'Outfit-SemiBold',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
