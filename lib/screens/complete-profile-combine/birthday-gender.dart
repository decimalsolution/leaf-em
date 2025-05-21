import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:image_picker/image_picker.dart';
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
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: TextStyle(
              fontFamily: 'Unbounded-Medium',
              color: AppColors.mediumGreen,
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(fontFamily: 'Outfit-Medium'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => SignIn(userType: '')),
                );
              },
              child: Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.mediumGreen,
                  fontFamily: 'Outfit-Medium',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        );
      },
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete Account',
            style: TextStyle(
              fontFamily: 'Unbounded-Medium',
              color: AppColors.coral,
            ),
          ),
          content: Text(
            'Are you sure you want to delete your account? This action cannot be undone.',
            style: TextStyle(fontFamily: 'Outfit-Medium'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => SignIn(userType: '')),
                );
              },
              child: Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.coral,
                  fontFamily: 'Outfit-Medium',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        );
      },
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
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.userType == 'Plant Parent'
              ? 'Parent Profile Completion'
              : 'Sitter Profile Completion',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.lightGreen,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: AppColors.mediumGreen),
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog();
              } else if (value == 'delete') {
                _showDeleteAccountDialog();
              }
            },
            itemBuilder:
                (BuildContext context) => [
                  PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout,
                          color: AppColors.mediumGreen,
                          size: 20,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          'Logout',
                          style: TextStyle(fontFamily: 'Outfit-Medium'),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_forever,
                          color: AppColors.coral,
                          size: 20,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          'Delete Account',
                          style: TextStyle(fontFamily: 'Outfit-Medium'),
                        ),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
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
                          onTap: _pickImage,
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
                                      Icons.add,
                                      color: Colors.white,
                                      size: size.width * 0.05,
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
                                                  : selectedGenders.join(', '),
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
                                                      if (selectedGenders
                                                          .toSet()
                                                          .containsAll(
                                                            genderOptions.where(
                                                              (opt) =>
                                                                  opt !=
                                                                  "Select All",
                                                            ),
                                                          )) {
                                                        selectedGenders.clear();
                                                      } else {
                                                        selectedGenders.clear();
                                                        selectedGenders.addAll(
                                                          genderOptions.where(
                                                            (opt) =>
                                                                opt !=
                                                                "Select All",
                                                          ),
                                                        );
                                                      }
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
                                                    } else {
                                                      selectedGenders.remove(
                                                        option,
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
                                  border: Border.all(color: Colors.green[900]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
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
