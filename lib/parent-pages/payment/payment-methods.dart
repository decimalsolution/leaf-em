import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class PaymentMethods extends StatefulWidget {
  @override
  State<PaymentMethods> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethods> {
  bool hasCard = true;
  void deleteCard() {
    setState(() {
      hasCard = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.green[900],
        title: Text(
          'Payment Methods',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Cards',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Outfit-Medium',
                color: Colors.black,
              ),
            ),
            hasCard
                ? SizedBox(height: screenHeight * 0.02)
                : SizedBox(height: screenHeight * 0.05),
            hasCard
                ? Container(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 2,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Icon(Icons.credit_card, size: screenWidth * 0.12),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '**** **** **** 1234',
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Outfit-Medium',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'Card Expires at: 12/26',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.gray,
                                fontFamily: 'Outfit',
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Default',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.gray,
                                    fontFamily: 'Outfit',
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    showEditCardBottomSheet(context);
                                  },
                                  child: Text(
                                    "Edit",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black,
                                      fontFamily: 'Outfit',
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    deleteCard();
                                  },
                                  child: Text(
                                    "Delete",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black,
                                      fontFamily: 'Outfit',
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
                : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/plant.png',
                        width: screenWidth * 0.6,
                      ),
                      Text(
                        "You haven't put a card on a file \n yet",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Unbounded-Bold',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ],
                  ),
                ),
            Spacer(),
            CustomButton(
              onPressed: () {
                showAddCardBottomSheet(context);
              },
              text: '+ ADD NEW CARD',
            ),
            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }

  void showEditCardBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.6,
          maxChildSize: 1.0,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: editCardBottomSheet(context),
            );
          },
        );
      },
    );
  }

  Widget editCardBottomSheet(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: screenWidth * 0.04,
        right: screenWidth * 0.04,
        top: screenHeight * 0.04,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Edit Payment Methods",
            style: TextStyle(fontSize: 18, fontFamily: 'Outfit-Medium'),
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            "Update details of your payment methods.",
            style: TextStyle(
              fontSize: 18,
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
                      ),
                    ),
                    // TextField(
                    //   decoration: InputDecoration(
                    //     filled: true,
                    //     fillColor: Colors.white,
                    //     hintText: 'MM/YY',
                    //     hintStyle: const TextStyle(
                    //       color: Colors.grey,
                    //       fontSize: 18,
                    //     ),
                    //     contentPadding: EdgeInsets.only(
                    //       left: screenWidth * 0.03,
                    //     ),
                    //     focusedBorder: OutlineInputBorder(
                    //       borderSide: BorderSide(
                    //         width: screenWidth * 0.003,
                    //         color: Color(0xFF304D0A),
                    //       ),
                    //       borderRadius: BorderRadius.circular(
                    //         screenWidth * 0.03,
                    //       ),
                    //     ),
                    //     border: OutlineInputBorder(
                    //       borderSide: BorderSide(
                    //         width: screenWidth * 0.03,
                    //         color: Colors.green[600]!,
                    //       ),
                    //       borderRadius: BorderRadius.circular(
                    //         screenWidth * 0.03,
                    //       ),
                    //     ),
                    //   ),
                    // ),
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
                      ),
                    ),
                    // TextField(
                    //   decoration: InputDecoration(
                    //     filled: true,
                    //     fillColor: Colors.white,
                    //     hintText: '123',
                    //     hintStyle: const TextStyle(
                    //       color: Colors.grey,
                    //       fontSize: 18,
                    //     ),
                    //     contentPadding: EdgeInsets.only(
                    //       left: screenWidth * 0.03,
                    //     ),
                    //     focusedBorder: OutlineInputBorder(
                    //       borderSide: BorderSide(
                    //         width: screenWidth * 0.003,
                    //         color: Color(0xFF304D0A),
                    //       ),
                    //       borderRadius: BorderRadius.circular(
                    //         screenWidth * 0.03,
                    //       ),
                    //     ),
                    //     border: OutlineInputBorder(
                    //       borderSide: BorderSide(
                    //         width: screenWidth * 0.03,
                    //         color: Colors.green[600]!,
                    //       ),
                    //       borderRadius: BorderRadius.circular(
                    //         screenWidth * 0.03,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.05),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.green.shade900, width: 1),
                    ),
                  ),
                  child: Text(
                    "Cancel",
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 18,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFC45632),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "Update",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void showAddCardBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return AddCardBottomSheet();
      },
    );
  }
}
