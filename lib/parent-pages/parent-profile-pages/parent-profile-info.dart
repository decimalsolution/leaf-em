import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/widgets/change-password.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/edit-profile.dart';
import 'package:leaf_em/services/file_service.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ParentProfileInfo extends StatefulWidget {
  const ParentProfileInfo({super.key});

  @override
  State<ParentProfileInfo> createState() => _ParentProfileInfoState();
}

class _ParentProfileInfoState extends State<ParentProfileInfo> {
  bool isOnline = true;
  File? _coverImage;
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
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
      print(user.profileImageId);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSavedImages();
  }

  Future<void> _loadSavedImages() async {
    final prefs = await SharedPreferences.getInstance();
    final coverImagePath = prefs.getString('parent_cover_image');
    final profileImagePath = prefs.getString('parent_profile_image');

    setState(() {
      if (coverImagePath != null) {
        _coverImage = File(coverImagePath);
      }
      if (profileImagePath != null) {
        _profileImage = File(profileImagePath);
      }
    });
  }

  Future<void> _saveImagePath(String path, String type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('parent_${type}_image', path);
  }

  void _showImageSourceActionSheet(String target) {
    _currentEditingTarget = target;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      builder:
          (context) => SizedBox(
            height: screenHeight * 0.2,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: Icon(
                            Icons.camera,
                            size: screenWidth * 0.1,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const Text(
                        'Camera',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: Icon(
                            Icons.image,
                            size: screenWidth * 0.1,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const Text(
                        'Gallery',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        if (_currentEditingTarget == 'cover') {
          _coverImage = File(image.path);
          _saveImagePath(image.path, 'cover');
        } else if (_currentEditingTarget == 'profile') {
          _profileImage = File(image.path);
          _saveImagePath(image.path, 'profile');
        }
      });
      if (_currentEditingTarget == 'profile') {
        // Upload the profile image
        final uploadResult = await _fileService.uploadFiles([File(image.path)]);
        if (uploadResult['success'] == true &&
            uploadResult['data'] != null &&
            uploadResult['data'] is List &&
            uploadResult['data'].isNotEmpty) {
          final String fileId =
              uploadResult['data'][0]['_id'] ??
              uploadResult['data'][0]['id'] ??
              '';

          if (fileId.isNotEmpty) {
            // Update the user profile with the new profile_image_id
            final updateResult = await _authService.updateProfile({
              'profile_image_id': fileId,
            });
            if (updateResult['success'] == true &&
                updateResult['data'] != null) {
              // Update user state
              final updatedUser = User.fromJson(updateResult['data']);
              if (mounted) {
                context.read<UserBloc>().add(SetUser(updatedUser));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Profile picture updated successfully'),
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
                  ),
                );
              }
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to get uploaded image id')),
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
              ),
            );
          }
        }
      }
    }
    Navigator.pop(context);
  }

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
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: screenHeight * 0.25,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image:
                            _coverImage != null
                                ? FileImage(_coverImage!)
                                : const AssetImage(
                                      'assets/images/manageAccount.png',
                                    )
                                    as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 15,
                  bottom: -35,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      GestureDetector(
                        onTap: () => _showImageSourceActionSheet('profile'),
                        child: CircleAvatar(
                          radius: screenWidth * 0.09,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              _profileImage != null
                                  ? FileImage(_profileImage!)
                                  : const AssetImage(
                                        'assets/images/profile.png',
                                      )
                                      as ImageProvider,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: InkWell(
                          onTap: () => _showImageSourceActionSheet('profile'),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.gray,
                              shape: BoxShape.circle,
                            ),
                            padding: EdgeInsets.all(screenWidth * 0.015),
                            child: Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: screenWidth * 0.045,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 15,
                    bottom: -35,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        InkWell(
                          onTap: () => _showImageSourceActionSheet('profile'),
                          child: CircleAvatar(
                            radius: screenWidth * 0.09,
                            backgroundColor: Colors.white,
                            backgroundImage:
                                _profileImage != null
                                    ? FileImage(_profileImage!)
                                    : (user.profileImageId != null &&
                                            user.profileImageId!.link.isNotEmpty
                                        ? NetworkImage(
                                          apiBaseUrl.replaceFirst('/api', '') +
                                              user.profileImageId!.link,
                                        )
                                        : const AssetImage(
                                              'assets/images/profile.png',
                                            )
                                            as ImageProvider),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () => _showImageSourceActionSheet('profile'),
                            child: Container(
                              width: screenWidth * 0.06,
                              height: screenWidth * 0.06,
                              decoration: BoxDecoration(
                                color: AppColors.coral,
                                shape: BoxShape.circle,
                              ),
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
                child: BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    User displayUser = user;
                    if (state is UserLoaded) {
                      displayUser = state.user;
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${displayUser.firstName} ${displayUser.lastName}",
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Unbounded-Bold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          displayUser.email ?? "",
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.darkGray,
                            fontFamily: 'Outfit-Light',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SizedBox(height: screenHeight * 0.009),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isOnline ? "Status: Online" : "Status: Offline",
                      style: TextStyle(
                        color: isOnline ? Colors.green : Colors.grey,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Outfit',
                      ),
                    ),
                    Switch(
                      value: isOnline,
                      onChanged: (val) {
                        setState(() => isOnline = val);
                      },
                      activeColor: Colors.green,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.03),
                child: Column(
                  children: [
                    EditProfileWidget(),
                    SizedBox(height: screenHeight * 0.01),
                    ChangePasswordWidget(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
