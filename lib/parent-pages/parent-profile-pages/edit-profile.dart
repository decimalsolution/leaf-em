import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/bloc/user/user_event.dart';

class EditProfileWidget extends StatefulWidget {
  const EditProfileWidget({super.key});

  @override
  _EditProfileWidgetState createState() => _EditProfileWidgetState();
}

class _EditProfileWidgetState extends State<EditProfileWidget> {
  bool isExpanded = false;
  bool isEditing = false;
  DateTime? selectedDate;

  TextEditingController nameController = TextEditingController();
  TextEditingController firstnameController = TextEditingController();
  TextEditingController lastnameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController dobController = TextEditingController();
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

  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final state = context.read<UserBloc>().state;

    if (state is UserLoaded && state.user.email != null) {
      User user = state.user;
      nameController.text = "${user.firstName} ${user.lastName}";
      firstnameController.text = user.firstName ?? "";
      lastnameController.text = user.lastName ?? "";
      emailController.text = user.email ?? "";
      contactController.text = user.phoneNumber ?? "";
      genderController.text = user.gender?.join(', ') ?? "";
      selectedGenders = user.gender ?? [];
      dobController.text =
          user.dateOfBirth != null
              ? DateFormat('yyyy-MM-dd').format(user.dateOfBirth!)
              : "";
      selectedDate = user.dateOfBirth;
    }
  }

  void toggleExpand() {
    setState(() {
      if (isEditing) {
        return;
      }
      isExpanded = !isExpanded;
    });
  }

  void startEditing() {
    setState(() {
      isEditing = true;
    });
  }

  void cancelEditing() {
    setState(() {
      isEditing = false;
    });
  }

  void saveChanges() async {
    // Prepare profile data
    final profileData = {
      'first_name': firstnameController.text.trim(),
      'last_name': lastnameController.text.trim(),
      'phone_number': contactController.text.trim(),
      'gender': selectedGenders.where((g) => g != "Select All").toList(),
      'date_of_birth': DateFormat('yyyy-MM-dd').format(selectedDate!),
    };

    if (contactController.text.trim().isEmpty) {
      profileData.remove('phone_number');
    }

    final result = await _authService.updateProfile(profileData);
    if (result['success'] == true && result['data'] != null) {
      // Update user state
      final updatedUser = User.fromJson(result['data']);
      if (mounted) {
        context.read<UserBloc>().add(SetUser(updatedUser));
        setState(() {
          isEditing = false;
          isExpanded = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Profile updated successfully'),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to update profile'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          ListTile(
            title: GestureDetector(
              onTap: toggleExpand,
              child: Text(
                isEditing ? "Edit Profile Information" : "Profile Information",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            trailing:
                isExpanded && !isEditing
                    ? TextButton(
                      onPressed: startEditing,
                      child: Text(
                        "Edit",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          fontFamily: 'Outfit-Light',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    )
                    : (!isExpanded
                        ? IconButton(
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            size: screenWidth * 0.06,
                          ),
                          onPressed: toggleExpand,
                        )
                        : SizedBox()),
          ),
          if (isExpanded)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.03,
                vertical: screenHeight * 0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: screenHeight * 0.01,
                children:
                    isEditing
                        ? [
                          Text(
                            'First Name',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          CustomTextInput(
                            controller: firstnameController,
                            placeholder: 'First Name',
                            maxLines: 1,
                            keyboardType: TextInputType.text,
                          ),
                          Text(
                            'Last Name',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          CustomTextInput(
                            controller: lastnameController,
                            placeholder: 'Last Name',
                            maxLines: 1,
                            keyboardType: TextInputType.text,
                          ),
                          Text(
                            'Email',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          CustomTextInput(
                            controller: emailController,
                            placeholder: 'Email',
                            maxLines: 1,
                            keyboardType: TextInputType.emailAddress,
                            enabled: false,
                          ),
                          Text(
                            'Contact Number',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          CustomTextInput(
                            controller: contactController,
                            placeholder: 'Contact Number',
                            maxLines: 1,
                            keyboardType: TextInputType.phone,
                          ),
                          Text(
                            'Gender',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                isGenderDropdownOpen = !isGenderDropdownOpen;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.03,
                                vertical: screenHeight * 0.015,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.darkGreen),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.03,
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
                                maxHeight: screenHeight * 0.15,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppColors.darkGreen),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.03,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: screenWidth * 0.01,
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
                                        horizontal: screenWidth * 0.03,
                                      ),
                                      child: Row(
                                        children: [
                                          Checkbox(
                                            value: isSelected,
                                            activeColor: AppColors.mediumGreen,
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
                                          SizedBox(width: screenWidth * 0.01),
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
                          Text(
                            'Date of Birth',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                vertical: screenHeight * 0.015,
                                horizontal: screenWidth * 0.03,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.green[900]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    selectedDate == null
                                        ? "Birth Date"
                                        : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black,
                                      fontFamily: 'Outfit-Thin',
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    color: Colors.black54,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ]
                        : [
                          buildReadOnlyField("Full Name", nameController.text),
                          buildReadOnlyField("Email", emailController.text),
                          buildReadOnlyField(
                            "Contact Number",
                            contactController.text,
                          ),
                          buildReadOnlyField(
                            selectedGenders.length > 1 ? 'Genders' : 'Gender',
                            selectedGenders,
                          ),
                          buildReadOnlyField("Date of Birth", selectedDate),
                          SizedBox(height: screenHeight * 0.01),
                        ],
              ),
            ),
          if (isEditing)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.01,
                vertical: screenHeight * 0.01,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: cancelEditing,
                    child: Text(
                      "CANCEL",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.darkGray,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: saveChanges,
                    child: Text(
                      "SAVE CHANGES",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.darkGreen,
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

  Widget buildReadOnlyField(String label, dynamic value) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.001),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.gray,
                    fontFamily: 'Outfit-Light',
                  ),
                ),
                SizedBox(height: screenHeight * 0.003),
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
                      ? DateFormat('MMM dd, yyyy').format(value)
                      : "No Data",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    fontFamily: 'Outfit-Light',
                  ),
                ),
              ],
            ),
          ),
          // Text(
          //   value,
          //   style: TextStyle(
          //     fontWeight: FontWeight.w900,
          //     fontSize: 18,
          //     fontFamily: 'Outfit-Medium',
          //   ),
          // ),
        ],
      ),
    );
  }
}
