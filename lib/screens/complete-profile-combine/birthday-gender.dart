import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/parent-pages/parentprofile.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/file_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/profile_progress_header.dart';
import 'package:leaf_em/widgets/image_source_bottom_sheet.dart';

class BirthdayScreen extends StatefulWidget {
  final String userType;
  final bool? popAfterComplete;
  final bool? isPopable;

  const BirthdayScreen({
    super.key,
    required this.userType,
    this.popAfterComplete = false,
    this.isPopable = false,
  });

  @override
  _BirthdayScreenState createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends State<BirthdayScreen> {
  DateTime? selectedDate;
  File? _image;
  String? _networkImageUrl;
  bool _isUploadingImage = false;
  final TextEditingController _affiliationCodeController =
      TextEditingController();
  final TextEditingController _birthdayController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();

  List<String> selectedGenders = [];
  bool isGenderDropdownOpen = false;

  final AuthService _authService = AuthService();
  final FileService _fileService = FileService();
  bool isLoading = false;

  // Add a flag to ensure prefill only happens once
  bool _hasPrefilled = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _affiliationCodeController.dispose();
    _birthdayController.dispose();
    _genderController.dispose();
    super.dispose();
  }

  String? dobError;
  String? profileImageError;

  void _validateDOB() {
    setState(() {
      if (selectedDate == null) {
        dobError = 'Please select a date of birth';
      } else {
        final today = DateTime.now();
        final age =
            today.year -
            selectedDate!.year -
            (today.month < selectedDate!.month ||
                    (today.month == selectedDate!.month &&
                        today.day < selectedDate!.day)
                ? 1
                : 0);

        if (age < 18) {
          dobError = 'You must be at least 18 years old';
        } else {
          dobError = null;
        }
      }
    });
  }

