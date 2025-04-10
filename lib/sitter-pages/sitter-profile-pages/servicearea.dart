import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/add-service-area.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class ServiceArea extends StatefulWidget {
  const ServiceArea({super.key});

  @override
  State<ServiceArea> createState() => _ServiceAreaState();
}

class _ServiceAreaState extends State<ServiceArea> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.green[900],
        title: Text(
          'Bank Accounts',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/plants.png',
              height: screenHeight * 0.3,
              width: screenWidth * 0.8,
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              "You haven't added a bank \n account yet!",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.mediumGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: CustomButton(
                text: '+  ADD NEW SERVICE AREA',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => AddServiceArea()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
