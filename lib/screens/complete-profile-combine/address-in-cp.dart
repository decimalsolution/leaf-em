import 'package:flutter/material.dart';
import 'package:leaf_em/screens/complete-profile-combine/entry-biography.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class AddresstoCompleteProfile extends StatelessWidget {
  final String userType;
  const AddresstoCompleteProfile({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.green[900]),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return EnteryInst(userType: userType);
                  },
                ),
              );
            },
            child: Text(
              "SKIP",
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: SafeArea(
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: screenHeight * 0.05),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Leaf\'',
                        style: TextStyle(
                          fontSize: 30,
                          color: Colors.green[900],
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        ' Em',
                        style: TextStyle(
                          fontSize: 30,
                          color: Colors.green[500],
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Add Address',
                  style: TextStyle(
                    fontSize: 30,
                    color: Colors.green[600],
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: screenWidth * 0.05,
                    top: screenHeight * 0.02,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        '*',
                        style: TextStyle(color: Colors.red, fontSize: 20),
                      ),
                      Text(
                        'Indicates a required field',
                        style: TextStyle(color: Colors.black, fontSize: 20),
                      ),
                    ],
                  ),
                ),
                CustomTextInput(
                  placeholder: 'Enter Address*',
                  keyboardType: TextInputType.text,
                ),
                CustomTextInput(
                  placeholder: 'Enter Location (Home/Office)*',
                  keyboardType: TextInputType.text,
                ),
                CustomTextInput(
                  placeholder: 'Enter City*',
                  keyboardType: TextInputType.text,
                ),
                // CustomTextInput(placeholder: 'Enter State*'),
                CustomSearchableDropdown(
                  hintText: 'Select Country',
                  items: ['United States'],
                  selectedItems: [],
                ),
                CustomSearchableDropdown(
                  hintText: 'Select States',
                  items: [
                    'Alabama',
                    'Alaska',
                    'Arizona',
                    'Arkansas',
                    'California',
                    'Colorado',
                    'Connecticut',
                    'Delaware',
                    'Florida',
                    'Georgia',
                    'Hawaii',
                    'Idaho',
                    'Illinois',
                    'Indiana',
                    'Iowa',
                    'Kansas',
                    'Kentucky',
                    'Louisiana',
                    'Maine',
                    'Maryland',
                    'Massachusetts',
                    'Michigan',
                    'Minnesota',
                    'Mississippi',
                    'Missouri',
                    'Montana',
                    'Nebraska',
                    'Nevada',
                    'New Hampshire',
                    'New Jersey',
                    'New Mexico',
                    'New York',
                    'North Carolina',
                    'North Dakota',
                    'Ohio',
                    'Oklahoma',
                    'Oregon',
                    'Pennsylvania',
                    'Rhode Island',
                    'South Carolina',
                    'South Dakota',
                    'Tennessee',
                    'Texas',
                    'Utah',
                    'Vermont',
                    'Virginia',
                    'Washington',
                    'West Virginia',
                    'Wisconsin',
                    'Wyoming',
                  ],
                  selectedItems: [],
                ),
                CustomTextInput(
                  placeholder: 'Enter Country*',
                  keyboardType: TextInputType.text,
                ),
                CustomTextInput(
                  placeholder: 'Enter Zip Code*',
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: screenHeight * 0.05),
                Padding(
                  padding: EdgeInsets.only(
                    left: screenWidth * 0.08,
                    right: screenWidth * 0.08,
                    bottom: screenHeight * 0.02,
                  ),
                  child: CustomButton(
                    text: 'SAVE ADDRESS',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return EnteryInst(userType: userType);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
