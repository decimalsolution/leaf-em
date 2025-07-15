import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class ErrorStateWidget extends StatelessWidget {
  final String title;
  final String message;
  final String? errorDetails;
  final VoidCallback? onRetry;
  final String retryButtonText;

  const ErrorStateWidget({
    super.key,
    this.title = 'Oops! Something went wrong',
    this.message = 'We couldn\'t load the data right now.',
    this.errorDetails,
    this.onRetry,
    this.retryButtonText = 'Try Again',
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                Icons.error_outline,
                color: AppColors.coral,
                size: 48,
              ),
            ),
            SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.darkGreen,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Regular',
                color: AppColors.darkGray,
              ),
              textAlign: TextAlign.center,
            ),
            if (errorDetails != null) ...[
              SizedBox(height: 8),
              Text(
                errorDetails!,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.gray,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              SizedBox(height: 32),
              CustomButton(text: retryButtonText, onPressed: onRetry!),
            ],
          ],
        ),
      ),
    );
  }
}
