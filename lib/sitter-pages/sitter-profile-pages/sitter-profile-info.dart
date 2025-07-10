import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/file_service.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/aboutme-expanded.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-edit-profile.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-password-change.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/image_source_bottom_sheet.dart';

class SitterProfileInfo extends StatefulWidget {
  const SitterProfileInfo({super.key});

  @override
  _SitterProfileInfoState createState() => _SitterProfileInfoState();
}

class _SitterProfileInfoState extends State<SitterProfileInfo> {
  bool isOnline = true;
  bool isProfileExpanded = false;
  bool isPasswordExpanded = false;
  bool isUpdatingAvailability = false;
  File? _coverImage;
  File? _profileImage;
  String _currentEditingTarget = '';
  late User user;
  final FileService _fileService = FileService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    final state = context.read<UserBloc>().state;
    if (state is UserLoaded && state.user.email != null) {
      user = state.user;
      // Initialize isOnline from user's isOnline field
      isOnline = state.user.isOnline ?? true;
    }
  }

  void _showImageSourceActionSheet(String target) {
    _currentEditingTarget = target;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (context) => ImageSourceBottomSheet(
            onImageSelected: (imageFile) => _handleImageSelected(imageFile),
            enableCropping: true,
            cropTitle:
                target == 'cover' ? 'Crop Cover Photo' : 'Crop Profile Picture',
            aspectRatio:
                target == 'profile'
                    ? CropAspectRatio(
                      ratioX: 1,
                      ratioY: 1,
                    ) // Square for profile
                    : CropAspectRatio(ratioX: 16, ratioY: 9), // 16:9 for cover
          ),
    );
  }

  Future<void> _handleImageSelected(File imageFile) async {
    setState(() {
      if (_currentEditingTarget == 'cover') {
        _coverImage = imageFile;
      } else if (_currentEditingTarget == 'profile') {
        _profileImage = imageFile;
      }
    });

    if (_currentEditingTarget == 'profile') {
      final uploadResult = await _fileService.uploadFiles([imageFile]);
      if (uploadResult['success'] == true &&
          uploadResult['data'] != null &&
          uploadResult['data'] is List &&
          uploadResult['data'].isNotEmpty) {
        final String fileId =
            uploadResult['data'][0]['_id'] ??
            uploadResult['data'][0]['id'] ??
            '';

        if (fileId.isNotEmpty) {
          final updateResult = await _authService.updateProfile({
            'profile_image_id': fileId,
          });
          if (updateResult['success'] == true && updateResult['data'] != null) {
            final updatedUser = User.fromJson(updateResult['data']);
            if (mounted) {
              context.read<UserBloc>().add(SetUser(updatedUser));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Profile picture updated successfully'),
                  backgroundColor: AppColors.primaryButton,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    updateResult['message'] ??
                        'Failed to update profile with new image',
                  ),
                  backgroundColor: AppColors.coral,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            }
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to get uploaded image id'),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                uploadResult['message'] ?? 'Failed to upload image',
              ),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      }
    } else if (_currentEditingTarget == 'cover') {
      final uploadResult = await _fileService.uploadFiles([imageFile]);
      if (uploadResult['success'] == true &&
          uploadResult['data'] != null &&
          uploadResult['data'] is List &&
          uploadResult['data'].isNotEmpty) {
        final String fileId =
            uploadResult['data'][0]['_id'] ??
            uploadResult['data'][0]['id'] ??
            '';

        if (fileId.isNotEmpty) {
          final updateResult = await _authService.updateProfile({
            'background_image_id': fileId,
          });
          if (updateResult['success'] == true && updateResult['data'] != null) {
            final updatedUser = User.fromJson(updateResult['data']);
            if (mounted) {
              context.read<UserBloc>().add(SetUser(updatedUser));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Cover photo updated successfully'),
                  backgroundColor: AppColors.primaryButton,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    updateResult['message'] ??
                        'Failed to update profile with new cover photo',
                  ),
                  backgroundColor: AppColors.coral,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            }
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to get uploaded cover photo id'),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                uploadResult['message'] ?? 'Failed to upload cover photo',
              ),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _updateAvailabilityStatus(bool isActive) async {
    setState(() {
      isUpdatingAvailability = true;
    });

    try {
      final updateResult = await _authService.updateProfile({
        'is_online': isActive,
      });

      if (updateResult['success'] == true && updateResult['data'] != null) {
        final updatedUser = User.fromJson(updateResult['data']);
        if (mounted) {
          // Update the user in the bloc
          context.read<UserBloc>().add(SetUser(updatedUser));

          setState(() {
            isOnline = isActive;
            user = updatedUser;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isActive
                    ? 'You are now available for bookings'
                    : 'You are now unavailable for bookings',
              ),
              backgroundColor: AppColors.primaryButton,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      } else {
        // Revert the switch if update failed
        if (mounted) {
          setState(() {
            isOnline = !isActive;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                updateResult['message'] ??
                    'Failed to update availability status',
              ),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      }
    } catch (e) {
      // Revert the switch on error
      if (mounted) {
        setState(() {
          isOnline = !isActive;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred while updating availability'),
            backgroundColor: AppColors.coral,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isUpdatingAvailability = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocState = context.read<UserBloc>().state;
    bool isSitter = false;
    if (blocState is UserLoaded) {
      isSitter = blocState.user.role == 'plant_sitter';
    }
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
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover and Profile Image Section
              _buildCoverSection(screenWidth, screenHeight),

              SizedBox(height: screenHeight * 0.05),

              // User Info Section
              _buildUserInfoSection(screenWidth, screenHeight),

              SizedBox(height: screenHeight * 0.02),

              // Online Status Section
              if (isSitter) ...[
                _buildStatusSection(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),
              ],

              // Profile Options Section
              _buildProfileOptionsSection(screenWidth, screenHeight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoverSection(double screenWidth, double screenHeight) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Cover Image
        GestureDetector(
          onTap: () => _showImageSourceActionSheet('cover'),
          child: Container(
            height: screenHeight * 0.25,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_coverImage != null)
                  Image.file(_coverImage!, fit: BoxFit.cover)
                else if (user.backgroundImageId != null &&
                    user.backgroundImageId!.link.isNotEmpty)
                  Image.network(
                    apiBaseUrl.replaceFirst('/api', '') +
                        user.backgroundImageId!.link,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.white,
                        child: Image.asset(
                          'assets/images/manageAccount.png',
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  )
                else
                  Container(
                    color: Colors.white,
                    child: Image.asset(
                      'assets/images/manageAccount.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    child: GestureDetector(
                      onTap: () => _showImageSourceActionSheet('cover'),
                      child: Container(
                        padding: EdgeInsets.all(screenWidth * 0.02),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: screenWidth * 0.05,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Profile Image
        Positioned(
          left: screenWidth * 0.05,
          bottom: -screenHeight * 0.045,
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              GestureDetector(
                onTap: () => _showImageSourceActionSheet('profile'),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Container(
                      width: screenWidth * 0.2,
                      height: screenWidth * 0.2,
                      child:
                          _profileImage != null
                              ? Image.file(_profileImage!, fit: BoxFit.cover)
                              : (user.profileImageId != null &&
                                  user.profileImageId!.link.isNotEmpty)
                              ? Image.network(
                                apiBaseUrl.replaceFirst('/api', '') +
                                    user.profileImageId!.link,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.white,
                                    child: Image.asset(
                                      'assets/images/profile.png',
                                      fit: BoxFit.cover,
                                    ),
                                  );
                                },
                              )
                              : Container(
                                color: Colors.white,
                                child: Image.asset(
                                  'assets/images/profile.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => _showImageSourceActionSheet('profile'),
                  child: Container(
                    width: screenWidth * 0.07,
                    height: screenWidth * 0.07,
                    decoration: BoxDecoration(
                      color: AppColors.primaryButton,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.edit,
                      size: screenWidth * 0.035,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfoSection(double screenWidth, double screenHeight) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
      child: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) {
          String name = "";
          String email = "";
          if (state is UserLoaded) {
            if (state.user.firstName != null || state.user.lastName != null) {
              name =
                  "${state.user.firstName ?? ''} ${state.user.lastName ?? ''}"
                      .trim();
            }
            email = state.user.email ?? "";

            // Update local state when bloc state changes
            if (user.id != state.user.id ||
                user.isOnline != state.user.isOnline) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    user = state.user;
                    isOnline = state.user.isOnline ?? true;
                  });
                }
              });
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isNotEmpty ? name : "Name",
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'Unbounded-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: screenHeight * 0.005),
              Text(
                email.isNotEmpty ? email : "Email",
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.darkGray,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusSection(double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(screenWidth * 0.02),
            decoration: BoxDecoration(
              color: (isOnline ? Colors.green : Colors.grey).withOpacity(0.1),
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
            ),
            child: Icon(
              isOnline ? Icons.wifi : Icons.wifi_off,
              color: isOnline ? Colors.green : Colors.grey,
              size: screenWidth * 0.05,
            ),
          ),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Availability Status',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.darkGray,
                  ),
                ),
                Text(
                  isOnline ? "Available for bookings" : "Currently unavailable",
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Bold',
                    color: isOnline ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          isUpdatingAvailability
              ? SizedBox(
                width: screenWidth * 0.1,
                height: screenWidth * 0.1,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.darkGreen,
                  ),
                ),
              )
              : Switch(
                value: isOnline,
                onChanged:
                    isUpdatingAvailability
                        ? null
                        : (val) {
                          setState(() => isOnline = val);
                          _updateAvailabilityStatus(val);
                        },
                activeColor: AppColors.darkGreen,
                activeTrackColor: AppColors.lightGreen,
                inactiveThumbColor: Colors.grey,
                inactiveTrackColor: Colors.grey.shade300,
              ),
        ],
      ),
    );
  }

  Widget _buildProfileOptionsSection(double screenWidth, double screenHeight) {
    final blocState = context.read<UserBloc>().state;
    bool isSitter = false;
    if (blocState is UserLoaded) {
      isSitter = blocState.user.role == 'plant_sitter';
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      child: Column(
        children: [
          SitterEditProfile(),
          SizedBox(height: screenHeight * 0.015),
          SitterChangePassword(),
          SizedBox(height: screenHeight * 0.015),
          if (isSitter) ...[
            AboutMeExpanded(),
            SizedBox(height: screenHeight * 0.05),
          ],
        ],
      ),
    );
  }
}
