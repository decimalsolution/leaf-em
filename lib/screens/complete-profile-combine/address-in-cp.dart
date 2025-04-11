import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/add-service-area-cp.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class AddresstoCompleteProfile extends StatefulWidget {
  final String userType;
  const AddresstoCompleteProfile({super.key, required this.userType});

  @override
  State<AddresstoCompleteProfile> createState() =>
      _AddresstoCompleteProfileState();
}

class _AddresstoCompleteProfileState extends State<AddresstoCompleteProfile> {
  final TextEditingController apartmentNumberController =
      TextEditingController();
  final TextEditingController entryInstructionsController =
      TextEditingController();

  late int currentStep;
  late int totalSteps;

  @override
  void initState() {
    super.initState();
    if (widget.userType == 'Plant Parent') {
      currentStep = 2;
      totalSteps = 2;
    } else {
      currentStep = 3;
      totalSteps = 7;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.05,
                  vertical: screenHeight * 0.02,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.userType == 'Plant Parent'
                              ? 'Add Parent Address'
                              : 'Add Sitter Address',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.lightGreen,
                            fontFamily: 'Outfit-Bold',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    ProgressDivider(
                      userType: widget.userType,
                      currentStep: widget.userType == 'Plant Parent' ? 2 : 3,
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Center(
                      child: Text(
                        widget.userType == 'Plant Parent'
                            ? 'Add Parent Address'
                            : 'Add Sitter Address',
                        style: TextStyle(
                          fontSize: 24,
                          color: AppColors.mediumGreen,
                          fontFamily: 'Unbounded-Medium',
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '*',
                              style: TextStyle(color: Colors.red, fontSize: 20),
                            ),
                            Text(
                              'Indicates a required field',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                                fontFamily: 'Outfit-Medium',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter Address*',
                          maxLines: 1,
                          keyboardType: TextInputType.text,
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter Location (Home/Office)*',
                          maxLines: 1,
                          keyboardType: TextInputType.text,
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        CustomSearchableDropdown(
                          hintText: 'Select States*',
                          items: [
                            'Alabama',
                            'Alaska',
                            'Arizona',
                            'Arkansas',
                            'California',
                            'Colorado',
                            'Connecticut',
                            'Delaware',
                            'Florida',
                            'Georgia',
                            'Hawaii',
                            'Idaho',
                            'Illinois',
                            'Indiana',
                            'Iowa',
                            'Kansas',
                            'Kentucky',
                            'Louisiana',
                            'Maine',
                            'Maryland',
                            'Massachusetts',
                            'Michigan',
                            'Minnesota',
                            'Mississippi',
                            'Missouri',
                            'Montana',
                            'Nebraska',
                            'Nevada',
                            'New Hampshire',
                            'New Jersey',
                            'New Mexico',
                            'New York',
                            'North Carolina',
                            'North Dakota',
                            'Ohio',
                            'Oklahoma',
                            'Oregon',
                            'Pennsylvania',
                            'Rhode Island',
                            'South Carolina',
                            'South Dakota',
                            'Tennessee',
                            'Texas',
                            'Utah',
                            'Vermont',
                            'Virginia',
                            'Washington',
                            'West Virginia',
                            'Wisconsin',
                            'Wyoming',
                          ],
                          selectedItems: [],
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter City*',
                          maxLines: 1,
                          keyboardType: TextInputType.text,
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter Zip Code*',
                          maxLines: 1,
                          keyboardType: TextInputType.number,
                        ),
                        if (widget.userType == 'Plant Parent') ...[
                          SizedBox(height: screenHeight * 0.015),
                          CustomTextInput(
                            placeholder: 'Apartment Number',
                            maxLines: 1,
                            controller: apartmentNumberController,
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          Text(
                            'Entry Instructions',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          TextField(
                            controller: entryInstructionsController,
                            maxLines: 3,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontFamily: 'Outfit-Thin',
                              fontWeight: FontWeight.w900,
                            ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              hintText:
                                  'Let your sitter know how to get into your home/office...',
                              hintStyle: TextStyle(
                                color: Color(0xff6C6963),
                                fontSize: 18,
                                fontFamily: 'Outfit-Thin',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: Color(0xFF304D0A),
                                  width: screenWidth * 0.003,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: Color(0xFF304D0A),
                                  width: screenWidth * 0.003,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: Color(0xFF304D0A),
                                  width: screenWidth * 0.003,
                                ),
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: screenHeight * 0.03),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: screenWidth * 0.05,
                right: screenWidth * 0.05,
                bottom:
                    MediaQuery.of(context).viewInsets.bottom > 0
                        ? screenHeight * 0.02
                        : screenHeight * 0.02,
                // top: screenHeight * 0.02,
              ),
              child: CustomButton(
                text: 'NEXT',
                onPressed: () {
                  if (widget.userType == 'Plant Parent') {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        final double screenWidth =
                            MediaQuery.of(context).size.width;
                        final double screenHeight =
                            MediaQuery.of(context).size.height;
                        return AlertDialog(
                          contentPadding: const EdgeInsets.all(16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          backgroundColor: Colors.white,
                          title: Column(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: screenWidth * 0.135,
                              ),
                              SizedBox(height: 8.0),
                              Text(
                                "Success",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          content: Text(
                            "You've Completed Your Profile Successfully!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          actions: [
                            Center(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => MainScreen(
                                            userType: widget.userType,
                                            initialIndex: 2,
                                          ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFFC45632),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.2,
                                    vertical: screenHeight * 0.015,
                                  ),
                                ),
                                child: Text(
                                  'OK',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return AddServiceAreaCP();
                        },
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