  void _validateProfileImage() {
    setState(() {
      if (_image == null && _networkImageUrl == null) {
        profileImageError = 'Please select a profile picture';
      } else {
        profileImageError = null;
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      keyboardType: TextInputType.datetime,
      initialDate:
          selectedDate ?? DateTime.now().subtract(Duration(days: 365 * 18)),
      firstDate: DateTime(1925),
      lastDate: DateTime.now().subtract(Duration(days: 365 * 18)),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.darkGreen,
              onPrimary: Colors.white,
              surface: AppColors.cream,
              onSurface: Colors.black,
              secondary: AppColors.mediumGreen,
            ),
            dialogTheme: DialogThemeData(backgroundColor: AppColors.cream),
            textTheme: Theme.of(
              context,
            ).textTheme.apply(fontFamily: 'Outfit-Regular'),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _birthdayController.text =
            "${picked.month}/${picked.day}/${picked.year}";
      });
      _validateDOB();
    }
  }

  void _updateGenderController() {
    _genderController.text = selectedGenders
        .where((g) => g != "Select All")
        .join(', ');
  }

  // Add a helper to process the picked image coming from ImageSourceBottomSheet
  Future<void> _handleImageSelected(File imageFile) async {
    // Validate file size (max 5 MB)
    final fileSize = await imageFile.length();
    if (fileSize > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image size should not exceed 5MB'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Validate file format
    final fileExtension = imageFile.path.split('.').last.toLowerCase();
    if (!['jpg', 'jpeg', 'png'].contains(fileExtension)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Invalid file format. Please upload a valid image (JPG, PNG, JPEG).',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() {
      _image = imageFile;
      _isUploadingImage = true;
      profileImageError = null; // Clear error when image is selected
    });

    // Upload the image
    final uploadResult = await _fileService.uploadFiles([imageFile]);
    if (uploadResult['success'] == true &&
        uploadResult['data'] != null &&
        uploadResult['data'] is List &&
        uploadResult['data'].isNotEmpty) {
      final String fileId =
          uploadResult['data'][0]['_id'] ?? uploadResult['data'][0]['id'] ?? '';
      final String fileLink = uploadResult['data'][0]['link'] ?? '';

      // Update the user profile with the new image id
      final updateResult = await _authService.updateProfile({
        'profile_image_id': fileId,
      });

      if (updateResult['success'] == true && updateResult['data'] != null) {
        final updatedUser = User.fromJson(updateResult['data']);
        if (mounted) {
          context.read<UserBloc>().add(SetUser(updatedUser));
          setState(() {
            _networkImageUrl = fileLink;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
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
          SnackBar(
            content: Text(uploadResult['message'] ?? 'Failed to upload image'),
          ),
        );
      }
    }

    setState(() {
      _isUploadingImage = false;
    });
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (context) => ImageSourceBottomSheet(
            enableCropping: true,
            cropTitle: 'Crop Image',
            aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
            onImageSelected: _handleImageSelected,
          ),
    );
  }

  Future<void> _handleNextPressed() async {
    setState(() {
      isLoading = true;
    });
    final profileData = {
      'gender': selectedGenders.where((g) => g != "Select All").toList(),
      'date_of_birth': selectedDate?.toString().split(' ')[0],
      'affiliation_code': _affiliationCodeController.text,
    };
    final result = await _authService.completeProfile(
      profileData,
      'personal_info',
    );
    setState(() {
      isLoading = false;
    });
    if (result['success']) {
      context.read<UserBloc>().updatePartial({
        'gender': selectedGenders.where((g) => g != 'Select All').toList(),
        'dateOfBirth': selectedDate,
        'couponCode': _affiliationCodeController.text,
      });
      // Fetch updated progress
      final setupProgress = await _authService.fetchSetupProgress();
      if (setupProgress['success'] == true && setupProgress['data'] != null) {
        final steps = context.read<SetupProgressCubit>().state;
        steps.add('personal_info');
        if (mounted) {
          context.read<SetupProgressCubit>().setCompletedSteps(steps);
        }
      }
      if (widget.popAfterComplete == true) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (context) =>
                    AddresstoCompleteProfile(userType: widget.userType),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Profile update failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoaded && !_hasPrefilled) {
          final user = state.user;
          // Prefill gender
          if ((user.gender != null && user.gender!.isNotEmpty) &&
              selectedGenders.isEmpty) {
            selectedGenders = List<String>.from(user.gender!);
            _genderController.text = selectedGenders
                .where((g) => g != "Select All")
                .join(', ');
          }
          // Prefill birthday
          if (user.dateOfBirth != null && _birthdayController.text.isEmpty) {
            selectedDate = user.dateOfBirth;
            _birthdayController.text =
                "${user.dateOfBirth!.month}/${user.dateOfBirth!.day}/${user.dateOfBirth!.year}";
          }
          // Prefill affiliation/coupon code
          if (user.couponCode != null &&
              user.couponCode!.isNotEmpty &&
              _affiliationCodeController.text.isEmpty) {
            _affiliationCodeController.text = user.couponCode!;
          }
          // Prefill profile image
          if (_networkImageUrl == null &&
              user.profileImageId != null &&
              user.profileImageId!.link.isNotEmpty) {
            _networkImageUrl = user.profileImageId!.link;
          }
          _hasPrefilled = true;
        }
        return PopScope(
          canPop: widget.isPopable == true ? true : false,
          child: Scaffold(
            backgroundColor: AppColors.cream,
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(140),
              child: SafeArea(
                child: ProfileProgressHeader(
                  onBack:
                      widget.isPopable == true
                          ? () {
                            Navigator.of(context).pop();
                          }
                          : null,
                  userType: widget.userType,
                  currentStep: 1,
                  totalSteps: widget.userType == 'Plant Parent' ? 2 : 5,
                  stepTitle: 'Profile Information',
                  onProfileTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) => Parentprofile(
                              isLimitedView: true,
                              allowBackNavigation: true,
                            ),
                      ),
                    );
                  },
                  onSkip: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) => AddresstoCompleteProfile(
                              userType: widget.userType,
                            ),
                      ),
                    );
                  },
                ),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.04,
                    vertical: size.height * 0.01, // Reduced vertical padding
                  ),
                  child: Column(
                    children: [
                      // Profile Picture Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGreen.withOpacity(0.1),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(16), // Reduced padding
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(6), // Reduced padding
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.person,
                                    color: AppColors.mediumGreen,
                                    size: 18, // Reduced icon size
                                  ),
                                ),
                                SizedBox(width: 8), // Reduced spacing
                                Text(
                                  "Profile Picture",
                                  style: TextStyle(
                                    fontSize: 16, // Reduced font size
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                Text(
                                  ' *',
                                  style: TextStyle(
                                    color: AppColors.coral,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12), // Reduced spacing
                            Text(
                              "This photo will be added to your profile and shared with others",
                              style: TextStyle(
                                fontSize: 13, // Reduced font size
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Medium',
                              ),
                            ),
                            SizedBox(height: 16), // Reduced spacing
                            Center(
                              child: GestureDetector(
                                onTap: _showImageSourceDialog,
                                child: SizedBox(
                                  width: size.width * 0.3, // Reduced size
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.mediumGreen,
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.darkGreen
                                                  .withOpacity(0.1),
                                              blurRadius: 8,
                                              offset: Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            size.width * 0.15,
                                          ),
                                          child:
                                              _isUploadingImage
                                                  ? Container(
                                                    width: 100, // Reduced size
                                                    height: 100, // Reduced size
                                                    color: Colors.grey[300],
                                                    child: const Center(
                                                      child:
                                                          CircularProgressIndicator(),
                                                    ),
                                                  )
                                                  : _image != null
                                                  ? Image.file(
                                                    _image!,
                                                    width: 100, // Reduced size
                                                    height: 100, // Reduced size
                                                    fit: BoxFit.cover,
                                                  )
                                                  : (_networkImageUrl != null &&
                                                      _networkImageUrl!
                                                          .isNotEmpty)
                                                  ? Image.network(
                                                    _networkImageUrl!
                                                            .startsWith('http')
                                                        ? _networkImageUrl!
                                                        : apiBaseUrl
                                                                .replaceFirst(
                                                                  '/api',
                                                                  '',
                                                                ) +
                                                            _networkImageUrl!,
                                                    width: 100, // Reduced size
                                                    height: 100, // Reduced size
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      return Container(
                                                        width:
                                                            100, // Reduced size
                                                        height:
                                                            100, // Reduced size
                                                        color: Colors.grey[300],
                                                        child: Icon(
                                                          Icons.person_sharp,
                                                          size:
                                                              size.width * 0.15,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      );
                                                    },
                                                  )
                                                  : Container(
                                                    width: 100, // Reduced size
                                                    height: 100, // Reduced size
                                                    color: Colors.grey[300],
                                                    child: Icon(
                                                      Icons.person_sharp,
                                                      size: size.width * 0.15,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: -size.height * 0.001,
                                        right: size.width * 0.06,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.darkGreen
                                                    .withOpacity(0.2),
                                                blurRadius: 4,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: CircleAvatar(
                                            backgroundColor:
                                                AppColors.primaryButton,
                                            radius: size.width * 0.025,
                                            child: Icon(
                                              _image != null ||
                                                      (_networkImageUrl !=
                                                              null &&
                                                          _networkImageUrl!
                                                              .isNotEmpty)
                                                  ? Icons.edit
                                                  : Icons.add,
                                              color: Colors.white,
                                              size: size.width * 0.03,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (profileImageError != null)
                              Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  profileImageError!,
                                  style: TextStyle(
                                    color: AppColors.coral,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.015), // Reduced spacing
                      // Gender Selection Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGreen.withOpacity(0.1),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(16), // Reduced padding
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(6), // Reduced padding
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.people,
                                    color: AppColors.mediumGreen,
                                    size: 18, // Reduced icon size
                                  ),
                                ),
                                SizedBox(width: 8), // Reduced spacing
                                Text(
                                  "Gender Information",
                                  style: TextStyle(
                                    fontSize: 16, // Reduced font size
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12), // Reduced spacing
                            Text(
                              "These questions are only intended to define the user demographics, and will not be shared.",
                              style: TextStyle(
                                fontSize: 13, // Reduced font size
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Medium',
                              ),
                            ),
                            SizedBox(height: 16), // Reduced spacing
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  isGenderDropdownOpen = !isGenderDropdownOpen;
                                });
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.03,
                                  vertical: size.height * 0.015,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.darkGreen,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: [
                                            Text(
                                              _genderController.text.isEmpty
                                                  ? 'Select Gender'
                                                  : _genderController.text,
                                              style: TextStyle(
                                                fontSize: 16,
                                                color:
                                                    _genderController
                                                            .text
                                                            .isEmpty
                                                        ? AppColors.gray
                                                        : Colors.black,
                                                fontFamily: 'Outfit-Medium',
                                              ),
                                            ),
                                            if (_genderController.text.isEmpty)
                                              Text(
                                                ' *',
                                                style: TextStyle(
                                                  color: AppColors.coral,
                                                  fontSize: 18,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      isGenderDropdownOpen
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: AppColors.darkGreen,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (isGenderDropdownOpen)
                              Container(
                                margin: EdgeInsets.only(
                                  top: 6,
                                ), // Reduced margin
                                constraints: BoxConstraints(
                                  maxHeight:
                                      size.height * 0.22, // Reduced height
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: AppColors.darkGreen,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.darkGreen.withOpacity(
                                        0.1,
                                      ),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: AlwaysScrollableScrollPhysics(),
                                  itemCount: genderOptions.length,
                                  itemBuilder: (context, index) {
                                    final option = genderOptions[index];
                                    final isSelected = selectedGenders.contains(
                                      option,
                                    );
                                    return InkWell(
                                      onTap: () {
                                        setState(() {
                                          if (option == "Select All") {
                                            if (genderOptions
                                                .where(
                                                  (opt) => opt != "Select All",
                                                )
                                                .every(
                                                  (opt) => selectedGenders
                                                      .contains(opt),
                                                )) {
                                              selectedGenders.clear();
                                            } else {
                                              selectedGenders.clear();
                                              selectedGenders.addAll(
                                                genderOptions,
                                              );
                                            }
                                            isGenderDropdownOpen = false;
                                          } else {
                                            if (isSelected) {
                                              selectedGenders.remove(option);
                                              selectedGenders.remove(
                                                "Select All",
                                              );
                                            } else {
                                              selectedGenders.add(option);
                                              // Check if all non-Select All options are selected
                                              if (genderOptions
                                                  .where(
                                                    (opt) =>
                                                        opt != "Select All",
                                                  )
                                                  .every(
                                                    (opt) => selectedGenders
                                                        .contains(opt),
                                                  )) {
                                                selectedGenders.add(
                                                  "Select All",
                                                );
                                              }
                                            }
                                          }
                                          _updateGenderController();
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: size.width * 0.03,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              isSelected
                                                  ? AppColors.lightGreen
                                                      .withOpacity(0.1)
                                                  : Colors.white,
                                          border: Border(
                                            bottom: BorderSide(
                                              color: AppColors.darkGreen
                                                  .withOpacity(0.1),
                                              width: 0.5,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                border: Border.all(
                                                  color:
                                                      isSelected
                                                          ? AppColors
                                                              .mediumGreen
                                                          : AppColors.gray,
                                                  width: 2,
                                                ),
                                                color:
                                                    isSelected
                                                        ? AppColors.mediumGreen
                                                        : Colors.white,
                                              ),
                                              child:
                                                  isSelected
                                                      ? Icon(
                                                        Icons.check,
                                                        size: 16,
                                                        color: Colors.white,
                                                      )
                                                      : null,
                                            ),
                                            SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                option,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color:
                                                      isSelected
                                                          ? AppColors.darkGreen
                                                          : Colors.black,
                                                  fontFamily: 'Outfit-Medium',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.015), // Reduced spacing
                      // Birthday Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGreen.withOpacity(0.1),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(16), // Reduced padding
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.cake,
                                    color: AppColors.mediumGreen,
                                    size: 20,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  "Birthday",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            GestureDetector(
                              onTap: () => _selectDate(context),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: size.height * 0.015,
                                  horizontal: size.width * 0.03,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color:
                                        dobError != null
                                            ? AppColors.coral
                                            : AppColors.darkGreen,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          _birthdayController.text.isEmpty
                                              ? "Select Birth Date"
                                              : _birthdayController.text,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color:
                                                _birthdayController.text.isEmpty
                                                    ? AppColors.gray
                                                    : Colors.black,
                                            fontFamily: 'Outfit-Medium',
                                          ),
                                        ),
                                        if (_birthdayController.text.isEmpty)
                                          Text(
                                            ' *',
                                            style: TextStyle(
                                              color: AppColors.coral,
                                              fontSize: 18,
                                            ),
                                          ),
                                      ],
                                    ),
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      color: AppColors.darkGreen,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (dobError != null)
                              Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  dobError!,
                                  style: TextStyle(
                                    color: AppColors.coral,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.015), // Reduced spacing
                      // Affiliation Code Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGreen.withOpacity(0.1),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(16), // Reduced padding
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.card_giftcard,
                                    color: AppColors.mediumGreen,
                                    size: 20,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  "Affiliate Code",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            CustomTextInput(
                              placeholder: 'Enter Your Coupon Code',
                              keyboardType: TextInputType.text,
                              maxLines: 1,
                              controller: _affiliationCodeController,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.02), // Reduced spacing
                      // Next Button
                      ButtonAble(
                        text: "NEXT",
                        onPressed:
                            isLoading
                                ? null
                                : (_birthdayController.text.isNotEmpty &&
                                        _genderController.text.isNotEmpty
                                    ? () {
                                      // Trigger validation to show error messages
                                      _validateDOB();
                                      _validateProfileImage();
                                      if (dobError == null &&
                                          profileImageError == null) {
                                        _handleNextPressed();
                                      }
                                    }
                                    : null),
                        isLoading: isLoading,
                      ),
                      SizedBox(height: size.height * 0.015), // Reduced spacing
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
