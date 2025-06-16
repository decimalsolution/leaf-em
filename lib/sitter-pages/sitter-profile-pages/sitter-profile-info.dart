import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/aboutme-expanded.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-edit-profile.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-password-change.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/file_service.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/utils/global_variables.dart';

class SitterProfileInfo extends StatefulWidget {
  const SitterProfileInfo({super.key});

  @override
  _SitterProfileInfoState createState() => _SitterProfileInfoState();
}

class _SitterProfileInfoState extends State<SitterProfileInfo> {
  bool isOnline = true;
  bool isProfileExpanded = false;
  bool isPasswordExpanded = false;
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
    }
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
        if (_currentEditingTarget == 'profile') {
          _profileImage = File(image.path);
        }
      });
      if (_currentEditingTarget == 'profile') {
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
            final updateResult = await _authService.updateProfile({
              'profile_image_id': fileId,
            });
            if (updateResult['success'] == true &&
                updateResult['data'] != null) {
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
                    String name = "";
                    String email = "";
                    if (state is UserLoaded) {
                      if (state.user.firstName != null ||
                          state.user.lastName != null) {
                        name =
                            "${state.user.firstName ?? ''} ${state.user.lastName ?? ''}"
                                .trim();
                      }
                      email = state.user.email ?? "";
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isNotEmpty ? name : "Name",
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Unbounded-Bold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          email.isNotEmpty ? email : "Email",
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
      ),
    );
  }
}
