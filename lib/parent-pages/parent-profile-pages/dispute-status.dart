import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class DisputeStatus extends StatelessWidget {
  final String userType;
  const DisputeStatus({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    // final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -15,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.darkGreen,
        title: Text(
          userType == 'Plant Parent'
              ? 'Parent Dispute Status'
              : 'Sitter Dispute Status',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              userType == 'Plant Parent'
                  ? 'Your Dispute History'
                  : 'Disputes Against You',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Text(
                  userType == 'Plant Parent'
                      ? 'No active disputes found'
                      : 'No disputes have been filed against you',
                  style: const TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Regular',
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
