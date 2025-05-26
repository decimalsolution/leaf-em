import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/aboutme-expanded.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-edit-profile.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-password-change.dart';

class SitterProfileInfo extends StatefulWidget {
  const SitterProfileInfo({super.key});

  @override
  _SitterProfileInfoState createState() => _SitterProfileInfoState();
}

class _SitterProfileInfoState extends State<SitterProfileInfo> {
  bool isProfileExpanded = false;
  bool isPasswordExpanded = false;

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -15,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.darkGreen,
        title: const Text(
          'Profile',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: screenHeight * 0.25,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/manageAccount.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  left: 15,
                  bottom: -35,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: screenWidth * 0.09,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person_outlined,
                          size: screenWidth * 0.13,
                          color: Colors.black,
                        ),
                      ),
                      Positioned(
                        bottom: 1,
                        right: 1,
                        child: GestureDetector(
                          onTap: () {},
                          child: CircleAvatar(
                            radius: screenWidth * 0.025,
                            backgroundColor: AppColors.coral,
                            child: Icon(
                              Icons.edit,
                              size: screenWidth * 0.03,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.05),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Text(
                "Name",
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Unbounded-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Text(
                "Email",
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.darkGray,
                  fontFamily: 'Outfit-Light',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.009),
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.03),
              child: Column(
                children: [
                  SitterEditProfile(),
                  SizedBox(height: screenHeight * 0.01),
                  SitterChangePassword(),
                  SizedBox(height: screenHeight * 0.01),
                  AboutMeExpanded(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
