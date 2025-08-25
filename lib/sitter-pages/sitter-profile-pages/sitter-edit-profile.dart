import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/intl_phone_input.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/utils/phone_utils.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:flutter/services.dart';

class SitterEditProfile extends StatefulWidget {
  const SitterEditProfile({super.key});

  @override
  _SitterEditProfileState createState() => _SitterEditProfileState();
}

class _SitterEditProfileState extends State<SitterEditProfile> {
  bool isExpanded = true;
  bool isEditing = false;
  DateTime? selectedDate;
  bool isGenderDropdownOpen = false;
  List<String> selectedGenders = [];
  bool isLoading = false;
  // bool isGenderDropdownOpen = false;

  TextEditingController nameController = TextEditingController();
  TextEditingController firstnameController = TextEditingController();
  TextEditingController lastnameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  PhoneNumber? phoneNumber;
  // List<String> selectedGenders = [];
  // final genderOptions = [
  //   "Select All",
  //   "Male",
  //   "Female",
  //   "Transgender Male",
  //   "Transgender Female",
  //   "Non-Binary",
  //   "Gender not listed",
  //   "Prefer not to share",
  // ];

  @override
  void initState() {
    super.initState();

    super.initState();
    // Add listeners for real-time validation
    firstnameController.addListener(_validateFirstName);
    lastnameController.addListener(_validateLastName);
    contactController.addListener(_validateContact);

    final state = context.read<UserBloc>().state;
    if (state is UserLoaded && state.user.email != null) {
      final user = state.user;
      nameController.text = "${user.firstName} ${user.lastName}";
      firstnameController.text = user.firstName ?? "";
      lastnameController.text = user.lastName ?? "";
      emailController.text = user.email ?? "";
      contactController.text = user.phoneNumber ?? "";
      if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
        phoneNumber = PhoneNumber(phoneNumber: user.phoneNumber);
      }
      genderController.text = user.gender?.join(', ') ?? "";
      selectedGenders = user.gender ?? [];
      if (user.dateOfBirth != null) {
        selectedDate = user.dateOfBirth;
        dobController.text =
            "${user.dateOfBirth!.month}/${user.dateOfBirth!.day}/${user.dateOfBirth!.year}";
      } else {
        dobController.text = "";
      }
    }
  }

  // Validation error states
  String? firstNameError;
  String? lastNameError;
  String? contactError;
  String? genderError;
  String? dobError;

  // @override
  // void initState() {
  //   super.initState();
  //   // Add listeners for real-time validation
  //   firstnameController.addListener(_validateFirstName);
  //   lastnameController.addListener(_validateLastName);
  //   contactController.addListener(_validateContact);
  // }

  @override
  void dispose() {
    firstnameController.dispose();
    lastnameController.dispose();
    emailController.dispose();
    contactController.dispose();
    genderController.dispose();
    dobController.dispose();
    super.dispose();
  }

  void _validateFirstName() {
    setState(() {
      firstNameError = Validators.validateFristname(firstnameController.text);
    });
  }

  void _validateLastName() {
    setState(() {
      lastNameError = Validators.validateLastname(lastnameController.text);
    });
  }

  void _validateContact() {
    setState(() {
      contactError = Validators.validateInternationalPhone(phoneNumber);
    });
  }

  void _validateGender() {
    setState(() {
      genderError =
          selectedGenders.isEmpty ? 'Please select at least one gender' : null;
    });
  }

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

  bool _isFormValid() {
    return firstNameError == null &&
        lastNameError == null &&
        contactError == null &&
        genderError == null &&
        dobError == null;
  }

  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          selectedDate ?? DateTime.now().subtract(Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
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
        dobController.text = "${picked.month}/${picked.day}/${picked.year}";
        _validateDOB();
      });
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
      // Reset validation errors
      firstNameError = null;
      lastNameError = null;
      contactError = null;
      genderError = null;
      dobError = null;
    });
  }

  void saveChanges() async {
    // Validate all fields before saving
    _validateFirstName();
    _validateLastName();
    _validateContact();
    _validateGender();
    _validateDOB();

    if (_isFormValid()) {
      setState(() {
        isLoading = true;
      });

      try {
        final profileData = {
          'first_name': firstnameController.text.trim(),
          'last_name': lastnameController.text.trim(),
          'phone_number': PhoneUtils.removeUSCountryCode(
            phoneNumber?.phoneNumber ?? '',
          ),
          'gender': selectedGenders.where((g) => g != "Select All").toList(),
          'date_of_birth':
              selectedDate != null
                  ? "${selectedDate!.year.toString().padLeft(4, '0')}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}"
                  : null,
        };
        if (phoneNumber?.phoneNumber == null ||
            phoneNumber!.phoneNumber!.isEmpty) {
          profileData.remove('phone_number');
        }
        final AuthService _authService = AuthService();
        final result = await _authService.updateProfile(profileData);

        if (result['success'] == true && result['data'] != null) {
          final updatedUser = User.fromJson(result['data']);
          if (mounted) {
            context.read<UserBloc>().add(SetUser(updatedUser));
            setState(() {
              isEditing = false;
              isExpanded = false;
            });
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Profile updated successfully',
              ),
              backgroundColor: AppColors.darkGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'Failed to update profile'),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('An error occurred: ${e.toString()}'),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.02,
        vertical: screenHeight * 0.01,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: AppColors.darkGreen.withOpacity(0.05),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.person_outline,
                  color: AppColors.darkGreen,
                  size: screenWidth * 0.06,
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: GestureDetector(
                    onTap: toggleExpand,
                    child: Text(
                      isEditing
                          ? "Edit Profile Information"
                          : "Profile Information",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                ),
                if (isExpanded && !isEditing)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: IconButton(
                        onPressed: startEditing,
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                        icon: Icon(
                          Icons.edit_outlined,
                          color: AppColors.darkGreen,
                          size: screenWidth * 0.04,
                        ),
                        tooltip: 'Edit Profile',
                      ),
                    ),
                  ),
                if (!isExpanded)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          size: screenWidth * 0.04,
                          color: AppColors.darkGreen,
                        ),
                        onPressed: toggleExpand,
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                        tooltip: 'Expand Profile',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isExpanded)
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                    isEditing
                        ? [
                          _buildEditFormField(
                            'First Name *',
                            CustomTextInput(
                              controller: firstnameController,
                              maxLines: 1,
                              placeholder: 'First Name',
                              keyboardType: TextInputType.text,
                              hasError: firstNameError != null,
                              errorText: firstNameError,
                              onChanged: (value) => _validateFirstName(),
                            ),
                            screenHeight,
                          ),
                          _buildEditFormField(
                            'Last Name *',
                            CustomTextInput(
                              controller: lastnameController,
                              maxLines: 1,
                              placeholder: 'Last Name',
                              keyboardType: TextInputType.text,
                              hasError: lastNameError != null,
                              errorText: lastNameError,
                              onChanged: (value) => _validateLastName(),
                            ),
                            screenHeight,
                          ),
                          _buildEditFormField(
                            'Email *',
                            CustomTextInput(
                              controller: emailController,
                              placeholder: 'Email',
                              keyboardType: TextInputType.emailAddress,
                              maxLines: 1,
                              enabled: false,
                              readOnly: true,
                            ),
                            screenHeight,
                          ),
                          _buildEditFormField(
                            'Contact Number *',
                            IntlPhoneInput(
                              controller: contactController,
                              hintText: 'Contact Number',
                              hasError: contactError != null,
                              errorText: contactError,
                              initialValue: phoneNumber?.phoneNumber,
                              onInputChanged: (PhoneNumber number) {
                                phoneNumber = number;
                                _validateContact();
                              },
                            ),
                            screenHeight,
                          ),
                          _buildGenderField(screenHeight, screenWidth),
                          _buildDateField(screenHeight, screenWidth),
                        ]
                        : [
                          buildReadOnlyField(
                            "Full Name",
                            nameController.text,
                            false,
                          ),
                          buildReadOnlyField(
                            "Email",
                            emailController.text,
                            false,
                          ),
                          buildReadOnlyField(
                            "Contact Number",
                            contactController.text,
                            false,
                          ),
                          buildReadOnlyField(
                            selectedGenders.length > 1 ? 'Genders' : 'Gender',
                            selectedGenders,
                            false,
                          ),
                          buildReadOnlyField(
                            "Date of Birth",
                            selectedDate,
                            true,
                          ),
                          SizedBox(height: screenHeight * 0.01),
                        ],
              ),
            ),
          if (isEditing)
            Container(
              padding: EdgeInsets.all(screenWidth * 0.04),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.05),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.darkGray),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextButton(
                      onPressed: isLoading ? null : cancelEditing,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.01,
                        ),
                      ),
                      child: Text(
                        "CANCEL",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          fontFamily: 'Outfit-Bold',
                          color:
                              isLoading
                                  ? AppColors.darkGray.withOpacity(0.5)
                                  : AppColors.darkGray,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.darkGreen, AppColors.mediumGreen],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextButton(
                      onPressed: isLoading ? null : saveChanges,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.01,
                        ),
                      ),
                      child:
                          isLoading
                              ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "SAVING...",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Bold',
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              )
                              : Text(
                                "SAVE CHANGES",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Bold',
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
    );
  }

  Widget _buildEditFormField(String label, Widget field, double screenHeight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        field,
        SizedBox(height: screenHeight * 0.02),
      ],
    );
  }

  Widget _buildGenderField(double screenHeight, double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender *',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        GestureDetector(
          onTap: () {
            setState(() {
              isGenderDropdownOpen = !isGenderDropdownOpen;
            });
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenHeight * 0.018,
            ),
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    genderError != null ? AppColors.coral : AppColors.darkGreen,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                  .where((gender) => gender != "Select All")
                                  .join(', '),
                          style: TextStyle(
                            fontSize: 16,
                            color:
                                selectedGenders.isEmpty
                                    ? Colors.grey[600]
                                    : Colors.black,
                            fontFamily: 'Outfit-Regular',
                            fontWeight: FontWeight.w500,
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
                  color: AppColors.darkGreen,
                ),
              ],
            ),
          ),
        ),
        if (isGenderDropdownOpen)
          Container(
            margin: EdgeInsets.only(top: screenHeight * 0.005),
            constraints: BoxConstraints(maxHeight: screenHeight * 0.2),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.darkGreen, width: 1.5),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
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
                final isSelected =
                    option == "Select All"
                        ? genderOptions
                            .where((opt) => opt != "Select All")
                            .every((opt) => selectedGenders.contains(opt))
                        : selectedGenders.contains(option);
                return InkWell(
                  onTap: () {
                    setState(() {
                      if (option == "Select All") {
                        if (genderOptions
                            .where((opt) => opt != "Select All")
                            .every((opt) => selectedGenders.contains(opt))) {
                          selectedGenders.clear();
                        } else {
                          selectedGenders.clear();
                          selectedGenders.addAll(genderOptions);
                        }
                        isGenderDropdownOpen = false;
                      } else {
                        if (isSelected) {
                          selectedGenders.remove(option);
                          selectedGenders.remove("Select All");
                        } else {
                          selectedGenders.add(option);
                          // Check if all non-Select All options are selected
                          if (genderOptions
                              .where((opt) => opt != "Select All")
                              .every((opt) => selectedGenders.contains(opt))) {
                            selectedGenders.add("Select All");
                          }
                        }
                      }
                      _validateGender();
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                      vertical: screenHeight * 0.01,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? AppColors.darkGreen.withOpacity(0.1)
                              : null,
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: isSelected,
                          activeColor: AppColors.darkGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: (bool? value) {
                            setState(() {
                              if (option == "Select All") {
                                if (value == true) {
                                  selectedGenders.clear();
                                  selectedGenders.addAll(
                                    genderOptions.where(
                                      (opt) => opt != "Select All",
                                    ),
                                  );
                                  isGenderDropdownOpen = false;
                                } else {
                                  selectedGenders.clear();
                                  isGenderDropdownOpen = false;
                                }
                              } else {
                                if (value == true) {
                                  if (!selectedGenders.contains(option)) {
                                    selectedGenders.add(option);
                                  }
                                } else {
                                  selectedGenders.remove(option);
                                }
                              }
                              _validateGender();
                            });
                          },
                        ),
                        SizedBox(width: screenWidth * 0.03),
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black,
                              fontFamily: 'Outfit-Regular',
                              fontWeight: FontWeight.w500,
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
        if (genderError != null)
          Padding(
            padding: EdgeInsets.only(
              left: screenWidth * 0.02,
              top: screenHeight * 0.008,
            ),
            child: Text(
              genderError!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
        SizedBox(height: screenHeight * 0.02),
      ],
    );
  }

  Widget _buildDateField(double screenHeight, double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date of Birth *',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        GestureDetector(
          onTap: () => _selectDate(context),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.018,
              horizontal: screenWidth * 0.04,
            ),
            decoration: BoxDecoration(
              border: Border.all(
                color: dobError != null ? AppColors.coral : AppColors.darkGreen,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dobController.text.isEmpty
                      ? 'Select Date'
                      : dobController.text,
                  style: TextStyle(
                    fontSize: 16,
                    color:
                        dobController.text.isEmpty
                            ? Colors.grey[600]
                            : Colors.black,
                    fontFamily: 'Outfit-Regular',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (dobError != null)
          Padding(
            padding: EdgeInsets.only(
              left: screenWidth * 0.02,
              top: screenHeight * 0.008,
            ),
            child: Text(
              dobError!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
      ],
    );
  }

  Widget buildReadOnlyField(String label, dynamic value, bool isLast) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Container(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.gray,
              fontFamily: 'Outfit-Medium',
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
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
                ? "${value.month}/${value.day}/${value.year}"
                : "No Data",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              fontFamily: 'Outfit-Regular',
              color: Colors.black,
            ),
          ),
          if (!isLast) SizedBox(height: screenHeight * 0.025),
        ],
      ),
    );
  }
}
