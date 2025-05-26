import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class Backgroundcheck extends StatefulWidget {
  const Backgroundcheck({super.key});

  @override
  State<Backgroundcheck> createState() => _BackgroundcheckState();
}

class _BackgroundcheckState extends State<Backgroundcheck> {
  bool isbackgroundCheckCompleted = false;

  @override
  Widget build(BuildContext context) {
    final screenWidhth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        automaticallyImplyLeading: false,
        titleSpacing: -5,
        title: const Text(
          'Background Checkr',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidhth * 0.05),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: screenHeight * 0.25,
              width: screenWidhth * 0.5,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/plants.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              isbackgroundCheckCompleted
                  ? 'Background check completed!'
                  : 'Complete your background check!',
              style: TextStyle(
                color: AppColors.mediumGreen,
                fontSize: 24,
                fontFamily: 'Unbounded-Bold',
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              isbackgroundCheckCompleted
                  ? 'Your Background Check has been approved successfully. Thank you for your cooperation and trust. You are now eligible to take appointments.'
                  : 'For everyone’s peace of mind, all sitters need to complete a background check. You won’t be able to start accepting appointments until this is completed and cleared. Thanks for doing your part to keep our community safe!',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontFamily: 'Outfit-Medium',
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.03),
            isbackgroundCheckCompleted
                ? SizedBox()
                : CustomButton(text: 'RUN BACKGROUND CHECK', onPressed: () {}),
          ],
        ),
      ),
    );
  }
}
