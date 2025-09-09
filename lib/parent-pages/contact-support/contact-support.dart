import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/contact-support/FAQs.dart';
import 'package:leaf_em/parent-pages/contact-support/feedback.dart';
import 'package:leaf_em/widgets/profile_components.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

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
          onTap: () => _launchEmailSupport(context),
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

  /// Launches email support with multiple fallback methods for Android compatibility
  Future<void> _launchEmailSupport(BuildContext context) async {
    const supportEmail = 'support@leafemapp.com';
    const subject = 'Support Request - LeafEm App';
    const body =
        'Hello LeafEm Support Team,\n\nI need help with:\n\n\n\nThank you!';

    // Try multiple methods to ensure Android compatibility
    bool emailLaunched = false;

    try {
      // Method 1: Try mailto URL with proper encoding
      final mailtoUri = Uri(
        scheme: 'mailto',
        path: supportEmail,
        query:
            'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
      );

      if (await canLaunchUrl(mailtoUri)) {
        await launchUrl(mailtoUri, mode: LaunchMode.externalApplication);
        emailLaunched = true;
      }
    } catch (e) {
      print('Mailto launch failed: $e');
    }

    // Method 1.5: Try with SENDTO intent for better Android compatibility
    if (!emailLaunched) {
      try {
        final sendToUri = Uri(
          scheme: 'mailto',
          path: supportEmail,
          query:
              'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
        );

        if (await canLaunchUrl(sendToUri)) {
          await launchUrl(sendToUri, mode: LaunchMode.externalApplication);
          emailLaunched = true;
        }
      } catch (e) {
        print('SENDTO launch failed: $e');
      }
    }

    // Method 2: Try with different launch mode if first method failed
    if (!emailLaunched) {
      try {
        final mailtoUri = Uri(
          scheme: 'mailto',
          path: supportEmail,
          query:
              'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
        );

        await launchUrl(mailtoUri, mode: LaunchMode.platformDefault);
        emailLaunched = true;
      } catch (e) {
        print('Platform default launch failed: $e');
      }
    }

    // Method 3: Try share functionality as fallback
    if (!emailLaunched) {
      try {
        await Share.share(
          'Subject: $subject\n\n$body\n\nSend to: $supportEmail',
          subject: subject,
        );
        emailLaunched = true;
      } catch (e) {
        print('Share fallback failed: $e');
      }
    }

    // Method 4: Show dialog with email details if all methods fail
    if (!emailLaunched) {
      _showEmailFallbackDialog(context, supportEmail, subject, body);
    }
  }

  /// Shows a dialog with email details when all launch methods fail
  void _showEmailFallbackDialog(
    BuildContext context,
    String email,
    String subject,
    String body,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.email, color: AppColors.darkGreen),
              SizedBox(width: 8),
              Text(
                'Email Support',
                style: TextStyle(
                  fontFamily: 'Unbounded-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Please copy the details below and send us an email:',
                style: TextStyle(
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.gray,
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.lightGreen),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'To: $email',
                      style: TextStyle(
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Subject: $subject',
                      style: TextStyle(
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Message:',
                      style: TextStyle(
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    Text(
                      body,
                      style: TextStyle(
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: TextStyle(
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.gray,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Clipboard.setData(
                  ClipboardData(text: 'To: $email\nSubject: $subject\n\n$body'),
                );
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check, color: Colors.white),
                        SizedBox(width: 8),
                        Text('Email details copied to clipboard'),
                      ],
                    ),
                    backgroundColor: AppColors.darkGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 3),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Copy Details',
                style: TextStyle(
                  fontFamily: 'Outfit-SemiBold',
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
