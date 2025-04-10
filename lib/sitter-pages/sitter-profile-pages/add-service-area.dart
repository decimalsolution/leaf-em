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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showAddAddressSheet();
    });
  }

  void _showAddAddressSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        return Padding(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Add a Service Area",
                style: TextStyle(fontSize: 18, fontFamily: 'Outfit-Bold'),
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
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Image.asset(
              'assets/images/home-back.jpg',
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
