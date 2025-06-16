import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/password-field.dart';
import 'package:leaf_em/services/auth_service.dart';

class ChangePasswordWidget extends StatefulWidget {
  const ChangePasswordWidget({super.key});

  @override
  _ChangePasswordWidgetState createState() => _ChangePasswordWidgetState();
}

class _ChangePasswordWidgetState extends State<ChangePasswordWidget> {
  bool isExpanded = false;
  bool isChanging = false;

  TextEditingController oldPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  String? oldPasswordError;
  String? newPasswordError;
  String? confirmPasswordError;

  void _validateOldPassword() {
    if (oldPasswordController.text.isEmpty) {
      setState(() {
        oldPasswordError = 'Old password is required';
      });
    }
  }

  void _validateNewPassword() {
    if (newPasswordController.text.isEmpty) {
      setState(() {
        newPasswordError = 'New password is required';
      });
    }
  }

  void _validateConfirmPassword() {
    if (confirmPasswordController.text.isEmpty) {
      setState(() {
        confirmPasswordError = 'Confirm password is required';
      });
    }
  }

  AuthService _authService = AuthService();
  bool isLoading = false;

  void toggleExpand() {
    setState(() {
      if (isChanging) return;
      isExpanded = !isExpanded;
    });
  }

  void startEditing() {
    setState(() {
      isChanging = true;
    });
  }

  void cancelEditing() {
    setState(() {
      isChanging = false;
      // Reset validation errors
      oldPasswordError = null;
      newPasswordError = null;
      confirmPasswordError = null;
      // Clear controllers
      oldPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
    });
  }

  void saveChanges() async {
    setState(() {
      isLoading = true;
    });
    final oldPassword = oldPasswordController.text.trim();
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();
    final result = await _authService.changePassword(
      oldPassword,
      newPassword,
      confirmPassword,
    );
    setState(() {
      isLoading = false;
    });
    if (result['success'] == true) {
      setState(() {
        isChanging = false;
        isExpanded = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Password updated successfully'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to update password'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.02),
      ),
      child: Column(
        children: [
          ListTile(
            title: GestureDetector(
              onTap: toggleExpand,
              child: Text(
                isChanging ? "Change Password" : "Password Setting",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            trailing:
                isExpanded && !isChanging
                    ? TextButton(
                      onPressed: startEditing,
                      child: Text(
                        "Change",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          fontFamily: 'Outfit-Light',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    )
                    : (!isExpanded
                        ? IconButton(
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            size: screenWidth * 0.05,
                          ),
                          onPressed: toggleExpand,
                        )
                        : null),
          ),
          if (isExpanded)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.03,
                vertical: screenHeight * 0,
              ),
              child: Column(
                children:
                    isChanging
                        ? [
                          Text(
                            "Forget your password? Logout, and follow the 'forgot password' steps from the login screen.",
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit',
                              color: AppColors.darkGray,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          PasswordField(
                            hintText: "Current Password*",
                            controller: oldPasswordController,
                            hasError: oldPasswordError != null,
                            errorText: oldPasswordError,
                            onChanged: (value) => _validateOldPassword(),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          PasswordField(
                            hintText: "New Password*",
                            controller: newPasswordController,
                            hasError: newPasswordError != null,
                            errorText: newPasswordError,
                            onChanged: (value) => _validateNewPassword(),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          PasswordField(
                            hintText: "Confirm New Password*",
                            controller: confirmPasswordController,
                            hasError: confirmPasswordError != null,
                            errorText: confirmPasswordError,
                            onChanged: (value) => _validateConfirmPassword(),
                          ),
                        ]
                        : [buildReadOnlyField("Current Password", "*********")],
              ),
            ),
          if (isChanging)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.01,
                vertical: screenHeight * 0.01,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: cancelEditing,
                    child: Text(
                      "CANCEL",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.darkGray,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: saveChanges,
                    child: Text(
                      "SAVE CHANGES",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-Light',
              color: Colors.black,
            ),
          ),
        ),
        SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-Light',
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}
