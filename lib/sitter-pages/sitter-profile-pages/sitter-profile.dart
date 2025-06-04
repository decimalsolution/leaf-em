import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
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
    // final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'My Account',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        elevation: 0,
      ),
      body: ListView(
        children: [
          if (!widget.isLimitedView) ...[
            _buildListTile(context, 'Profile', SitterProfileInfo()),
            _buildListTile(context, 'Service Area', ServiceArea()),
            _buildListTile(context, 'Set My Rate', SetMyRate()),
            _buildListTile(context, 'Availability', Availability()),
            _buildListTile(context, 'View Coupon Code', CouponCode()),
            _buildListTile(context, 'Connect Stripe', StripeAccount()),
            _buildListTile(context, 'Background Checkr', Backgroundcheck()),
            _buildListTile(context, 'Earnings', Wallet()),
            _buildListTile(context, 'Contact Support', ContactSupport()),
            _buildListTile(context, 'About Leaf’Em', AboutUsScreen()),
            ListTile(
              title: Text(
                'Logout',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.coral,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit',
                ),
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return const SignIn(userType: '');
                    },
                  ),
                );
              },
            ),
            Divider(height: 1, color: Colors.grey.shade300),
            ListTile(
              title: Text(
                'Delete Account',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.coral,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit',
                ),
              ),
              onTap: () {
                _showdeleteDialog(context);
              },
            ),
          ] else ...[
            _buildListTile(context, 'Profile', SitterProfileInfo()),
            ListTile(
              title: Text(
                'Logout',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.coral,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit',
                ),
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return const SignIn(userType: '');
                    },
                  ),
                );
              },
            ),
            Divider(height: 1, color: Colors.grey.shade300),
            ListTile(
              title: Text(
                'Delete Account',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.coral,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit',
                ),
              ),
              onTap: () {
                _showdeleteDialog(context);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context, String title, Widget screen) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Column(
      children: [
        ListTile(
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black,
              fontWeight: FontWeight.w500,
              fontFamily: 'Outfit',
            ),
          ),
          trailing: Icon(Icons.arrow_forward_ios, size: screenWidth * 0.04),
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

void _showdeleteDialog(BuildContext context) {
  final screenWidth = MediaQuery.of(context).size.width;
  final screenHeight = MediaQuery.of(context).size.height;
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset("assets/images/plants.png", height: screenHeight * 0.2),
            SizedBox(height: screenHeight * 0.02),
            const Text(
              "Delete Account",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            const Text(
              "Are you sure you want to delete your account?",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.01),
                    ),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Colors.green),
                  ),
                  child: const Text(
                    "No",
                    style: TextStyle(color: Colors.green),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignIn(userType: ''),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.01),
                    ),
                  ),
                  child: const Text(
                    "Yes",
                    style: TextStyle(color: Colors.white),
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
