import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book-appointment.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class InProgress extends StatefulWidget {
  const InProgress({super.key});

  @override
  State<InProgress> createState() => _InProgressState();
}

class _InProgressState extends State<InProgress> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'In Progress Appointment',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontFamily: 'Unbounded-Bold',
          color: AppColors.cream,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          Image.asset(
            'assets/images/plant.png',
            width: screenWidth * 0.9,
            height: screenHeight * 0.2,
          ),
          Text(
            "You don't have any \n appointments yet!",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.mediumGreen,
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
            child: CustomButton(
              text: 'FIND A SITTER',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return BookAppointmnet();
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
