import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/services/logout_service.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ProfileComponents {
  static String? _appVersion;

  static Future<String> _getAppVersion() async {
    if (_appVersion != null) return _appVersion!;

    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      _appVersion = packageInfo.version;
      print('App Version: $_appVersion');
      return _appVersion!;
    } catch (e) {
      // Fallback to a default version if reading fails
      _appVersion = '1.0.0';
      return _appVersion!;
    }
  }

  static Widget buildSectionHeader(String title) {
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

  static Widget buildProfileCard({required List<Widget> children}) {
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
      child: Column(children: children),
    );
  }

  static Widget buildMenuTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Widget screen,
  }) {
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

  static Widget buildActionTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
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

  static Widget buildDivider(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      height: 1,
      color: Colors.grey.shade100,
    );
  }

  static Widget buildVersionInfo(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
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
      child: FutureBuilder<String>(
        future: _getAppVersion(),
        builder: (context, snapshot) {
          String version = snapshot.data ?? '1.0.0';
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, size: 16, color: AppColors.mediumGreen),
              SizedBox(width: screenWidth * 0.02),
              Text(
                'Version $version',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.mediumGreen,
                  fontFamily: 'Outfit-Medium',
                  letterSpacing: 0.5,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static Widget buildCreditInfo(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.012,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Designed & developed with',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit-Regular',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(width: screenWidth * 0.01),
          Icon(Icons.favorite, color: AppColors.coral, size: 14),
          SizedBox(width: screenWidth * 0.01),
          Text(
            'Decimal Solution',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.mediumGreen,
            ),
          ),
        ],
      ),
    );
  }

  static void showLogoutDialog({
    required BuildContext context,
    bool isParent = false,
  }) {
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
                      onPressed: () async {
                        Navigator.pop(context);
                        // Show loader dialog
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder:
                              (context) => Dialog(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 32.0,
                                    horizontal: 24.0,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.coral,
                                            ),
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Logging out...',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontFamily: 'Outfit-Medium',
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        );
                        // Use comprehensive logout service
                        await LogoutService.logout(context, isParent: isParent);
                        // Loader will be dismissed by navigation in LogoutService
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

  static void showDeleteDialog({
    required BuildContext context,
    bool isParent = false,
  }) {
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
                        _showReasonDialog(context, isParent: isParent);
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

  static void _showReasonDialog(BuildContext context, {bool isParent = false}) {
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
