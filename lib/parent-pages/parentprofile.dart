import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/address/manage-address.dart';
import 'package:leaf_em/parent-pages/contact-support/contact-support.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/about-LeafEm.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/coupon-code.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/dispute-status.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/parent-profile-info.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/view-edit-reviews.dart';
import 'package:leaf_em/parent-pages/payment/payment-methods.dart';
import 'package:leaf_em/parent-pages/payment/view-payments.dart';
import 'package:leaf_em/screens/sign-in.dart';

class Parentprofile extends StatefulWidget {
  final String userType;
  final bool isLimitedView;
  const Parentprofile({
    super.key,
    required this.userType,
    this.isLimitedView = false,
  });

  @override
  _ParentprofileState createState() => _ParentprofileState();
}

class _ParentprofileState extends State<Parentprofile> {
  // bool _isOnline = true;

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        title: const Text(
          'My Account',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // ListTile(
            //   title: Text(
            //     'Profile Status: ${_isOnline ? "Online" : "Offline"}',
            //     style: const TextStyle(
            //       fontSize: 16,
            //       color: Colors.black,
            //       fontWeight: FontWeight.w500,
            //       fontFamily: 'Outfit',
            //     ),
            //   ),
            //   trailing: Switch(
            //     value: _isOnline,
            //     activeColor: AppColors.lightGreen,
            //     inactiveTrackColor: Colors.grey[300],
            //     onChanged: (value) {
            //       setState(() {
            //         _isOnline = value;
            //       });
            //     },
            //   ),
            // ),
            // Divider(height: screenHeight * 0.01, color: Colors.grey.shade300),
            if (!widget.isLimitedView) ...[
              _buildListTile(context, 'Profile', const ParentProfileInfo()),
              _buildListTile(context, 'Manage Addresses', ManageAddress()),
              _buildListTile(context, 'View Coupon Code', const CouponCode()),
              _buildListTile(context, 'Payment Methods', PaymentMethods()),
              _buildListTile(context, 'View Payments', ViewPayments()),
              _buildListTile(context, 'Dispute Status', const DisputeStatus()),
              _buildListTile(
                context,
                'Reviews & Raitng',
                const ViewEditReviews(),
              ),
              _buildListTile(context, 'Contact Support', ContactSupport()),
              _buildListTile(context, "About Leaf'Em", AboutUsScreen()),
              _buildLogoutListTile(
                context,
                'Logout',
                const SignIn(userType: ''),
              ),
              _buildDeleteAccountListTile(context),
              SizedBox(height: screenHeight * 0.02),
              const Text(
                'Version: 1.3.19',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                  fontFamily: 'Outfit',
                ),
              ),
            ] else ...[
              // Limited view
              _buildListTile(context, 'Profile', const ParentProfileInfo()),
              _buildLogoutListTile(
                context,
                'Logout',
                const SignIn(userType: ''),
              ),
              _buildDeleteAccountListTile(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, String title, Widget screen) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Column(
      children: [
        ListTile(
          title: Text(
            title,
            style: const TextStyle(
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
    final double screenHeight = MediaQuery.of(context).size.height;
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
    final double screenHeight = MediaQuery.of(context).size.height;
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
    final TextEditingController _reasonController = TextEditingController();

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
                controller: _reasonController,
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
                      String reason = _reasonController.text;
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
