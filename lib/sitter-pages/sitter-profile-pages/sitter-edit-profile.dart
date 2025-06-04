import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:flutter/services.dart';

class SitterEditProfile extends StatefulWidget {
  const SitterEditProfile({super.key});

  @override
  _SitterEditProfileState createState() => _SitterEditProfileState();
}

class _SitterEditProfileState extends State<SitterEditProfile> {
  bool isExpanded = false;
  bool isEditing = false;
  String? selectedGender;
  DateTime? selectedDate;

  TextEditingController nameController = TextEditingController();
  TextEditingController firstnameController = TextEditingController();
  TextEditingController lastnameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController dobController = TextEditingController();

  // Validation error states
  String? firstNameError;
  String? lastNameError;
  String? contactError;
  String? genderError;
  String? dobError;

  @override
  void initState() {
    super.initState();
    // Add listeners for real-time validation
    firstnameController.addListener(_validateFirstName);
    lastnameController.addListener(_validateLastName);
    contactController.addListener(_validateContact);
  }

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
      contactError = Validators.validatePhoneEnhanced(contactController.text);
    });
  }

  void _validateGender() {
    setState(() {
      genderError = selectedGender == null ? 'Please select a gender' : null;
    });
  }

  void _validateDOB() {
    setState(() {
      dobError = selectedDate == null ? 'Please select a date of birth' : null;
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
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        dobController.text = "${picked.day}/${picked.month}/${picked.year}";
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

  void saveChanges() {
    // Validate all fields before saving
    _validateFirstName();
    _validateLastName();
    _validateContact();
    _validateGender();
    _validateDOB();

    if (_isFormValid()) {
      setState(() {
        isEditing = false;
        isExpanded = false;
      });
      // TODO: Implement actual save functionality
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
                        : null),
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
                            'First Name *',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          CustomTextInput(
                            controller: firstnameController,
                            maxLines: 1,
                            placeholder: 'First Name',
                            keyboardType: TextInputType.text,
                            hasError: firstNameError != null,
                            errorText: firstNameError,
                            onChanged: (value) => _validateFirstName(),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            'Last Name *',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          CustomTextInput(
                            controller: lastnameController,
                            maxLines: 1,
                            placeholder: 'Last Name',
                            keyboardType: TextInputType.text,
                            hasError: lastNameError != null,
                            errorText: lastNameError,
                            onChanged: (value) => _validateLastName(),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            'Email *',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          CustomTextInput(
                            controller: emailController,
                            placeholder: 'Email',
                            keyboardType: TextInputType.emailAddress,
                            maxLines: 1,
                            readOnly: true,
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            'Contact Number *',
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
                            hasError: contactError != null,
                            errorText: contactError,
                            onChanged: (value) => _validateContact(),
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(10),
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            'Gender *',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                          ),
                          DropdownButtonFormField<String>(
                            menuMaxHeight: screenHeight * 0.2,
                            isExpanded: true,
                            dropdownColor: Colors.white,
                            value: selectedGender,
                            hint: Text(
                              'Gender',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                                fontFamily: 'Outfit-Thin',
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color:
                                      genderError != null
                                          ? AppColors.coral
                                          : Colors.green[900]!,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color:
                                      genderError != null
                                          ? AppColors.coral
                                          : Colors.green[900]!,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.03,
                                vertical: screenHeight * 0.015,
                              ),
                              errorText: genderError,
                            ),
                            items:
                                [
                                  "Male",
                                  "Female",
                                  "Transgender Male",
                                  "Transgender Female",
                                  "Non-Binary",
                                  "Gender not listed",
                                  "Prefer not to share",
                                ].map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(
                                      value,
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.black,
                                        fontFamily: 'Outfit-Thin',
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  );
                                }).toList(),
                            onChanged: (newValue) {
                              setState(() {
                                selectedGender = newValue;
                                _validateGender();
                              });
                            },
                            icon: Icon(Icons.expand_more, color: Colors.black),
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontFamily: 'Outfit-Thin',
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            'Date of Birth *',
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
                                border: Border.all(
                                  color:
                                      dobError != null
                                          ? AppColors.coral
                                          : Colors.green[900]!,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    dobController.text.isEmpty
                                        ? 'Select Date'
                                        : dobController.text,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color:
                                          dobController.text.isEmpty
                                              ? Colors.grey
                                              : Colors.black,
                                      fontFamily: 'Outfit-Thin',
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Icon(
                                    Icons.calendar_today,
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (dobError != null)
                            Padding(
                              padding: EdgeInsets.only(
                                left: screenWidth * 0.02,
                                top: screenHeight * 0.005,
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
                        ]
                        : [
                          Text(
                            'Name',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Light',
                            ),
                          ),
                          buildReadOnlyField("Full Name", nameController.text),
                          Text(
                            'Email',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Light',
                            ),
                          ),
                          buildReadOnlyField(
                            "Email Address",
                            emailController.text,
                          ),
                          Text(
                            'Contact Number',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Light',
                            ),
                          ),
                          buildReadOnlyField(
                            "Contact ",
                            contactController.text,
                          ),
                          Text(
                            'Gender',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Light',
                            ),
                          ),
                          buildReadOnlyField("Gender", genderController.text),
                          Text(
                            'Date of Birth',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Light',
                            ),
                          ),
                          buildReadOnlyField(
                            "Date of Birth",
                            dobController.text,
                          ),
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

  Widget buildReadOnlyField(String label, String value) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.001),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              fontFamily: 'Outfit-Light',
            ),
          ),
        ],
      ),
    );
  }
}
