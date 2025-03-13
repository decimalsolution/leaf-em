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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Add Address',
                    style: TextStyle(
                      fontSize: 30,
                      color: Colors.green[600],
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  // IconButton(
                  //   icon: Icon(Icons.arrow_back, size: screenWidth * 0.06),
                  //   onPressed: () {
                  //     Navigator.pop(context);
                  //   },
                  // ),
                  // Spacer(),
                  // TextButton(
                  //   onPressed: () {
                  //     if (widget.userType == 'Plant Parent') {
                  //       showDialog(
                  //         context: context,
                  //         builder: (BuildContext context) {
                  //           return AlertDialog(
                  //             contentPadding: const EdgeInsets.all(16.0),
                  //             shape: RoundedRectangleBorder(
                  //               borderRadius: BorderRadius.circular(12.0),
                  //             ),
                  //             backgroundColor: Colors.green[50],
                  //             title: Text(
                  //               "You Haven't Completed Your Profile Yet",
                  //               textAlign: TextAlign.center,
                  //               style: TextStyle(
                  //                 color: const Color(0xFFC45632),
                  //                 fontSize: 22,
                  //                 fontWeight: FontWeight.bold,
                  //                 fontFamily: 'Roboto',
                  //               ),
                  //             ),
                  //             content: Container(
                  //               padding: const EdgeInsets.symmetric(
                  //                 vertical: 10.0,
                  //               ),
                  //               child: Text(
                  //                 "Complete Your Profile",
                  //                 textAlign: TextAlign.center,
                  //                 style: TextStyle(
                  //                   color: Colors.green[700],
                  //                   fontSize: 16,
                  //                   fontWeight: FontWeight.w500,
                  //                   fontFamily: 'Roboto',
                  //                 ),
                  //               ),
                  //             ),
                  //             actions: [
                  //               ElevatedButton(
                  //                 onPressed: () {
                  //                   Navigator.of(context).pop();
                  //                   Navigator.of(context).push(
                  //                     MaterialPageRoute(
                  //                       builder:
                  //                           (context) => BirthdayScreen(
                  //                             userType: widget.userType,
                  //                           ),
                  //                     ),
                  //                   );
                  //                 },
                  //                 style: ElevatedButton.styleFrom(
                  //                   backgroundColor: Colors.green[700],
                  //                   shape: RoundedRectangleBorder(
                  //                     borderRadius: BorderRadius.circular(
                  //                       screenWidth * 0.05,
                  //                     ),
                  //                   ),
                  //                   padding: const EdgeInsets.symmetric(
                  //                     horizontal: 20,
                  //                     vertical: 10,
                  //                   ),
                  //                 ),
                  //                 child: const Text(
                  //                   'OK',
                  //                   style: TextStyle(
                  //                     color: Colors.white,
                  //                     fontSize: 16,
                  //                     fontWeight: FontWeight.w600,
                  //                   ),
                  //                 ),
                  //               ),
                  //             ],
                  //           );
                  //         },
                  //       );
                  //     } else {
                  //       Navigator.push(
                  //         context,
                  //         MaterialPageRoute(
                  //           builder: (context) {
                  //             return EnteryInst(userType: widget.userType);
                  //           },
                  //         ),
                  //       );
                  //     }
                  //   },
                  //   child: Text(
                  //     'SKIP',
                  //     style: TextStyle(
                  //       color: Colors.green[700],
                  //       fontWeight: FontWeight.w700,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.05,
                  vertical: screenHeight * 0.01,
                ),
                child: Divider(
                  color: Color(0xFFC45632),
                  thickness: screenHeight * 0.002,
                  endIndent: screenWidth * 0,
                ),
              ),
              Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Padding(
                    //   padding: EdgeInsets.only(top: screenHeight * 0.02),
                    //   child: Row(
                    //     mainAxisAlignment: MainAxisAlignment.center,
                    //     children: [
                    //       Text(
                    //         'Leaf\'',
                    //         style: TextStyle(
                    //           fontSize: 30,
                    //           color: Colors.green[900],
                    //           fontWeight: FontWeight.w900,
                    //         ),
                    //       ),
                    //       Text(
                    //         ' Em',
                    //         style: TextStyle(
                    //           fontSize: 30,
                    //           color: Colors.green[500],
                    //           fontWeight: FontWeight.w900,
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    // Text(
                    //   'Add Address',
                    //   style: TextStyle(
                    //     fontSize: 30,
                    //     color: Colors.green[600],
                    //     fontWeight: FontWeight.w700,
                    //   ),
                    // ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: screenWidth * 0.05,
                        top: screenHeight * 0.01,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '* ',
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
                      selectedItems: ['United States'],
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
                    if (widget.userType == 'Plant Parent') ...[
                      CustomTextInput(
                        placeholder: 'Apartment Number',
                        controller: apartmentNumberController,
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: screenWidth * 0.07),
                          child: Text(
                            'Entry Instructions',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.055,
                          vertical: screenHeight * 0.01,
                        ),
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
                    ],
                    Padding(
                      padding: EdgeInsets.only(
                        left: screenWidth * 0.08,
                        right: screenWidth * 0.08,
                        bottom: screenHeight * 0.03,
                        top: screenWidth * 0.03,
                      ),
                      child: CustomButton(
                        text: 'SAVE ADDRESS',
                        onPressed: () {
                          if (widget.userType == 'Plant Parent') {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                final double screenWidth =
                                    MediaQuery.of(context).size.width;
                                final double screenHeight =
                                    MediaQuery.of(context).size.height;
                                return AlertDialog(
                                  contentPadding: const EdgeInsets.all(16.0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  backgroundColor: Colors.white,
                                  title: Column(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: screenWidth * 0.135,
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
                                    "You've Completed Your Profile Successfully!",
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
                                              builder:
                                                  (context) => MainScreen(
                                                    userType: widget.userType,
                                                  ),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0xFFC45632),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8.0,
                                            ),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal:
                                                screenWidth *
                                                0.2, // Wider button
                                            vertical: screenHeight * 0.015,
                                          ),
                                        ),
                                        child: Text(
                                          'OK',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return EnteryInst(userType: widget.userType);
                                },
                              ),
                            );
                          }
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
