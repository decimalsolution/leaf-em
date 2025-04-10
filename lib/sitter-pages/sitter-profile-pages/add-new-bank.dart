import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class AddNewBankAccount extends StatefulWidget {
  const AddNewBankAccount({super.key});

  @override
  State<AddNewBankAccount> createState() => _AddNewBankAccountState();
}

class _AddNewBankAccountState extends State<AddNewBankAccount> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        leadingWidth: screenWidth * 0.1,
        titleSpacing: screenWidth * -0.01,
        title: Text(
          'Bank Info',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_sharp,
            color: Colors.white,
            size: screenWidth * 0.05,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Add your bank details',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.darkGreen,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              'Bank Name',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit',
                color: AppColors.darkGray,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            CustomTextInput(
              placeholder: 'e.g. Bank Of America',
              maxLines: 1,
              keyboardType: TextInputType.text,
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              'Name on Account',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit',
                color: AppColors.darkGray,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            CustomTextInput(
              placeholder: 'e.g. Tom Harris',
              maxLines: 1,
              keyboardType: TextInputType.text,
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              'Account Number',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit',
                color: AppColors.darkGray,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            CustomTextInput(
              placeholder: 'XXXX XXXX XXXX XXXX',
              maxLines: 1,
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              'Routing Number',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit',
                color: AppColors.darkGray,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            CustomTextInput(
              placeholder: 'XXXXXXXX',
              maxLines: 1,
              keyboardType: TextInputType.text,
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: CustomButton(
                text: 'SAVE',
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
