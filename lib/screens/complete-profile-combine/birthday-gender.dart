import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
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
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/widgets/profile_progress_header.dart';

class BirthdayScreen extends StatefulWidget {
  final String userType;
  final bool? popAfterComplete;

  const BirthdayScreen({
    super.key,
    required this.userType,
    this.popAfterComplete = false,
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
  final genderOptions = [
    "Select All",
    "Male",
    "Female",
    "Gender Non-Conforming",
    "Agender",
    "Gender Queer",
    "Non-Binary",
    "Transgender",
    "Two-Spirit",
    "Not Listed",
    "Prefer Not to Say",
    "Unsure/Questioning",
    "Other",
  ];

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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      keyboardType: TextInputType.datetime,
      initialDate:
          selectedDate ?? DateTime.now().subtract(Duration(days: 365 * 18)),
      firstDate: DateTime(1925),
      lastDate: DateTime.now().subtract(Duration(days: 365 * 18)),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _birthdayController.text =
            "${picked.day}/${picked.month}/${picked.year}";
      });
      _validateDOB();
    }
  }

  void _updateGenderController() {
    _genderController.text = selectedGenders
        .where((g) => g != "Select All")
        .join(', ');
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      final fileSize = await File(pickedFile.path).length();
      if (fileSize > 5 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image size should not exceed 5MB'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Check file format
      final fileExtension = pickedFile.path.split('.').last.toLowerCase();
      if (!['jpg', 'jpeg', 'png'].contains(fileExtension)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Invalid file format. Please upload a valid image (JPG, PNG, JPEG).',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.blue,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: true,
          ),
          IOSUiSettings(title: 'Crop Image'),
        ],
      );
      if (croppedFile != null) {
        setState(() {
          _image = File(croppedFile.path);
          _isUploadingImage = true;
        });
        // Upload the image
        final uploadResult = await _fileService.uploadFiles([_image!]);
        if (uploadResult['success'] == true &&
            uploadResult['data'] != null &&
            uploadResult['data'] is List &&
            uploadResult['data'].isNotEmpty) {
          final String fileId =
              uploadResult['data'][0]['_id'] ??
              uploadResult['data'][0]['id'] ??
              '';
          final String fileLink = uploadResult['data'][0]['link'] ?? '';
          // Update the user profile with the new profile_image_id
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
                SnackBar(content: Text('Profile picture updated successfully')),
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
                content: Text(
                  uploadResult['message'] ?? 'Failed to upload image',
                ),
              ),
            );
          }
        }
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  void _showImageSourceDialog() {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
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
                          onPressed: () {
                            _pickImage(ImageSource.camera);
                            Navigator.of(context).pop();
                          },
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
                          onPressed: () {
                            _pickImage(ImageSource.gallery);
                            Navigator.of(context).pop();
                          },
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
                "${user.dateOfBirth!.day}/${user.dateOfBirth!.month}/${user.dateOfBirth!.year}";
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
          canPop: widget.popAfterComplete == true ? true : false,
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            extendBodyBehindAppBar: true,
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.05,
                          vertical: size.height * 0.02,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Spacer(),
                                Text(
                                  widget.userType == 'Plant Parent'
                                      ? 'Parent Profile Completion'
                                      : 'Sitter Profile Completion',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors.lightGreen,
                                    fontFamily: 'Unbounded-Medium',
                                  ),
                                ),
                                Spacer(),
                                IconButton(
                                  icon: SvgPicture.asset(
                                    'assets/icons/user-rounded.svg',
                                    color: AppColors.lightGreen,
                                    width: size.width * 0.06,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder:
                                            (context) => Parentprofile(
                                              userType: '',
                                              isLimitedView: true,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: size.height * 0.01),
                            ProgressDivider(
                              userType: widget.userType,
                              currentStep: 1,
                            ),
                            SizedBox(height: size.height * 0.01),
                            Center(
                              child: Text(
                                'Profile Information',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: AppColors.mediumGreen,
                                  fontFamily: 'Unbounded-Medium',
                                ),
                              ),
                            ),
                            SizedBox(height: size.height * 0.02),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Set your profile picture",
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.lightGreen,
                                ),
                              ),
                            ),
                            SizedBox(height: size.height * 0.01),
                            Text(
                              "This photo will be added to your profile and shared with others during appointments.",
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Medium',
                              ),
                            ),
                            SizedBox(height: size.height * 0.01),
                            Center(
                              child: GestureDetector(
                                onTap: _showImageSourceDialog,
                                child: SizedBox(
                                  width: size.width * 0.4,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          size.width * 0.2,
                                        ),
                                        child:
                                            _isUploadingImage
                                                ? Container(
                                                  width: 120,
                                                  height: 120,
                                                  color: Colors.grey[300],
                                                  child: const Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  ),
                                                )
                                                : _image != null
                                                ? Image.file(
                                                  _image!,
                                                  width: 120,
                                                  height: 120,
                                                  fit: BoxFit.cover,
                                                )
                                                : (_networkImageUrl != null &&
                                                    _networkImageUrl!
                                                        .isNotEmpty)
                                                ? Image.network(
                                                  _networkImageUrl!.startsWith(
                                                        'http',
                                                      )
                                                      ? _networkImageUrl!
                                                      : apiBaseUrl.replaceFirst(
                                                            '/api',
                                                            '',
                                                          ) +
                                                          _networkImageUrl!,
                                                  width: 120,
                                                  height: 120,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) {
                                                    return Container(
                                                      width: 120,
                                                      height: 120,
                                                      color: Colors.grey[300],
                                                      child: Icon(
                                                        Icons.person_sharp,
                                                        size: size.width * 0.2,
                                                        color: Colors.grey[600],
                                                      ),
                                                    );
                                                  },
                                                )
                                                : Container(
                                                  width: 120,
                                                  height: 120,
                                                  color: Colors.grey[300],
                                                  child: Icon(
                                                    Icons.person_sharp,
                                                    size: size.width * 0.2,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                      ),
                                      Positioned(
                                        bottom: -size.height * 0.001,
                                        right: size.width * 0.1,
                                        child: CircleAvatar(
                                          backgroundColor:
                                              AppColors.primaryButton,
                                          radius: size.width * 0.03,
                                          child: Icon(
                                            _image != null ||
                                                    (_networkImageUrl != null &&
                                                        _networkImageUrl!
                                                            .isNotEmpty)
                                                ? Icons.edit
                                                : Icons.add,
                                            color: Colors.white,
                                            size: size.width * 0.035,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: size.height * 0.02),
                            Container(
                              padding: EdgeInsets.only(
                                left: size.width * 0.035,
                                right: size.width * 0.035,
                                top: size.height * 0.03,
                                bottom: size.height * 0.03,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  size.width * 0.03,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: size.width * 0.01,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Select all that apply",
                                    style: TextStyle(
                                      color: AppColors.mediumGreen,
                                      fontFamily: 'Unbounded-Bold',
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: size.height * 0.01),
                                  Text(
                                    "These questions are only intended to define the user demographics, and will not be shared.",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.gray,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                  SizedBox(height: size.height * 0.01),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isGenderDropdownOpen =
                                            !isGenderDropdownOpen;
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
                                        borderRadius: BorderRadius.circular(
                                          size.width * 0.03,
                                        ),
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
                                                    _genderController
                                                            .text
                                                            .isEmpty
                                                        ? 'Select Gender'
                                                        : _genderController
                                                            .text,
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.black,
                                                      fontFamily: 'Outfit-Thin',
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  if (_genderController
                                                      .text
                                                      .isEmpty)
                                                    Text(
                                                      ' *',
                                                      style: TextStyle(
                                                        color: AppColors.coral,
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            isGenderDropdownOpen
                                                ? Icons.keyboard_arrow_up
                                                : Icons.expand_more,
                                            color: Colors.black,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (isGenderDropdownOpen)
                                    Container(
                                      constraints: BoxConstraints(
                                        maxHeight: size.height * 0.15,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(
                                          color: AppColors.darkGreen,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          size.width * 0.03,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: size.width * 0.01,
                                          ),
                                        ],
                                      ),
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            AlwaysScrollableScrollPhysics(),
                                        itemCount: genderOptions.length,
                                        itemBuilder: (context, index) {
                                          final option = genderOptions[index];
                                          final isSelected = selectedGenders
                                              .contains(option);
                                          return InkWell(
                                            onTap: () {
                                              setState(() {
                                                if (option == "Select All") {
                                                  if (genderOptions
                                                      .where(
                                                        (opt) =>
                                                            opt != "Select All",
                                                      )
                                                      .every(
                                                        (opt) => selectedGenders
                                                            .contains(opt),
                                                      )) {
                                                    selectedGenders.clear();
                                                  } else {
                                                    selectedGenders.clear();
                                                    selectedGenders.addAll(
                                                      genderOptions.where(
                                                        (opt) =>
                                                            opt != "Select All",
                                                      ),
                                                    );
                                                  }
                                                  isGenderDropdownOpen = false;
                                                } else {
                                                  if (isSelected) {
                                                    selectedGenders.remove(
                                                      option,
                                                    );
                                                  } else {
                                                    selectedGenders.add(option);
                                                  }
                                                }
                                                _updateGenderController();
                                              });
                                            },
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: size.width * 0.03,
                                              ),
                                              child: Row(
                                                children: [
                                                  Checkbox(
                                                    value: isSelected,
                                                    activeColor:
                                                        AppColors.mediumGreen,
                                                    onChanged: (bool? value) {
                                                      setState(() {
                                                        if (option ==
                                                            "Select All") {
                                                          if (value == true) {
                                                            selectedGenders
                                                                .clear();
                                                            selectedGenders
                                                                .addAll(
                                                                  genderOptions,
                                                                );
                                                            isGenderDropdownOpen =
                                                                false;
                                                          } else {
                                                            selectedGenders
                                                                .clear();
                                                            isGenderDropdownOpen =
                                                                false;
                                                          }
                                                        } else {
                                                          if (value == true) {
                                                            if (!selectedGenders
                                                                .contains(
                                                                  option,
                                                                )) {
                                                              selectedGenders
                                                                  .add(option);
                                                            }
                                                            if (genderOptions
                                                                .where(
                                                                  (opt) =>
                                                                      opt !=
                                                                      "Select All",
                                                                )
                                                                .every(
                                                                  (
                                                                    opt,
                                                                  ) => selectedGenders
                                                                      .contains(
                                                                        opt,
                                                                      ),
                                                                )) {
                                                              selectedGenders
                                                                  .add(
                                                                    "Select All",
                                                                  );
                                                            }
                                                          } else {
                                                            selectedGenders
                                                                .remove(option);
                                                            selectedGenders
                                                                .remove(
                                                                  "Select All",
                                                                );
                                                          }
                                                        }
                                                        _updateGenderController();
                                                      });
                                                    },
                                                  ),
                                                  SizedBox(
                                                    width: size.width * 0.01,
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      option,
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        color: Colors.black,
                                                        fontFamily:
                                                            'Outfit-Thin',
                                                        fontWeight:
                                                            FontWeight.w900,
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
                            SizedBox(height: size.height * 0.015),
                            Container(
                              padding: EdgeInsets.only(
                                left: size.width * 0.035,
                                right: size.width * 0.035,
                                top: size.height * 0.03,
                                bottom: size.height * 0.03,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  size.width * 0.03,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: size.width * 0.01,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Tell us your birthday",
                                    style: TextStyle(
                                      color: AppColors.mediumGreen,
                                      fontFamily: 'Unbounded-Bold',
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: size.height * 0.015),
                                  GestureDetector(
                                    onTap: () => _selectDate(context),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: size.height * 0.015,
                                        horizontal: size.width * 0.03,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.green[900]!,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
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
                                                  color: Colors.black,
                                                  fontFamily: 'Outfit-Thin',
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              if (_birthdayController
                                                  .text
                                                  .isEmpty)
                                                Text(
                                                  ' *',
                                                  style: TextStyle(
                                                    color: AppColors.coral,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          Icon(
                                            Icons.calendar_today_outlined,
                                            color: Colors.black54,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: size.height * 0.015),
                            Container(
                              padding: EdgeInsets.only(
                                left: size.width * 0.035,
                                right: size.width * 0.035,
                                top: size.height * 0.03,
                                bottom: size.height * 0.03,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Affiliation Code",
                                    style: TextStyle(
                                      color: AppColors.mediumGreen,
                                      fontFamily: 'Unbounded-Bold',
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: size.height * 0.015),
                                  CustomTextInput(
                                    placeholder: 'Enter Your Coupon Code',
                                    keyboardType: TextInputType.text,
                                    maxLines: 1,
                                    controller: _affiliationCodeController,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: size.width * 0.05,
                      vertical: size.height * 0.02,
                    ),
                    child: ButtonAble(
                      text: "NEXT",
                      onPressed:
                          isLoading
                              ? null
                              : (_birthdayController.text.isNotEmpty &&
                                      _genderController.text.isNotEmpty
                                  ? _handleNextPressed
                                  : null),
                      isLoading: isLoading,
                    ),
                  ),
                  SizedBox(height: size.height * 0.001),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
