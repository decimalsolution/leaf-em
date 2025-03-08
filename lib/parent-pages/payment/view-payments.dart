import 'package:flutter/material.dart';

class ViewPayments extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.green[900],
        title: const Text(
          'View Payments',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: "Search by date",
                prefixIcon: Icon(Icons.search),
                suffixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
            Center(
              child: Image.asset(
                'assets/images/plant.png',
                width: screenWidth * 0.5,
                height: screenHeight * 0.3,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 20), // Space between image and text
            // Centered Text
            Center(
              child: Text(
                "You haven't made any \n payments yet",
                style: TextStyle(
                  fontSize: 32,
                  color: Colors.green[500],
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
