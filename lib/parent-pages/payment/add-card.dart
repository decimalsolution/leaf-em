import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class AddCardBottomSheet extends StatefulWidget {
  @override
  _AddCardBottomSheetState createState() => _AddCardBottomSheetState();
}

class _AddCardBottomSheetState extends State<AddCardBottomSheet> {
  bool isCheckedDefault = false;
  bool isCheckedTerms = false;
  final TextEditingController _cardHolderController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  @override
  void dispose() {
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.6,
      maxChildSize: 1.0,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: screenWidth * 0.03,
              right: screenWidth * 0.03,
              top: screenHeight * 0.04,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Add New Payment Method",
                  style: TextStyle(fontSize: 18, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  "Please enter details to add a new payment method.",
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.gray,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                Text(
                  "Card Holder Name",
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Light',
                    color: AppColors.gray,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                CustomTextInput(
                  placeholder: 'Card Holder Name',
                  maxLines: 1,
                  keyboardType: TextInputType.text,
                  controller: _cardHolderController,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  "Card Number",
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Light',
                    color: AppColors.gray,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                CustomTextInput(
                  placeholder: '**** **** **** 1234',
                  maxLines: 1,
                  keyboardType: TextInputType.number,
                  controller: _cardNumberController,
                ),
                SizedBox(height: screenHeight * 0.02),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Card Expiry Date",
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: AppColors.gray,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.01,
                            ),
                            child: CustomTextInput(
                              placeholder: 'MM/YY',
                              maxLines: 1,
                              keyboardType: TextInputType.datetime,
                              controller: _expiryDateController,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "CVV",
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: AppColors.gray,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.02,
                            ),
                            child: CustomTextInput(
                              placeholder: '321',
                              maxLines: 1,
                              keyboardType: TextInputType.number,
                              controller: _cvvController,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.01),
                Row(
                  children: [
                    Checkbox(
                      activeColor: AppColors.primaryButton,
                      side: BorderSide(
                        color: AppColors.gray,
                        width: screenWidth * 0.0015,
                      ),
                      value: isCheckedDefault,
                      onChanged: (value) {
                        setState(() {
                          isCheckedDefault = value!;
                        });
                      },
                    ),
                    Text(
                      "Set as Default",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Light',
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Checkbox(
                      activeColor: AppColors.primaryButton,
                      side: BorderSide(
                        color: AppColors.gray,
                        width: screenWidth * 0.0015,
                      ),
                      value: isCheckedTerms,
                      onChanged: (value) {
                        setState(() {
                          isCheckedTerms = value!;
                        });
                      },
                    ),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: "By adding card details, I accept the ",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Light',
                            color: Colors.black,
                          ),
                          children: [
                            TextSpan(
                              text: "Terms of Service",
                              style: TextStyle(
                                color: AppColors.coral,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(text: " and "),
                            TextSpan(
                              text: "Privacy Policy",
                              style: TextStyle(
                                color: AppColors.coral,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.04),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(
                      width: screenWidth * 0.4,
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
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.01,
                            ),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "CANCEL",
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 16,
                            fontFamily: 'Outfit-Bold',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: screenWidth * 0.45,
                      height: screenHeight * 0.05,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor:
                              isCheckedTerms
                                  ? AppColors.primaryButton
                                  : AppColors.neutralBeige,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                              color: Colors.black,
                              width: screenWidth * 0.0015,
                            ),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.01,
                            ),
                          ),
                        ),
                        onPressed:
                            isCheckedTerms
                                ? () => Navigator.pop(context)
                                : null,
                        child: Text(
                          "ADD",
                          style: TextStyle(
                            color: AppColors.neutralBeige,
                            fontSize: 16,
                            fontFamily: 'Outfit-Bold',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
