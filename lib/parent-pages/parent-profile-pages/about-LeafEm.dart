import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/contact-support/FAQs.dart';
import 'package:leaf_em/parent-pages/contact-support/feedback.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/aboutus-screens/privacy-policy-screen.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/aboutus-screens/terms-conditions.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/aboutus-screens/our-story.dart';
import 'package:leaf_em/widgets/profile_components.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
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
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            children: [
              SizedBox(height: screenHeight * 0.01),

              // Company Information Section
              ProfileComponents.buildSectionHeader('Company Information'),
              SizedBox(height: screenHeight * 0.01),
              _buildCompanyCard(context),
              SizedBox(height: screenHeight * 0.02),

              // Support & Feedback Section
              ProfileComponents.buildSectionHeader('Support & Feedback'),
              SizedBox(height: screenHeight * 0.01),
              _buildSupportCard(context),
              SizedBox(height: screenHeight * 0.03),

              // Version info
              ProfileComponents.buildVersionInfo(context),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyCard(BuildContext context) {
    return ProfileComponents.buildProfileCard(
      children: [
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Our Story',
          subtitle: 'Learn about our mission and vision',
          icon: Icons.auto_stories,
          iconColor: AppColors.lightGreen,
          screen: OurStory(
            title: 'Our Story',
            url: 'https://leafemapp.com/#story',
          ),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Terms & Conditions',
          subtitle: 'Read our terms of service',
          icon: Icons.description,
          iconColor: AppColors.mediumGreen,
          screen: TermsScreen(
            title: 'Terms & Conditions',
            url: 'https://leafemapp.com/terms-conditions/',
          ),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Privacy Policy',
          subtitle: 'Learn how we protect your data',
          icon: Icons.privacy_tip,
          iconColor: AppColors.turquoise,
          screen: PrivacyPolicyScreen(
            title: 'Privacy Policy',
            url: 'https://leafemapp.com/privacy-policy/',
          ),
        ),
      ],
    );
  }

  Widget _buildSupportCard(BuildContext context) {
    return ProfileComponents.buildProfileCard(
      children: [
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Feedback Form',
          subtitle: 'Share your thoughts with us',
          icon: Icons.feedback,
          iconColor: AppColors.primaryButton,
          screen: FeedbackScreen(),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'FAQs',
          subtitle: 'Find answers to common questions',
          icon: Icons.help,
          iconColor: AppColors.sage,
          screen: FAQsScreen(),
        ),
      ],
    );
  }
}
