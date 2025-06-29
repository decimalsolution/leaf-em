import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/contact-support/FAQs.dart';
import 'package:leaf_em/parent-pages/contact-support/feedback.dart';
import 'package:leaf_em/widgets/profile_components.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactSupport extends StatefulWidget {
  const ContactSupport({super.key});

  @override
  State<ContactSupport> createState() => _ContactSupportState();
}

class _ContactSupportState extends State<ContactSupport> {
  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Contact Support',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            children: [
              SizedBox(height: screenHeight * 0.01),

              // Welcome Header Card
              _buildWelcomeCard(context, screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.02),

              // Quick Help Section
              ProfileComponents.buildSectionHeader('Quick Help'),
              SizedBox(height: screenHeight * 0.01),
              _buildQuickHelpCard(context),
              SizedBox(height: screenHeight * 0.02),

              // Direct Contact Section
              ProfileComponents.buildSectionHeader('Need More Help?'),
              SizedBox(height: screenHeight * 0.01),
              _buildContactCard(context),
              SizedBox(height: screenHeight * 0.02),

              // Feedback Section
              ProfileComponents.buildSectionHeader('Share Your Experience'),
              SizedBox(height: screenHeight * 0.01),
              _buildFeedbackCard(context),
              SizedBox(height: screenHeight * 0.03),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkGreen, AppColors.mediumGreen],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(Icons.support_agent, size: 40, color: Colors.white),
          ),
          SizedBox(height: screenHeight * 0.02),
          Text(
            'How can we help you?',
            style: TextStyle(
              fontSize: 22,
              fontFamily: 'Unbounded-Bold',
              color: Colors.white,
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            'We\'re here to support you every step of the way',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickHelpCard(BuildContext context) {
    return ProfileComponents.buildProfileCard(
      children: [
        _buildEnhancedMenuTile(
          context: context,
          title: 'Leaf\'Em FAQs',
          subtitle: 'Find answers to common questions',
          icon: Icons.quiz_outlined,
          iconColor: AppColors.lightGreen,
          gradientColors: [
            AppColors.lightGreen.withOpacity(0.1),
            AppColors.sage.withOpacity(0.1),
          ],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FAQsScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildContactCard(BuildContext context) {
    return ProfileComponents.buildProfileCard(
      children: [
        _buildEnhancedActionTile(
          context: context,
          title: 'Send Us an Email',
          subtitle: 'Get personalized support via email',
          icon: Icons.email_outlined,
          iconColor: AppColors.sage,
          gradientColors: [
            AppColors.sage.withOpacity(0.1),
            AppColors.mediumGreen.withOpacity(0.1),
          ],
          onTap: () async {
            const supportEmail = 'support@leafemapp.com';
            final mailto =
                'mailto:$supportEmail?subject=Support%20Request%20-%20LeafEm%20App';

            try {
              if (await canLaunchUrl(Uri.parse(mailto))) {
                await launchUrl(Uri.parse(mailto));
              } else {
                // Fallback: Show snackbar with email address if can't launch
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.email, color: Colors.white),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text('Please email us at: $supportEmail'),
                        ),
                      ],
                    ),
                    backgroundColor: AppColors.darkGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 5),
                  ),
                );
              }
            } catch (e) {
              // Error handling: Show email address in snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.email, color: Colors.white),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text('Please email us at: $supportEmail'),
                      ),
                    ],
                  ),
                  backgroundColor: AppColors.darkGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 5),
                ),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildFeedbackCard(BuildContext context) {
    return ProfileComponents.buildProfileCard(
      children: [
        _buildEnhancedMenuTile(
          context: context,
          title: 'Leave Feedback',
          subtitle: 'Help us improve the app',
          icon: Icons.rate_review_outlined,
          iconColor: AppColors.yellow,
          gradientColors: [
            AppColors.yellow.withOpacity(0.1),
            Colors.orange.withOpacity(0.1),
          ],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FeedbackScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEnhancedMenuTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenWidth * 0.02,
      ),
      leading: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontFamily: 'Outfit-SemiBold',
          color: AppColors.darkGreen,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 13,
          fontFamily: 'Outfit-Regular',
          color: AppColors.gray,
        ),
      ),
      trailing: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.arrow_forward_ios, color: AppColors.gray, size: 16),
      ),
      onTap: onTap,
    );
  }

  Widget _buildEnhancedActionTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenWidth * 0.02,
      ),
      leading: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontFamily: 'Outfit-SemiBold',
          color: iconColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 13,
          fontFamily: 'Outfit-Regular',
          color: AppColors.gray,
        ),
      ),
      onTap: onTap,
    );
  }
}
