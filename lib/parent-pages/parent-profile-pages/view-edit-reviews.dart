import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class ViewEditReviews extends StatelessWidget {
  const ViewEditReviews({super.key});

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
        title: const Text(
          'View/Edit Reviews',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Center(
        child: Text(
          'View/Edit Reviews Content Here',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
