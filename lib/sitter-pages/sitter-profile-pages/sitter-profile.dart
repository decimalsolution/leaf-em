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
            _buildListTile(
              context,
              'View Reviews',
              ViewEditReviews(isParent: false),
            ),
            _buildListTile(context, 'View Coupon Code', CouponCode()),
            _buildListTile(context, 'Connect Stripe', StripeAccount()),
            _buildListTile(context, 'Background Checkr', Backgroundcheck()),
            _buildListTile(
              context,
              'Dispute Status',
              DisputeStatus(userType: 'Sitter'),
            ),
            _buildListTile(context, 'Earnings', Wallet()),
            _buildListTile(context, 'Contact Support', ContactSupport()),
            _buildListTile(context, "About Leaf'Em", AboutUsScreen()),
            _buildLogoutListTile(context, 'Logout', const SignIn(userType: '')),
            _buildDeleteAccountListTile(context),
            SizedBox(height: screenHeight * 0.02),
            Center(
              child: const Text(
                'Version: 1.3.19',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ] else ...[
            _buildListTile(context, 'Profile', SitterProfileInfo()),
            _buildLogoutListTile(context, 'Logout', const SignIn(userType: '')),
            _buildDeleteAccountListTile(context),
            SizedBox(height: screenHeight * 0.02),
            Center(
              child: const Text(
                'Version: 1.3.19',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context, String title, Widget screen) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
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
        Divider(height: screenHeight * 0.01, color: Colors.grey.shade300),
      ],
    );
  }

  Widget _buildLogoutListTile(
    BuildContext context,
    String title,
    Widget screen,
  ) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      children: [
        ListTile(
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.coral,
              fontWeight: FontWeight.w600,
              fontFamily: 'Outfit',
            ),
          ),
          onTap: () {
            _showLogoutDialog(context);
          },
        ),
        Divider(height: screenHeight * 0.01, color: Colors.grey.shade300),
      ],
    );
  }

  Widget _buildDeleteAccountListTile(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      children: [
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
            _showDeleteDialog(context);
          },
        ),
        Divider(height: screenHeight * 0.01, color: Colors.grey.shade300),
      ],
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
              Image.asset(
                "assets/images/plants.png",
                height: screenHeight * 0.2,
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                "Logout",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.lightGreen,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              const Text(
                "Are you sure you want to logout?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: AppColors.darkGreen),
                    ),
                    child: const Text(
                      "No",
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
                  ElevatedButton(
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
                      backgroundColor: AppColors.primaryButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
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
              Image.asset(
                "assets/images/plants.png",
                height: screenHeight * 0.2,
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                "Delete Account",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.lightGreen,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              const Text(
                "Are you sure you want to delete your account?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: AppColors.darkGreen),
                    ),
                    child: const Text(
                      "No",
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showReasonDialog(context);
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
              Image.asset(
                "assets/images/plants.png",
                height: screenHeight * 0.2,
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                "Reason for Deletion",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.lightGreen,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                "If you'd like, please tell us why you're deleting your account. This is optional.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.gray),
              ),
              SizedBox(height: screenHeight * 0.02),
              TextField(
                controller: reasonController,
                maxLines: 3,
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 14,
                  fontFamily: 'Outfit',
                ),
                decoration: InputDecoration(
                  hintText: "Enter your reason",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    borderSide: BorderSide(color: AppColors.darkGreen),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    borderSide: BorderSide(color: AppColors.darkGreen),
                  ),
                  hintStyle: TextStyle(
                    color: AppColors.gray,
                    fontSize: 14,
                    fontFamily: 'Outfit',
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignIn(userType: ''),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Colors.green),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.01),
                      ),
                    ),
                    child: const Text(
                      "Skip",
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      // ignore: unused_local_variable
                      String reason = reasonController.text;
                      Navigator.pop(context);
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
                      "Submit",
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
}
