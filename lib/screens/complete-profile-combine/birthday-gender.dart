import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/parent-pages/parentprofile.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';

class BirthdayScreen extends StatefulWidget {
  final String userType;

  const BirthdayScreen({super.key, required this.userType});

  @override
  _BirthdayScreenState createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends State<BirthdayScreen> {
  DateTime? selectedDate;
  File? _image;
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

  @override
  void initState() {
    super.initState();
    final state = context.read<UserBloc>().state;
    print("state: $state");
    if (state is UserLoaded && state.user.email != null) {
      print("state.user.email: ${state.user.email}");
      _affiliationCodeController.text = state.user.email!;
    }
  }

  @override
  void dispose() {
    _affiliationCodeController.dispose();
    _birthdayController.dispose();
    _genderController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2007, 12, 31),
      firstDate: DateTime(1900, 1, 1),
      lastDate: DateTime(2007, 12, 31),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _birthdayController.text =
            "${picked.day}/${picked.month}/${picked.year}";
      });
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return PopScope(
      canPop: false,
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
                                Navigator.of(context).pushReplacement(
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
                                        _image != null
                                            ? Image.file(
                                              _image!,
                                              width: 120,
                                              height: 120,
                                              fit: BoxFit.cover,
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
                                      backgroundColor: AppColors.primaryButton,
                                      radius: size.width * 0.03,
                                      child: Icon(
                                        _image != null ? Icons.edit : Icons.add,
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
                                                _genderController.text.isEmpty
                                                    ? 'Select Gender'
                                                    : _genderController.text,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.black,
                                                  fontFamily: 'Outfit-Thin',
                                                  fontWeight: FontWeight.w900,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              if (_genderController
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
                                    physics: AlwaysScrollableScrollPhysics(),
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
                                                selectedGenders.remove(option);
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
                                                        selectedGenders.clear();
                                                        selectedGenders.addAll(
                                                          genderOptions,
                                                        );
                                                        isGenderDropdownOpen =
                                                            false;
                                                      } else {
                                                        selectedGenders.clear();
                                                        isGenderDropdownOpen =
                                                            false;
                                                      }
                                                    } else {
                                                      if (value == true) {
                                                        if (!selectedGenders
                                                            .contains(option)) {
                                                          selectedGenders.add(
                                                            option,
                                                          );
                                                        }
                                                        if (genderOptions
                                                            .where(
                                                              (opt) =>
                                                                  opt !=
                                                                  "Select All",
                                                            )
                                                            .every(
                                                              (opt) =>
                                                                  selectedGenders
                                                                      .contains(
                                                                        opt,
                                                                      ),
                                                            )) {
                                                          selectedGenders.add(
                                                            "Select All",
                                                          );
                                                        }
                                                      } else {
                                                        selectedGenders.remove(
                                                          option,
                                                        );
                                                        selectedGenders.remove(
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
                                                    fontFamily: 'Outfit-Thin',
                                                    fontWeight: FontWeight.w900,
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
                                          if (_birthdayController.text.isEmpty)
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
                              BoxShadow(color: Colors.black12, blurRadius: 4),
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
                      _birthdayController.text.isNotEmpty &&
                              _genderController.text.isNotEmpty
                          ? () {
                            widget.userType == 'Plant Parent'
                                ? Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder:
                                        (context) => AddresstoCompleteProfile(
                                          userType: widget.userType,
                                        ),
                                  ),
                                )
                                : Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder:
                                        (context) => AddresstoCompleteProfile(
                                          userType: widget.userType,
                                        ),
                                  ),
                                );
                          }
                          : null,
                ),
              ),
              SizedBox(height: size.height * 0.001),
            ],
          ),
        ),
      ),
    );
  }
}
