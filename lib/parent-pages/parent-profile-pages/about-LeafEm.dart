import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/contact-support/FAQs.dart';
import 'package:leaf_em/parent-pages/contact-support/feedback.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/aboutus-screens/privacy-policy-screen.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/aboutus-screens/terms-conditions.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/aboutus-screens/our-story.dart';
import 'package:leaf_em/screens/terms-and-conditions.dart';

class AboutUsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -15,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
            size: screenWidth * 0.05,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "About Leaf'Em",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        elevation: 0,
      ),
      body: ListView(
        children: [
          _buildWebViewTile(
            context,
            'Our Story',
            'https://leafemapp.com/#story',
          ),
          _buildWebViewTile(
            context,
            'Terms & Conditions',
            'https://leafemapp.com/terms-conditions/',
          ),
          _buildWebViewTile(
            context,
            'Privacy Policy',
            'https://leafemapp.com/privacy-policy/',
          ),
          _buildListTile(context, 'Terms & Conditions', TermsConditions()),
          _buildListTile(context, 'Feedback Form', FeedbackScreen()),
          _buildListTile(context, 'FAQs', FAQsScreen()),
        ],
      ),
    );
  }

  Widget _buildWebViewTile(BuildContext context, String title, String url) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.only(
            left: screenWidth * 0.04,
            top: screenHeight * 0.005,
            bottom: screenHeight * 0.005,
            right: screenWidth * 0.04,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              color: Colors.black,
              fontFamily: 'Oufit-Bold',
            ),
          ),
          trailing: Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            Widget screen;
            if (title == 'Our Story') {
              screen = OurStory(title: title, url: url);
            } else if (title == 'Privacy Policy') {
              screen = PrivacyPolicyScreen(title: title, url: url);
            } else if (title == 'Terms & Conditions') {
              screen = TermsScreen(title: title, url: url);
            } else {
              screen = OurStory(title: title, url: url);
            }

            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => screen),
            );
          },
        ),
        Divider(height: 1, color: Colors.grey.shade300),
      ],
    );
  }

  Widget _buildListTile(BuildContext context, String title, Widget screen) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.only(
            left: screenWidth * 0.04,
            right: screenWidth * 0.04,
            top: screenHeight * 0.005,
            bottom: screenHeight * 0.005,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              color: Colors.black,
              fontFamily: 'Oufit-Bold',
            ),
          ),
          trailing: Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => screen),
            );
          },
        ),
        Divider(height: 1, color: Colors.grey.shade300),
      ],
    );
  }
}
