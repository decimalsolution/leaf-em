import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/multiple-selection-field.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
// import 'package:leaf_em/widgets/radial-stepper.dart';

class SitterBackground extends StatefulWidget {
  final String userType;

  const SitterBackground({super.key, required this.userType});

  @override
  _SitterBackgroundState createState() => _SitterBackgroundState();
}

class _SitterBackgroundState extends State<SitterBackground> {
  final TextEditingController sitterBioController = TextEditingController();
  final TextEditingController sitterExperienceController =
      TextEditingController();
  List<String> selectedSkills = [];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Add Biography',
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColors.lightGreen,
                              fontFamily: 'Outfit-Bold',
                            ),
                          ),
                          // RadialStepper(
                          //   currentStep: 3,
                          //   totalSteps: 4,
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
                      SizedBox(height: screenHeight * 0.015),
                      ProgressDivider(
                        userType: widget.userType,
                        currentStep: 3,
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Center(
                        child: Text(
                          'Personal Information',
                          style: TextStyle(
                            fontSize: 24,
                            color: AppColors.mediumGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.start,
                          //   children: [
                          //     Text(
                          //       'Biography',
                          //       style: TextStyle(
                          //         fontSize: 18,
                          //         fontWeight: FontWeight.w600,
                          //       ),
                          //     ),
                          //     Text(
                          //       ' *',
                          //       style: TextStyle(
                          //         color: Colors.red,
                          //         fontSize: 18,
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          SizedBox(height: screenHeight * 0.01),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.01,
                            ),
                            child: TextField(
                              controller: sitterBioController,
                              maxLines: 4,
                              maxLength: 500,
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
                                    'Write a brief bio about your experience with plants.',
                                hintStyle: TextStyle(
                                  color: Color(0xff6C6963),
                                  fontSize: 18,
                                  fontFamily: 'Outfit-Thin',
                                ),
                                border: OutlineInputBorder(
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
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.03,
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFF304D0A),
                                    width: screenWidth * 0.003,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.start,
                          //   children: [
                          //     Text(
                          //       'Years of Experience',
                          //       style: TextStyle(
                          //         fontSize: 16,
                          //         fontWeight: FontWeight.w600,
                          //       ),
                          //     ),
                          //     Text(
                          //       ' *',
                          //       style: TextStyle(
                          //         color: Colors.red,
                          //         fontSize: 18,
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          CustomTextInput(
                            placeholder: 'Enter years of experience (e.g. 3)',
                            maxLines: 1,
                            controller: sitterExperienceController,
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: screenHeight * 0.03),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.start,
                          //   children: [
                          //     Text(
                          //       'Select Skills',
                          //       style: TextStyle(
                          //         fontSize: 18,
                          //         fontWeight: FontWeight.w600,
                          //       ),
                          //     ),
                          //     Text(
                          //       ' *',
                          //       style: TextStyle(
                          //         color: Colors.red,
                          //         fontSize: 18,
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          MultipleSelectionField(
                            hintText: 'Select Skills',
                            items: [
                              'Watering',
                              'Pruning',
                              'Repotting',
                              'Pest Control',
                              'Fertilizing',
                              'Indoor Plants',
                              'Outdoor Plants',
                              'Plant Identification',
                            ],
                            selectedItems: [],
                            onChanged: (value) {
                              setState(() {
                                selectedSkills = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                    // ],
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
                // if (widget.userType == 'Plant Sitter') {
                //   if (sitterBioController.text.isEmpty ||
                //       sitterExperienceController.text.isEmpty ||
                //       selectedSkills.isEmpty) {
                //     ScaffoldMessenger.of(context).showSnackBar(
                //       SnackBar(
                //         content: Text('Please fill in all fields'),
                //       ),
                //     );
                //     return;
                //   }
                // }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return SitterOnboarding(userType: '');
                    },
                  ),
                );
              },
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
        ],
      ),
    );
  }
}
