import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/parentprofile.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class BirthdayScreen extends StatefulWidget {
  final String userType;

  const BirthdayScreen({super.key, required this.userType});

  @override
  _BirthdayScreenState createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends State<BirthdayScreen> {
  DateTime? selectedDate;
  File? _image;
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
      });
      _validateDOB();
    }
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
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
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
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Step 1:',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.darkGreen,
                              fontFamily: 'Unbounded-Bold',
                            ),
                          ),
                          SizedBox(width: size.width * 0.015),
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
                              widget.userType == 'Plant Parent'
                                  ? Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => Parentprofile(
                                            userType: '',
                                            isLimitedView: true,
                                          ),
                                    ),
                                  )
                                  : Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => SitterProfile(
                                            userType: '',
                                            isLimitedView: true,
                                          ),
                                    ),
                                  );
                            },
                          ),
                          TextButton(
                            onPressed: () {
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
                            },
                            child: Text('SKIP'),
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
                                              selectedGenders.isEmpty
                                                  ? 'Select Gender'
                                                  : selectedGenders
                                                      .where(
                                                        (gender) =>
                                                            gender !=
                                                            "Select All",
                                                      )
                                                      .join(', '),
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontFamily: 'Outfit-Thin',
                                                fontWeight: FontWeight.w900,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (selectedGenders.isEmpty)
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
                                                genderOptions.where(
                                                  (opt) => opt != "Select All",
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
                                                  if (option == "Select All") {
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
                                                });
                                              },
                                            ),
                                            SizedBox(width: size.width * 0.01),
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
                                    color:
                                        dobError != null
                                            ? Colors.red
                                            : AppColors.darkGreen,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    size.width * 0.03,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              selectedDate == null
                                                  ? "Select Birth Date"
                                                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontFamily: 'Outfit-Thin',
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            if (selectedDate == null)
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
                                  ],
                                ),
                              ),
                            ),
                            if (dobError != null)
                              Padding(
                                padding: EdgeInsets.only(
                                  top: size.height * 0.005,
                                ),
                                child: Text(
                                  dobError!,
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontFamily: 'Outfit',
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
                    selectedDate != null && selectedGenders.isNotEmpty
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
    );
  }
}
