import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/contact-support/FAQs.dart';
import 'package:leaf_em/parent-pages/contact-support/feedback.dart';

class ContactSupport extends StatelessWidget {
  const ContactSupport({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        titleSpacing: -15,
        title: Text(
          "Contact Support",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        backgroundColor: Colors.green.shade900,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.038),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildSupportCard(
              icon: Icons.question_answer_outlined,
              context: context,
              title: "Leaf'Em FAQs",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FAQsScreen()),
                );
              },
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              "Still need us?",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Oufit-Medium',
                color: Colors.black,
              ),
            ),
            SizedBox(height: screenHeight * 0.005),
            buildSupportCard(
              icon: Icons.email,
              title: "Send Us an Email",
              onTap: () {},
              context: context,
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              "Have feedback on the app?",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Oufit-Medium',
              ),
            ),
            SizedBox(height: screenHeight * 0.005),
            buildSupportCard(
              icon: Icons.feedback_rounded,
              title: "Leave Feedback",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FeedbackScreen()),
                );
              },
              context: context,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSupportCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required BuildContext context,
  }) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: screenHeight * 0.015,
            horizontal: screenWidth * 0.03,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: AppColors.coral, size: 28),
                  ), // Icon
                  SizedBox(width: screenWidth * 0.04),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 22,
                      color: AppColors.coral,
                      fontFamily: 'Oufit-Medium',
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.arrow_outward_outlined,
                size: screenWidth * 0.06,
                color: Colors.black54,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
