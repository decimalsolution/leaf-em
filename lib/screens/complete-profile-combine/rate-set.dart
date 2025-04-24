import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class SetRate extends StatefulWidget {
  final String userType;
  final List<String> selectedSkills;

  const SetRate({
    super.key,
    required this.userType,
    this.selectedSkills = const [],
  });

  @override
  State<SetRate> createState() => _SetRateState();
}

class _SetRateState extends State<SetRate> {
  Map<String, TextEditingController> skillRates = {};

  @override
  void initState() {
    super.initState();
    for (String skill in widget.selectedSkills) {
      skillRates[skill] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in skillRates.values) {
      controller.dispose();
    }
    super.dispose();
  }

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
                      Text(
                        'Set Rate',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColors.lightGreen,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      ProgressDivider(
                        userType: widget.userType,
                        currentStep: 3,
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Center(
                        child: Text(
                          'Set Your Service Rates',
                          style: TextStyle(
                            fontSize: 24,
                            color: AppColors.mediumGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      if (widget.selectedSkills.isEmpty)
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber),
                          ),
                          child: Text(
                            'No services were selected in the previous screen. Please go back and select your services.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.amber[800],
                              fontFamily: 'Outfit-Regular',
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ...widget.selectedSkills
                          .map(
                            (skill) => Column(
                              children: [
                                SizedBox(height: screenHeight * 0.02),
                                Container(
                                  padding: EdgeInsets.all(screenWidth * 0.04),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                    border: Border.all(
                                      color: AppColors.lightGreen,
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        skill,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                      SizedBox(height: screenHeight * 0.01),
                                      Row(
                                        children: [
                                          Text(
                                            'USD',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.darkGreen,
                                            ),
                                          ),
                                          SizedBox(width: screenWidth * 0.02),
                                          Expanded(
                                            child: TextField(
                                              controller: skillRates[skill],
                                              keyboardType:
                                                  TextInputType.number,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 16,
                                                fontFamily: 'Outfit-Regular',
                                              ),
                                              decoration: InputDecoration(
                                                filled: true,
                                                fillColor: Colors.white,
                                                hintText: 'Set Your Rate',
                                                hintStyle: TextStyle(
                                                  color: Color(0xff6C6963),
                                                  fontSize: 16,
                                                  fontFamily: 'Outfit-Thin',
                                                ),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        screenWidth * 0.03,
                                                      ),
                                                  borderSide: BorderSide(
                                                    color: Color(0xFF304D0A),
                                                    width: 1,
                                                  ),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            screenWidth * 0.03,
                                                          ),
                                                      borderSide: BorderSide(
                                                        color: Color(
                                                          0xFF304D0A,
                                                        ),
                                                        width: 1,
                                                      ),
                                                    ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            screenWidth * 0.03,
                                                          ),
                                                      borderSide: BorderSide(
                                                        color: Color(
                                                          0xFF304D0A,
                                                        ),
                                                        width: 1,
                                                      ),
                                                    ),
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                      horizontal:
                                                          screenWidth * 0.03,
                                                      vertical:
                                                          screenHeight * 0.015,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                      SizedBox(height: screenHeight * 0.03),
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                          border: Border.all(
                            color: AppColors.lightGreen,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Setting competitive rates will help you attract more clients. Consider your experience level and local market rates when determining your prices.',
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 14,
                            fontFamily: 'Outfit-Regular',
                          ),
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
                bool hasRate =
                    widget.selectedSkills.isEmpty ||
                    skillRates.values.any(
                      (controller) => controller.text.isNotEmpty,
                    );
                if (!hasRate) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Please set at least one service rate',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Outfit-Regular',
                        ),
                      ),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            AddresstoCompleteProfile(userType: widget.userType),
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
