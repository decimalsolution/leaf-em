import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class DisputeLoadingState extends StatelessWidget {
  const DisputeLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.darkGreen),
          ),
          SizedBox(height: 16),
          Text(
            'Loading disputes...',
            style: TextStyle(
              fontFamily: 'Outfit-Medium',
              fontSize: 16,
              color: AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class DisputeErrorState extends StatelessWidget {
  final String? errorMessage;
  final VoidCallback onRetry;
  final double screenWidth;
  final double screenHeight;

  const DisputeErrorState({
    super.key,
    required this.errorMessage,
    required this.onRetry,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: screenHeight * 0.1),
            Container(
              width: screenWidth * 0.3,
              height: screenWidth * 0.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.coral.withOpacity(0.1),
              ),
              child: Icon(
                Icons.error_outline,
                size: screenWidth * 0.15,
                color: AppColors.coral,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              'Error Loading Disputes',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            Container(
              constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
              child: Text(
                errorMessage ?? 'An unknown error occurred',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.04),
            Container(
              width: double.infinity,
              height: 48,
              margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButton,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onRetry,
                child: Text(
                  'Retry',
                  style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DisputeEmptyState extends StatelessWidget {
  final bool isSitter;
  final double screenWidth;
  final double screenHeight;

  const DisputeEmptyState({
    super.key,
    required this.isSitter,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                isSitter ? 'Disputes Against You' : 'Your Dispute History',
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Beautiful circular background
                  Container(
                    width: screenWidth * 0.6,
                    height: screenWidth * 0.6,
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
                        width: screenWidth * 0.4,
                        height: screenWidth * 0.4,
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
                        child: Icon(
                          Icons.assignment_outlined,
                          size: screenWidth * 0.15,
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    isSitter ? 'No Disputes Filed' : 'No Disputes Found',
                    style: TextStyle(
                      fontSize: 26,
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  Container(
                    constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
                    child: Text(
                      isSitter
                          ? 'No parents have filed disputes against your services. Keep up the great work!'
                          : 'You haven\'t submitted any disputes yet. If you encounter any issues with your appointments, you can file a dispute here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit',
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
