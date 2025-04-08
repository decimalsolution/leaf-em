import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile-info.dart';

class SitterProfile extends StatelessWidget {
  const SitterProfile({super.key});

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
          _buildListTile(context, 'Profile', SitterProfileInfo()),
          // _buildListTile(context, 'Service Areas', ServiceAreas()),
          // _buildListTile(context, 'Set My Rate', SetMyRatesScreen()),
          // _buildListTile(context, 'Bank Information', BankAccounts()),
          // _buildListTile(context, 'Background Checkr', BackGroundCheckr()),
          // _buildListTile(context, 'Earnings', EarningsScreen()),
          // _buildListTile(context, 'Contact Support', SitterContactSupport()),
          // _buildListTile(context, 'About Leaf’Em', AboutUs()),
          ListTile(
            title: Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {},
          ),
          Divider(height: 1, color: Colors.grey.shade300),
          ListTile(
            title: Text('Delete Account', style: TextStyle(color: Colors.red)),
            onTap: () {
              _showLogoutDialog(context);
            },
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
            style: TextStyle(fontSize: 16, color: Colors.black87),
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

void _showLogoutDialog(BuildContext context) {
  final size = MediaQuery.of(context).size;
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image.asset('assets/images/profile.png', height: size.height * 0.2),
            Image.asset("assets/plant.jpeg", height: size.height * 0.2),
            SizedBox(height: size.height * 0.02),
            const Text(
              "Delete Account",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: size.height * 0.02),
            const Text(
              "Are you sure you want to delete your account?",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: size.height * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(size.width * 0.01),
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
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //       builder: (context) => const SignIn()),
                    // );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(size.width * 0.01),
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
