import 'package:flutter/material.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class AddServiceArea extends StatefulWidget {
  @override
  _AddServiceAreaState createState() => _AddServiceAreaState();
}

class _AddServiceAreaState extends State<AddServiceArea> {
  TextEditingController addnewaddressController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.03,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(screenWidth * 0.05),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Add a Service Area",
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit-Bold',
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  CustomTextInput(
                    placeholder: 'Search',
                    controller: addnewaddressController,
                    keyboardType: TextInputType.streetAddress,
                    maxLines: 1,
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  CustomButton(
                    text: 'ADD SERVICE AREA',
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
