import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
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
                    crossAxisAlignment: CrossAxisAlignment.center,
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
                        currentStep: 4,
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
                      SizedBox(height: screenHeight * 0.015),
                      if (widget.selectedSkills.isEmpty)
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                            border: Border.all(color: Colors.amber),
                          ),
                          child: Text(
                            'No services were selected in the previous screen. Please go back and select your services.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.amber[800],
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: widget.selectedSkills.length,
                        itemBuilder: (context, index) {
                          final skill = widget.selectedSkills[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: screenHeight * 0.02),
                              Text(
                                skill,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              // Row(r
                              //   children: [
                              //     Checkbox(
                              //       value: true,
                              //       onChanged: (value) {},
                              //       fillColor:
                              //           MaterialStateProperty.resolveWith<
                              //             Color
                              //           >((Set<MaterialState> states) {
                              //             return AppColors.lightGreen;
                              //           }),
                              //     ),
                              //     Text(
                              //       skill,
                              //       style: TextStyle(
                              //         fontSize: 18,
                              //         fontWeight: FontWeight.w500,
                              //         color: AppColors.darkGreen,
                              //       ),
                              //     ),
                              //   ],
                              // ),
                              SizedBox(height: screenHeight * 0.01),
                              Container(
                                margin: EdgeInsets.only(
                                  left: 16,
                                  right: 16,
                                  bottom: 16,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.05,
                                  ),
                                  border: Border.all(
                                    color: Color(0xFFE87461),
                                    width: 2,
                                  ),
                                ),
                                child: TextField(
                                  controller: skillRates[skill],
                                  keyboardType: TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20,
                                    fontFamily: 'Outfit-Regular',
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter service rate',
                                    hintStyle: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 18,
                                    ),
                                    prefixIcon: Padding(
                                      padding: EdgeInsets.only(
                                        left: 16,
                                        right: 8,
                                      ),
                                      child: Text(
                                        '\$',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    prefixIconConstraints: BoxConstraints(
                                      minWidth: 0,
                                      minHeight: 0,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: screenHeight * 0.02,
                                      horizontal: screenWidth * 0.05,
                                    ),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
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
                          fontSize: 16,
                          color: Colors.white,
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
                            SitterOnboarding(userType: widget.userType),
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
