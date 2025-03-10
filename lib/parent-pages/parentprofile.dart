import 'package:flutter/material.dart';
import 'package:leaf_em/parent-pages/address/manage-address.dart';
import 'package:leaf_em/parent-pages/contact-support/contact-support.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/about-LeafEm.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/parent-profile-info.dart';
import 'package:leaf_em/parent-pages/payment/payment-methods.dart';
import 'package:leaf_em/parent-pages/payment/view-payments.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/widgets/dialogue-box-delete-acc.dart';

class Parentprofile extends StatelessWidget {
  final String userType;
  const Parentprofile({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.green[900],
        title: Text(
          'My Account',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: screenHeight * 0.005,
        children: [
          _buildListTile(context, 'Profile', ParentProfileInfo()),
          _buildListTile(context, 'Manage Addresses', ManageAddress()),
          _buildListTile(context, 'Payment Methods', PaymentMethods()),
          _buildListTile(context, 'View Payments', ViewPayments()),
          _buildListTile(context, 'Contact Support', ContactSupport()),
          _buildListTile(context, "About Leaf'Em", AboutUsScreen()),
          _LogoutListTile(context, 'Logout', SignIn(userType: userType)),
          ListTile(
            title: Text(
              'Delete Account',
              style: TextStyle(
                fontSize: 18,
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DeleteAccountDialog()),
              );
            },
          ),
          SizedBox(height: screenHeight * 0.1),
          Text(
            'Version: 1.3.19',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context, String title, Widget screen) {
    return Column(
      children: [
        ListTile(
          title: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              color: Colors.black87,
              fontWeight: FontWeight.w400,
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

  // ignore: non_constant_identifier_names
  Widget _LogoutListTile(BuildContext context, String title, Widget screen) {
    return Column(
      children: [
        ListTile(
          title: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              color: Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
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
