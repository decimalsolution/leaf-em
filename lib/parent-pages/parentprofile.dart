import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/address/manage-address.dart';
import 'package:leaf_em/parent-pages/contact-support/contact-support.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/about-LeafEm.dart';
import 'package:leaf_em/screens/coupon-code.dart';
import 'package:leaf_em/screens/delete_account_screen.dart';
import 'package:leaf_em/screens/dispute-status.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/parent-profile-info.dart';
import 'package:leaf_em/screens/view-reviews.dart';
import 'package:leaf_em/parent-pages/payment/payment-methods.dart';
import 'package:leaf_em/parent-pages/payment/view-payments.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/widgets/profile_components.dart';

class Parentprofile extends StatefulWidget {
  final bool isLimitedView;
  final bool allowBackNavigation;
  const Parentprofile({
    super.key,
    this.isLimitedView = false,
    this.allowBackNavigation = false,
  });

  @override
  _ParentprofileState createState() => _ParentprofileState();
}

class _ParentprofileState extends State<Parentprofile> {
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
        leading:
            widget.allowBackNavigation
                ? IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios,
                    size: screenWidth * 0.05,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                )
                : null,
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
                // Profile & Reviews Section
                ProfileComponents.buildSectionHeader('Profile & Reviews'),
                SizedBox(height: screenHeight * 0.01),
                _buildProfileCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),

                // Home & Location Section
                ProfileComponents.buildSectionHeader('Home & Location'),
                SizedBox(height: screenHeight * 0.01),
                _buildLocationCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),

                // Payment & Financial Section
                ProfileComponents.buildSectionHeader('Payment & Financial'),
                SizedBox(height: screenHeight * 0.01),
                _buildPaymentCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),

                // Support & Information Section
                ProfileComponents.buildSectionHeader('Support & Information'),
                SizedBox(height: screenHeight * 0.01),
                _buildSupportCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),
              ] else ...[
                // Limited view - just profile
                ProfileComponents.buildSectionHeader('Profile'),
                SizedBox(height: screenHeight * 0.01),
                _buildLimitedCard(context, screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),
              ],

              // Account Actions Section
              ProfileComponents.buildSectionHeader('Account Actions'),
              SizedBox(height: screenHeight * 0.01),
              _buildAccountCard(context, screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.03),

              // Version info
              ProfileComponents.buildVersionInfo(context),
              SizedBox(height: screenHeight * 0.01),
              ProfileComponents.buildCreditInfo(context),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return ProfileComponents.buildProfileCard(
      children: [
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Profile Information',
          subtitle: 'Edit your personal details',
          icon: Icons.person,
          iconColor: AppColors.lightGreen,
          screen: const ParentProfileInfo(),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Reviews & Ratings',
          subtitle: 'See your ratings and feedback',
          icon: Icons.star,
          iconColor: AppColors.yellow,
          screen: ViewEditReviews(isParent: true),
        ),
      ],
    );
  }

  Widget _buildLocationCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return ProfileComponents.buildProfileCard(
      children: [
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Manage Addresses',
          subtitle: 'Edit your home and service locations',
          icon: Icons.location_on,
          iconColor: AppColors.sage,
          screen: ManageAddress(),
        ),
      ],
    );
  }

  Widget _buildPaymentCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return ProfileComponents.buildProfileCard(
      children: [
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Payment Methods',
          subtitle: 'Manage your payment cards',
          icon: Icons.payment,
          iconColor: AppColors.darkGreen,
          screen: PaymentMethods(),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'View Payments',
          subtitle: 'Check your payment history',
          icon: Icons.account_balance_wallet,
          iconColor: AppColors.lightGreen,
          screen: ViewPayments(),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Dispute Status',
          subtitle: 'Check payment disputes',
          icon: Icons.gavel,
          iconColor: AppColors.coral,
          screen: DisputeStatus(),
        ),
      ],
    );
  }

  Widget _buildSupportCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return ProfileComponents.buildProfileCard(
      children: [
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'View Coupon Code',
          subtitle: 'Check available discounts',
          icon: Icons.local_offer,
          iconColor: AppColors.primaryButton,
          screen: const CouponCode(),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Contact Support',
          subtitle: 'Get help when you need it',
          icon: Icons.support_agent,
          iconColor: AppColors.turquoise,
          screen: ContactSupport(),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildMenuTile(
          context: context,
          title: "About Leaf'Em",
          subtitle: 'Learn more about our mission',
          icon: Icons.info,
          iconColor: AppColors.mediumGreen,
          screen: AboutUsScreen(),
        ),
      ],
    );
  }

  Widget _buildLimitedCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return ProfileComponents.buildProfileCard(
      children: [
        ProfileComponents.buildMenuTile(
          context: context,
          title: 'Profile Information',
          subtitle: 'Edit your personal details',
          icon: Icons.person,
          iconColor: AppColors.lightGreen,
          screen: const ParentProfileInfo(),
        ),
      ],
    );
  }

  Widget _buildAccountCard(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return ProfileComponents.buildProfileCard(
      children: [
        ProfileComponents.buildActionTile(
          context: context,
          title: 'Logout',
          subtitle: 'Sign out of your account',
          icon: Icons.exit_to_app,
          iconColor: AppColors.coral,
          onTap:
              () => ProfileComponents.showLogoutDialog(
                context: context,
                isParent: true,
              ),
        ),
        ProfileComponents.buildDivider(context),
        ProfileComponents.buildActionTile(
          context: context,
          title: 'Delete Account',
          subtitle: 'Permanently remove your account',
          icon: Icons.delete,
          iconColor: AppColors.coral,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const DeleteAccountScreen(isParent: true),
              ),
            );
          },
        ),
      ],
    );
  }
}
