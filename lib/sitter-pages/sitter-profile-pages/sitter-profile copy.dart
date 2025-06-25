import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/dispute-status.dart';
import 'package:leaf_em/screens/view-reviews.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/stripe-account.dart';
import 'package:leaf_em/parent-pages/contact-support/contact-support.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/about-LeafEm.dart';
import 'package:leaf_em/screens/coupon-code.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/availability.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/backgroundcheck.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/servicearea.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/set-my-rate.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile-info.dart';
import 'package:leaf_em/sitter-pages/wallet.dart';

// ignore: must_be_immutable
class SitterProfile extends StatefulWidget {
  final String userType;
  bool isLimitedView;
  SitterProfile({
    super.key,
    required this.userType,
    this.isLimitedView = false,
  });

  @override
  State<SitterProfile> createState() => _SitterProfileState();
}

class _SitterProfileState extends State<SitterProfile> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        title: Text(
          'My Account',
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

              if (!widget.isLimitedView) ...[
                // Profile & Settings Section
                _buildSectionHeader('Profile & Settings'),
                SizedBox(height: screenHeight * 0.01),
                _buildProfileCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),

                // Business Settings Section
                _buildSectionHeader('Business Settings'),
                SizedBox(height: screenHeight * 0.01),
                _buildBusinessCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),

                // Financial Section
                _buildSectionHeader('Financial'),
                SizedBox(height: screenHeight * 0.01),
                _buildFinancialCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),

                // Support & Information Section
                _buildSectionHeader('Support & Information'),
                SizedBox(height: screenHeight * 0.01),
                _buildSupportCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),
              ] else ...[
                // Limited view - just profile
                _buildSectionHeader('Profile'),
                SizedBox(height: screenHeight * 0.01),
                _buildLimitedCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),
              ],

              // Account Actions Section
              _buildSectionHeader('Account Actions'),
              SizedBox(height: screenHeight * 0.01),
              _buildAccountCard(context, screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.03),

              // Version info
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.015,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.lightGreen.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.mediumGreen,
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Text(
                      'Version 1.3.19',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.mediumGreen,
                        fontFamily: 'Outfit-Medium',
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontFamily: 'Outfit-SemiBold',
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSimpleMenuTile(
            context,
            'Profile Information',
            'Edit your personal details',
            Icons.person,
            AppColors.lightGreen,
            SitterProfileInfo(),
          ),
          _buildDivider(),
          _buildSimpleMenuTile(
            context,
            'View Reviews',
            'See your ratings and feedback',
            Icons.star,
            AppColors.yellow,
            ViewEditReviews(isParent: false),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSimpleMenuTile(
            context,
            'Service Area',
            'Manage your service locations',
            Icons.location_on,
            AppColors.sage,
            ServiceArea(),
          ),
          _buildDivider(),
          _buildSimpleMenuTile(
            context,
            'Set My Rate',
            'Configure your pricing',
            Icons.attach_money,
            AppColors.mediumGreen,
            SetMyRate(),
          ),
          _buildDivider(),
          _buildSimpleMenuTile(
            context,
            'Availability',
            'Set your working hours',
            Icons.schedule,
            AppColors.turquoise,
            Availability(),
          ),
          _buildDivider(),
          _buildSimpleMenuTile(
            context,
            'Background Check',
            'Verify your credentials',
            Icons.verified_user,
            AppColors.navy,
            Backgroundcheck(),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSimpleMenuTile(
            context,
            'Connect Stripe',
            'Link your payment account',
            Icons.payment,
            AppColors.darkGreen,
            StripeAccount(),
          ),
          _buildDivider(),
          _buildSimpleMenuTile(
            context,
            'Earnings',
            'View your income and history',
            Icons.account_balance_wallet,
            AppColors.lightGreen,
            Wallet(),
          ),
          _buildDivider(),
          _buildSimpleMenuTile(
            context,
            'Dispute Status',
            'Check payment disputes',
            Icons.gavel,
            AppColors.coral,
            DisputeStatus(userType: 'Sitter'),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSimpleMenuTile(
            context,
            'View Coupon Code',
            'Check available discounts',
            Icons.local_offer,
            AppColors.primaryButton,
            CouponCode(),
          ),
          _buildDivider(),
          _buildSimpleMenuTile(
            context,
            'Contact Support',
            'Get help when you need it',
            Icons.support_agent,
            AppColors.turquoise,
            ContactSupport(),
          ),
          _buildDivider(),
          _buildSimpleMenuTile(
            context,
            "About Leaf'Em",
            'Learn more about our mission',
            Icons.info,
            AppColors.mediumGreen,
            AboutUsScreen(),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitedCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: _buildSimpleMenuTile(
        context,
        'Profile Information',
        'Edit your personal details',
        Icons.person,
        AppColors.lightGreen,
        SitterProfileInfo(),
      ),
    );
  }

  Widget _buildAccountCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildActionTile(
            context,
            'Logout',
            'Sign out of your account',
            Icons.exit_to_app,
            AppColors.coral,
            () => _showLogoutDialog(context),
          ),
          _buildDivider(),
          _buildActionTile(
            context,
            'Delete Account',
            'Permanently remove your account',
            Icons.delete,
            AppColors.coral,
            () => _showDeleteDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleMenuTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    Widget screen,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenWidth * 0.015,
      ),
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 20),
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
      trailing: Icon(Icons.arrow_forward_ios, color: AppColors.gray, size: 16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
    );
  }

  Widget _buildActionTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenWidth * 0.015,
      ),
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 20),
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

  Widget _buildDivider() {
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      height: 1,
      color: Colors.grey.shade100,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.exit_to_app, color: AppColors.coral, size: 48),
              SizedBox(height: screenHeight * 0.02),
              Text(
                "Logout",
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: screenHeight * 0.015),
              Text(
                "Are you sure you want to logout?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.gray,
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.gray,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignIn(userType: ''),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coral,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "Logout",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete, color: AppColors.coral, size: 48),
              SizedBox(height: screenHeight * 0.02),
              Text(
                "Delete Account",
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: screenHeight * 0.015),
              Text(
                "This action cannot be undone. All your data will be permanently deleted.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.gray,
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.gray,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showReasonDialog(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coral,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "Delete",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showReasonDialog(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.feedback, color: AppColors.lightGreen, size: 48),
              SizedBox(height: screenHeight * 0.02),
              Text(
                "Help Us Improve",
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: screenHeight * 0.015),
              Text(
                "Tell us why you're leaving (optional)",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.gray,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              TextField(
                controller: reasonController,
                maxLines: 3,
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 14,
                  fontFamily: 'Outfit-Regular',
                ),
                decoration: InputDecoration(
                  hintText: "Your feedback...",
                  hintStyle: TextStyle(
                    color: AppColors.gray,
                    fontSize: 14,
                    fontFamily: 'Outfit-Regular',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.lightGreen),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.darkGreen),
                  ),
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignIn(userType: ''),
                          ),
                        );
                      },
                      child: Text(
                        "Skip",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.gray,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Handle feedback submission
                        String reason = reasonController.text;
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignIn(userType: ''),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.lightGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "Submit",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
