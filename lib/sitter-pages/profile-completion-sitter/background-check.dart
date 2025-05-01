import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
// import 'package:leaf_em/sitter-pages/profile-completion-sitter/add-bank-account.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-screen.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
// import 'package:leaf_em/widgets/radial-stepper.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SitterOnboarding extends StatefulWidget {
  final String userType;

  const SitterOnboarding({super.key, required this.userType});

  @override
  _SitterOnboardingState createState() => _SitterOnboardingState();
}

class _SitterOnboardingState extends State<SitterOnboarding> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Background Check',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.lightGreen,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                  // InkWell(
                  //   onTap: () {
                  //     Navigator.of(context).push(
                  //       MaterialPageRoute(
                  //         builder:
                  //             (context) =>
                  //                 AddBankAccount(userType: widget.userType),
                  //       ),
                  //     );
                  //   },
                  //   child: Text(
                  //     'Skip',
                  //     style: TextStyle(
                  //       fontSize: 18,
                  //       color: AppColors.lightGreen,
                  //       fontFamily: 'Outfit-Bold',
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.04,
                vertical: size.height * 0.015,
              ),
              child: ProgressDivider(userType: widget.userType, currentStep: 5),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Center(
                    //   child: Image.asset(
                    //     'assets/images/plants.png',
                    //     height: size.height * 0.25,
                    //     errorBuilder:
                    //         (context, error, stackTrace) => Icon(
                    //           Icons.error,
                    //           size: size.height * 0.1,
                    //           color: AppColors.coral,
                    //         ),
                    //   ),
                    // ),
                    // SizedBox(height: size.height * 0.02),
                    Text(
                      'Complete your background \n check!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        color: AppColors.mediumGreen,
                        fontFamily: 'Unbounded-Medium',
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    Text(
                      "For everyone's peace of mind, all sitters need to complete a background check. You won't be able to start accepting appointments until this is completed and cleared. Thanks for doing your part to keep our community safe!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Outfit-Thin',
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: size.height * 0.03),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/wallet.svg',
                          height: size.height * 0.03,
                          color: AppColors.darkGreen,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          'Payment Method',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.mediumGreen,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                final double screenWidth =
                                    MediaQuery.of(context).size.width;
                                final double screenHeight =
                                    MediaQuery.of(context).size.height;
                                return AlertDialog(
                                  contentPadding: EdgeInsets.all(
                                    screenWidth * 0.02,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.05,
                                    ),
                                  ),
                                  backgroundColor: Colors.white,
                                  title: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Select Your Payment Method",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontFamily: 'Outfit',
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: screenHeight * 0.04),
                                      CustomButton(
                                        text: '+ ADD NEW CARD',
                                        onPressed: () {
                                          showAddCardBottomSheet(context);
                                        },
                                      ),
                                      SizedBox(height: screenHeight * 0.02),
                                      Center(
                                        child: SizedBox(
                                          width: screenWidth * 0.9,
                                          height: screenHeight * 0.05,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              elevation: 0,
                                              backgroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                  color: AppColors.darkGreen,
                                                  width: screenWidth * 0.0015,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      screenWidth * 0.01,
                                                    ),
                                              ),
                                            ),
                                            onPressed:
                                                () => Navigator.pop(context),
                                            child: Text(
                                              "CONTINUE",
                                              style: TextStyle(
                                                color: AppColors.darkGreen,
                                                fontSize: 16,
                                                fontFamily: 'Outfit-Bold',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          icon: Icon(
                            Icons.mode_edit_outline_outlined,
                            color: AppColors.coral,
                          ),
                        ),
                        SizedBox(width: size.width * 0.02),
                      ],
                    ),
                    SizedBox(height: size.height * 0.01),
                    Card(
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        titleAlignment: ListTileTitleAlignment.center,
                        title: Text(
                          'No card found',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Outfit-Thin',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/wallet.svg',
                          height: size.height * 0.03,
                          color: AppColors.darkGreen,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          'Payment Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.mediumGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: size.height * 0.01),
                    Card(
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Essential Criminal',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.mediumGreen,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: size.height * 0.01),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Checkr Package Fees',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Outfit-Thin',
                                  ),
                                ),
                                Text(
                                  '\$40.00',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Outfit-Thin',
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: size.height * 0.01),
                            Divider(color: AppColors.neutralGray, thickness: 1),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Outfit-Bold',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '\$40.00',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Outfit-Thin',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.015),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/coupon.svg',
                          height: size.height * 0.03,
                          color: AppColors.darkGreen,
                        ),
                        SizedBox(width: size.width * 0.02),
                        Text(
                          'Apply Coupon Code',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.mediumGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: size.height * 0.02),
                    CustomTextInput(
                      placeholder: 'Enter Coupon Code',
                      maxLines: 1,
                      keyboardType: TextInputType.text,
                    ),
                    SizedBox(height: size.height * 0.02),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.yellow),
                      ),
                      child: Text(
                        "You've Completed Your Profile Successfully take the Quiz to Complete Your Account Setup, If you want to edit or check your profile, you can go to the profile page.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
              child: CustomButton(
                text: 'RUN BACKGROUND CHECK',
                onPressed: () {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder:
                        (context) => AlertDialog(
                          contentPadding: EdgeInsets.all(size.width * 0.05),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              size.width * 0.05,
                            ),
                          ),
                          backgroundColor: Colors.white,
                          title: Column(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: size.width * 0.135,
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
                                      builder: (context) => TestScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFFC45632),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: size.width * 0.2,
                                    vertical: size.height * 0.015,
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
                },
              ),
              // CustomButton(
              //   text: 'RUN BACKGROUND CHECK',
              //   onPressed: () {
              //     Navigator.of(context).push(
              //       MaterialPageRoute(
              //         builder:
              //             (context) =>
              //                 AddBankAccount(userType: widget.userType),
              //       ),
              //     );
              //   },
              // ),
            ),
            SizedBox(height: size.height * 0.02),
          ],
        ),
      ),
    );
  }

  void showAddCardBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return AddCardBottomSheet();
      },
    );
  }
}
