import 'package:flutter/material.dart';
import 'package:leaf_em/screens/complete-profile-combine/entry-biography.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class AddresstoCompleteProfile extends StatefulWidget {
  final String userType;
  const AddresstoCompleteProfile({super.key, required this.userType});

  @override
  State<AddresstoCompleteProfile> createState() =>
      _AddresstoCompleteProfileState();
}

class _AddresstoCompleteProfileState extends State<AddresstoCompleteProfile> {
  final TextEditingController apartmentNumberController =
      TextEditingController();
  final TextEditingController entryInstructionsController =
      TextEditingController();
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, size: screenWidth * 0.06),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    Spacer(),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        'SKIP',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                color: Colors.yellow[700],
                thickness: screenWidth * 0.005,
                indent: 16,
                endIndent: 16,
              ),
              Center(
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
                      placeholder: 'Enter City*',
                      keyboardType: TextInputType.text,
                    ),
                    CustomTextInput(
                      placeholder: 'Enter Zip Code*',
                      keyboardType: TextInputType.number,
                    ),
                    CustomTextInput(
                      placeholder: 'Apartment Number',
                      controller: apartmentNumberController,
                      keyboardType: TextInputType.number,
                    ),
                    Padding(
                      padding: EdgeInsets.all(screenWidth * 0.055),
                      child: TextField(
                        controller: entryInstructionsController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText:
                              'Let your sitter know how to get into your home/office. Please include any gate codes, alarm codes, key locations, or anything else that will help them get in.',
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.003,
                            ),
                            borderSide: BorderSide(
                              color: Color(0xFF304D0A),
                              width: screenWidth * 0.003,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.05,
                            ),
                            borderSide: BorderSide(
                              color: Color(0xFF304D0A),
                              width: screenWidth * 0.003,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.035,
                            ),
                            borderSide: BorderSide(
                              color: Color(0xFF304D0A),
                              width: screenWidth * 0.003,
                            ),
                          ),
                        ),
                      ),
                    ),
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
                                return MainScreen(userType: widget.userType);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
