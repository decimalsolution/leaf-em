// import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/complete-profile-combine/sitter-background.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
// import 'package:leaf_em/widgets/radial-stepper.dart';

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
      currentStep = 2;
      totalSteps = 4;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.05,
                    vertical: screenHeight * 0.02,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          // RadialStepper(
                          //   currentStep: currentStep,
                          //   totalSteps: totalSteps,
                          //   size: 55,
                          //   progressColor: Color(0xFF76AF2A),
                          //   backgroundColor: Colors.grey,
                          //   textStyle: TextStyle(
                          //     fontSize: 12,
                          //     fontWeight: FontWeight.bold,
                          //   ),
                          // ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.013),
                      ProgressDivider(
                        userType: widget.userType,
                        currentStep: 2,
                      ),
                      SizedBox(height: screenHeight * 0.03),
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
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: screenHeight * 0.02),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SizedBox(width: screenWidth * 0.01),
                                Text(
                                  '*',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 20,
                                  ),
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
                            SizedBox(height: screenHeight * 0.02),
                            CustomTextInput(
                              placeholder: 'Enter Address*',
                              keyboardType: TextInputType.text,
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            CustomTextInput(
                              placeholder: 'Enter Location (Home/Office)*',
                              keyboardType: TextInputType.text,
                            ),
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
                            SizedBox(height: screenHeight * 0.02),
                            CustomTextInput(
                              placeholder: 'Enter City*',
                              keyboardType: TextInputType.text,
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            CustomTextInput(
                              placeholder: 'Enter Zip Code*',
                              keyboardType: TextInputType.number,
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            if (widget.userType == 'Plant Parent') ...[
                              CustomTextInput(
                                placeholder: 'Apartment Number',
                                controller: apartmentNumberController,
                                keyboardType: TextInputType.number,
                              ),
                              SizedBox(height: screenHeight * 0.015),
                              Padding(
                                padding: EdgeInsets.only(
                                  left: screenWidth * 0.01,
                                ),
                                child: Align(
                                  alignment: Alignment.topLeft,
                                  child: Text(
                                    'Entry Instructions',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.015),
                              TextField(
                                controller: entryInstructionsController,
                                maxLines: 4,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 18,
                                  fontFamily: 'Outfit',
                                  fontWeight: FontWeight.w900,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText:
                                      'Let your sitter know how to get into your home/office. Please include any gate codes, alarm codes, key locations, or anything else that will help them get in.',
                                  hintStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 18,
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w900,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.003,
                                    ),
                                    borderSide: BorderSide(
                                      color: Color(0xFF304D0A),
                                      width: screenWidth * 0.003,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.05,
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
                            SizedBox(height: screenHeight * 0.1),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              left: screenWidth * 0.05,
              right: screenWidth * 0.05,
              bottom:
                  isKeyboardVisible ? screenHeight * 0.02 : screenHeight * 0.02,
              top: screenHeight * 0.02,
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
                        return SitterBackground(userType: widget.userType);
                      },
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
