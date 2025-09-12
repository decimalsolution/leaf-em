import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/auth_navigator.dart';
import 'package:leaf_em/app-colors.dart';

class BackgroundCheckDeclinedScreen extends StatefulWidget {
  const BackgroundCheckDeclinedScreen({super.key});

  @override
  State<BackgroundCheckDeclinedScreen> createState() =>
      _BackgroundCheckDeclinedScreenState();
}

class _BackgroundCheckDeclinedScreenState
    extends State<BackgroundCheckDeclinedScreen> {
  bool _isSwitchingRole = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: screenWidth * 0.25,
                height: screenWidth * 0.25,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cancel_outlined,
                  size: screenWidth * 0.12,
                  color: Colors.red,
                ),
              ),

              SizedBox(height: screenHeight * 0.04),

              // Title
              Text(
                'Background Check Declined',
                style: TextStyle(
                  fontSize: screenWidth * 0.06,
                  fontWeight: FontWeight.bold,
                  color: AppColors.neutralGray,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: screenHeight * 0.02),

              // Description
              Text(
                'We\'re sorry, but your background check did not come clean and we cannot onboard you as a plant sitter at this time.',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: AppColors.gray,
                  height: 1.5,
                  fontFamily: "Outfit-Medium",
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: screenHeight * 0.03),

              // Additional info
              Container(
                padding: EdgeInsets.all(screenWidth * 0.04),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.orange.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.orange,
                      size: screenWidth * 0.05,
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      'You can still use Leafem as a plant parent to find sitters for your plants!',
                      style: TextStyle(
                        fontSize: screenWidth * 0.035,
                        color: AppColors.gray,
                        height: 1.4,
                        fontFamily: "Outfit-Medium",
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              SizedBox(height: screenHeight * 0.05),

              // Switch to Plant Parent button
              SizedBox(
                width: double.infinity,
                height: screenHeight * 0.06,
                child: ElevatedButton(
                  onPressed: _isSwitchingRole ? null : _switchToPlantParent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child:
                      _isSwitchingRole
                          ? SizedBox(
                            width: screenWidth * 0.05,
                            height: screenWidth * 0.05,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                          : Text(
                            'Switch to Plant Parent',
                            style: TextStyle(
                              fontSize: screenWidth * 0.04,
                              fontWeight: FontWeight.w600,
                              fontFamily: "Outfit-Medium",
                            ),
                          ),
                ),
              ),

              SizedBox(height: screenHeight * 0.02),

              // Contact support button
              TextButton(
                onPressed: () {
                  // TODO: Implement contact support functionality
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Contact support feature coming soon'),
                      backgroundColor: AppColors.primaryButton,
                    ),
                  );
                },
                child: Text(
                  'Contact Support',
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                    color: AppColors.primaryButton,
                    fontWeight: FontWeight.w500,
                    fontFamily: "Outfit-Medium",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _switchToPlantParent() async {
    setState(() {
      _isSwitchingRole = true;
    });

    try {
      final authService = AuthService();
      final result = await authService.switchRole('plant_parent');

      if (result['success'] == true) {
        final data = result['data'];
        final accessToken = data['accessToken'] ?? data['access_token'];
        final refreshToken = data['refreshToken'] ?? data['refresh_token'];
        final userJson = data['user'] ?? data['userData'] ?? data;

        // Save new tokens
        await AuthStorage().saveTokens(
          accessToken,
          refreshToken,
          rememberMe: true,
        );

        // Update user in bloc
        if (mounted) {
          context.read<UserBloc>().add(SetUser(User.fromJson(userJson)));
        }

        // Navigate using checkAuthAndNavigate to handle the new role
        if (mounted) {
          await checkAuthAndNavigate(
            context,
            user: User.fromJson(userJson),
            loadFromStorage: false,
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to switch role'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error switching role: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSwitchingRole = false;
        });
      }
    }
  }
}
