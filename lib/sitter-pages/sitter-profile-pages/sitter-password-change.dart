import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/password-field.dart';
import 'package:leaf_em/utils/validators.dart';

class SitterChangePassword extends StatefulWidget {
  const SitterChangePassword({super.key});

  @override
  _SitterChangePasswordState createState() => _SitterChangePasswordState();
}

class _SitterChangePasswordState extends State<SitterChangePassword> {
  bool isExpanded = false;
  bool isChanging = false;

  TextEditingController oldPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  // Validation error states
  String? oldPasswordError;
  String? newPasswordError;
  String? confirmPasswordError;

  @override
  void initState() {
    super.initState();
    // Add listeners for real-time validation
    oldPasswordController.addListener(_validateOldPassword);
    newPasswordController.addListener(_validateNewPassword);
    confirmPasswordController.addListener(_validateConfirmPassword);
  }

  @override
  void dispose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateOldPassword() {
    setState(() {
      oldPasswordError = Validators.validatePassword(
        oldPasswordController.text,
      );
    });
  }

  void _validateNewPassword() {
    setState(() {
      newPasswordError = Validators.validateStrongPassword(
        newPasswordController.text,
      );
      // Check if new password is same as old password
      if (newPasswordController.text == oldPasswordController.text) {
        newPasswordError =
            'New password must be different from the current password';
      }
      // Also validate confirm password when new password changes
      _validateConfirmPassword();
    });
  }

  void _validateConfirmPassword() {
    setState(() {
      confirmPasswordError = Validators.validatePasswordMatch(
        newPasswordController.text,
        confirmPasswordController.text,
      );
    });
  }

  bool _isFormValid() {
    return oldPasswordError == null &&
        newPasswordError == null &&
        confirmPasswordError == null;
  }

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

  void saveChanges() {
    // Validate all fields before saving
    _validateOldPassword();
    _validateNewPassword();
    _validateConfirmPassword();

    if (_isFormValid()) {
      setState(() {
        isChanging = false;
        isExpanded = false;
      });
      // TODO: Implement actual save functionality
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
