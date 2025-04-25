import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quiz.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class AddBankAccount extends StatefulWidget {
  final String userType;
  const AddBankAccount({super.key, required this.userType});

  @override
  State<AddBankAccount> createState() => _AddBankAccountState();
}

class _AddBankAccountState extends State<AddBankAccount> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add New Bank Account',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.lightGreen,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => Quiz(userType: ''),
                        ),
                      );
                    },
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.lightGreen,
                        fontFamily: 'Outfit-Bold',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.015,
              ),
              child: ProgressDivider(userType: widget.userType, currentStep: 6),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SizedBox(height: screenHeight * 0.05),
                    // Image.asset(
                    //   'assets/images/plants.png',
                    //   height: screenHeight * 0.25,
                    // ),
                    // SizedBox(height: screenHeight * 0.02),
                    Center(
                      child: Text(
                        "You haven't added a bank \n account yet!",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Unbounded-Bold',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Add your bank details',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Bank Name',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit',
                          color: AppColors.darkGray,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    CustomTextInput(
                      placeholder: 'e.g. Bank Of America',
                      maxLines: 1,
                      keyboardType: TextInputType.text,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Name on Account',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit',
                          color: AppColors.darkGray,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    CustomTextInput(
                      placeholder: 'e.g. Tom Harris',
                      maxLines: 1,
                      keyboardType: TextInputType.text,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Account Number',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit',
                          color: AppColors.darkGray,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    CustomTextInput(
                      placeholder: 'XXXX XXXX XXXX XXXX',
                      maxLines: 1,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Routing Number',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit',
                          color: AppColors.darkGray,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    CustomTextInput(
                      placeholder: 'XXXXXXXX',
                      maxLines: 1,
                      keyboardType: TextInputType.text,
                    ),
                    // SizedBox(height: screenHeight * 0.02),
                    // SizedBox(height: screenHeight * 0.02),
                    // Center(
                    //   child: InkWell(
                    //     onTap: () {
                    //       Navigator.of(context).push(
                    //         MaterialPageRoute(
                    //           builder:
                    //               (context) => Quiz(userType: widget.userType),
                    //         ),
                    //       );
                    //     },
                    //     child: Text(
                    //       'NEXT',
                    //       style: TextStyle(
                    //         color: AppColors.coral,
                    //         decoration: TextDecoration.underline,
                    //         decorationColor: AppColors.coral,
                    //         decorationThickness: 2,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.03,
                vertical: screenHeight * 0.02,
              ),
              child: CustomButton(
                text: 'FINISH',
                onPressed: () {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (context) => AlertDialog(
                          contentPadding: EdgeInsets.all(screenWidth * 0.05),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.05,
                            ),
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
                            "You've Completed Your Profile Successfully take the Quiz to Complete Your Account Setup!",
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
                                      builder: (context) => Quiz(userType: ''),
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
                                  'TAKE QUIZ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                  );
                  // Navigator.of(context).push(
                  //   MaterialPageRoute(
                  //     builder: (context) => Quiz(userType: widget.userType),
                  //   ),
                  // );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
