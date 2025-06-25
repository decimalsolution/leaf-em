import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/password-field.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/services/auth_service.dart';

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

  AuthService _authService = AuthService();
  bool isLoading = false;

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

  void saveChanges() async {
    // Validate all fields before saving
    _validateOldPassword();
    _validateNewPassword();
    _validateConfirmPassword();

    if (_isFormValid()) {
      setState(() {
        isLoading = true;
      });

      try {
        final oldPassword = oldPasswordController.text.trim();
        final newPassword = newPasswordController.text.trim();
        final confirmPassword = confirmPasswordController.text.trim();
        final result = await _authService.changePassword(
          oldPassword,
          newPassword,
          confirmPassword,
        );

        if (result['success'] == true) {
          if (mounted) {
            setState(() {
              isChanging = false;
              isExpanded = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  result['message'] ?? 'Password updated successfully',
                ),
                backgroundColor: AppColors.darkGreen,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'Failed to update password'),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('An error occurred: ${e.toString()}'),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.02,
        vertical: screenHeight * 0.01,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: AppColors.darkGreen.withOpacity(0.05),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lock_outline,
                  color: AppColors.darkGreen,
                  size: screenWidth * 0.06,
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: GestureDetector(
                    onTap: toggleExpand,
                    child: Text(
                      isChanging ? "Change Password" : "Password Setting",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                ),
                if (isExpanded && !isChanging)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: IconButton(
                        onPressed: startEditing,
                        icon: Icon(
                          Icons.edit_outlined,
                          color: AppColors.darkGreen,
                          size: screenWidth * 0.04,
                        ),
                        tooltip: 'Change Password',
                      ),
                    ),
                  ),
                if (!isExpanded)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          size: screenWidth * 0.04,
                          color: AppColors.darkGreen,
                        ),
                        onPressed: toggleExpand,
                        tooltip: 'Expand Password Settings',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isExpanded)
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                    isChanging
                        ? [
                          Container(
                            padding: EdgeInsets.all(screenWidth * 0.03),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.blue.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Colors.blue[700],
                                  size: 20,
                                ),
                                SizedBox(width: screenWidth * 0.02),
                                Expanded(
                                  child: Text(
                                    "Forget your password? Logout, and follow the 'forgot password' steps from the login screen.",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Regular',
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.025),
                          _buildPasswordField(
                            "Current Password *",
                            oldPasswordController,
                            oldPasswordError,
                            _validateOldPassword,
                            screenHeight,
                          ),
                          _buildPasswordField(
                            "New Password *",
                            newPasswordController,
                            newPasswordError,
                            _validateNewPassword,
                            screenHeight,
                          ),
                          _buildPasswordField(
                            "Confirm New Password *",
                            confirmPasswordController,
                            confirmPasswordError,
                            _validateConfirmPassword,
                            screenHeight,
                          ),
                        ]
                        : [buildReadOnlyField("Current Password", "••••••••")],
              ),
            ),
          if (isChanging)
            Container(
              padding: EdgeInsets.all(screenWidth * 0.04),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.05),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.darkGray),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextButton(
                      onPressed: isLoading ? null : cancelEditing,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.01,
                        ),
                      ),
                      child: Text(
                        "CANCEL",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          fontFamily: 'Outfit-Bold',
                          color:
                              isLoading
                                  ? AppColors.darkGray.withOpacity(0.5)
                                  : AppColors.darkGray,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.darkGreen, AppColors.mediumGreen],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextButton(
                      onPressed: isLoading ? null : saveChanges,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.01,
                        ),
                      ),
                      child:
                          isLoading
                              ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "SAVING...",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Bold',
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              )
                              : Text(
                                "SAVE CHANGES",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Bold',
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
    );
  }

  Widget _buildPasswordField(
    String label,
    TextEditingController controller,
    String? errorText,
    VoidCallback onChanged,
    double screenHeight,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        PasswordField(
          hintText: label.replaceAll(' *', ''),
          controller: controller,
          hasError: errorText != null,
          errorText: errorText,
          onChanged: (value) => onChanged(),
        ),
        SizedBox(height: screenHeight * 0.02),
      ],
    );
  }

  Widget buildReadOnlyField(String label, dynamic value) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Container(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.gray,
              fontFamily: 'Outfit-Medium',
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            value is String
                ? value.isEmpty
                    ? "No Data"
                    : value
                : value is List
                ? value.isEmpty
                    ? "No Data"
                    : value.join(', ')
                : value is DateTime
                ? "${value.day}/${value.month}/${value.year}"
                : "No Data",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              fontFamily: 'Outfit-Regular',
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
