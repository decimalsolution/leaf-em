import 'package:flutter/material.dart';

class AddCardBottomSheet extends StatefulWidget {
  @override
  _AddCardBottomSheetState createState() => _AddCardBottomSheetState();
}

class _AddCardBottomSheetState extends State<AddCardBottomSheet> {
  bool isCheckedDefault = false;
  bool isCheckedTerms = false;
  TextEditingController _cardHolderController = TextEditingController();
  TextEditingController _cardNumberController = TextEditingController();
  TextEditingController _expiryDateController = TextEditingController();
  TextEditingController _cvvController = TextEditingController();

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
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  "Please enter details to add a new payment method.",
                  style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                ),
                SizedBox(height: screenHeight * 0.03),
                Text("Card Holder Name", style: TextStyle(fontSize: 18)),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _cardHolderController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Card Holder Name",
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text("Card Number", style: TextStyle(fontSize: 18)),
                SizedBox(height: screenHeight * 0.01),
                TextField(
                  controller: _cardNumberController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "**** **** **** ****",
                    prefixIcon: Icon(Icons.credit_card, color: Colors.grey),
                  ),
                  keyboardType: TextInputType.number,
                ),

                SizedBox(height: screenHeight * 0.02),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Expiry Date", style: TextStyle(fontSize: 18)),
                          SizedBox(height: screenHeight * 0.01),
                          TextField(
                            controller: _expiryDateController,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: "MM/YY",
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("CVV", style: TextStyle(fontSize: 18)),
                          SizedBox(height: screenHeight * 0.01),
                          TextField(
                            controller: _cvvController,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: "CVV",
                            ),
                            keyboardType: TextInputType.number,
                            obscureText: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 15),

                Row(
                  children: [
                    Checkbox(
                      activeColor: Color(0xFFC45632),
                      value: isCheckedDefault,
                      onChanged: (value) {
                        setState(() {
                          isCheckedDefault = value!;
                        });
                      },
                    ),
                    Text("Set as Default", style: TextStyle(fontSize: 14)),
                  ],
                ),

                Row(
                  children: [
                    Checkbox(
                      activeColor: Color(0xFFC45632),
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
                          style: TextStyle(color: Colors.black),
                          children: [
                            TextSpan(
                              text: "Terms of Service",
                              style: TextStyle(
                                color: Colors.red.shade400,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(text: " and "),
                            TextSpan(
                              text: "Privacy Policy",
                              style: TextStyle(
                                color: Colors.red.shade400,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 50),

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
                              color: Colors.black,
                              width: screenWidth * 0.0015,
                            ),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.01,
                            ),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "Cancel",
                          style: TextStyle(color: Colors.black, fontSize: 16),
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
                                  ? Color(0xFFC45632)
                                  : Color(0xFFC45632),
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
                          "Add",
                          style: TextStyle(color: Colors.white, fontSize: 16),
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
