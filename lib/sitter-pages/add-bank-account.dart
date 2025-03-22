import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quiz.dart';
import 'package:leaf_em/widgets/custom-button.dart';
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
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.015,
              ),
              child: ProgressDivider(userType: widget.userType, currentStep: 5),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: screenHeight * 0.05),
                    Image.asset(
                      'assets/images/plants.png',
                      height: screenHeight * 0.25,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      "You haven't added a bank \n account yet!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Unbounded-Bold',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.05),
                    CustomButton(
                      text: '+ ADD NEW BANK ACCOUNT',
                      onPressed: () {},
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (context) => Quiz(userType: widget.userType),
                          ),
                        );
                      },
                      child: Text(
                        'NEXT',
                        style: TextStyle(
                          color: AppColors.coral,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.coral,
                          decorationThickness: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
