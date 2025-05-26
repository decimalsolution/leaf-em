import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/filters.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/parent-pages/appointment-screens/view-sitter-profile.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class Bookappointment extends StatefulWidget {
  @override
  _BookappointmentState createState() => _BookappointmentState();
}

class _BookappointmentState extends State<Bookappointment> {
  List<Map<String, String>> sitters = [
    {"name": "Emily Johnson", "experience": "2 years experience"},
    {"name": "Michael Smith", "experience": "1 year experience"},
    {"name": "Sophia Lee", "experience": "3 years experience"},
    {"name": "James Brown", "experience": "5 years experience"},
    {"name": "Olivia Garcia", "experience": "4 years experience"},
    {"name": "Liam Martinez", "experience": "2 years experience"},
    {"name": "Ava Rodriguez", "experience": "1 year experience"},
    {"name": "Noah Wilson", "experience": "3 years experience"},
    {"name": "Isabella Anderson", "experience": "5 years experience"},
    {"name": "Mason Thomas", "experience": "4 years experience"},
  ];

  List<String> selectedServices = [];
  String selectedLocation = "Location";
  bool showInfoBox = true;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'BOOK AN APPOINTMENT',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.lightGreen,
                  fontFamily: 'Unbounded-Medium',
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              ProgressDivider(currentStep: 1, totalSteps: 6),
              SizedBox(height: screenHeight * 0.02),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(screenWidth * 0.03),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Your Location",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.005),
                    Text(
                      "Click on edit to add your location",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search',
                              hintStyle: TextStyle(
                                color: AppColors.gray,
                                fontSize: 16,
                                fontFamily: 'Outfit-Medium',
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.black54,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.03,
                                ),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                selectedLocation =
                                    value.isEmpty ? "Location" : value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        IconButton(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => FilterScreen(),
                            ).then((result) {
                              if (result != null) {
                                setState(() {
                                  if (result is Map) {
                                    selectedServices =
                                        (result['services'] as List<dynamic>)
                                            .cast<String>();
                                    if (result['location'] != null) {
                                      selectedLocation =
                                          result['location'] as String;
                                    }
                                  } else {
                                    selectedServices = result as List<String>;
                                  }
                                });
                              }
                            });
                          },
                          icon: Image.asset(
                            'assets/icons/Filter.png',
                            width: screenWidth * 0.07,
                            height: screenHeight * 0.04,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                  ],
                ),
              ),

              if (showInfoBox)
                Container(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  margin: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.03,
                    vertical: screenHeight * 0.01,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: AppColors.darkGreen),
                      SizedBox(width: screenWidth * 0.02),
                      Expanded(
                        child: Text(
                          'Be sure to select a saved address to use your saved entry instructions! Otherwise, you\'ll need to tell your sitter via chat how to enter your property.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.darkGreen,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            showInfoBox = false;
                          });
                        },
                        child: Icon(
                          Icons.close,
                          color: Colors.black,
                          size: screenWidth * 0.04,
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: ListView.builder(
                  itemCount: sitters.length,
                  itemBuilder: (context, index) {
                    final sitter = sitters[index];
                    return Container(
                      margin: EdgeInsets.all(screenWidth * 0.02),
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewSitterProfile(),
                                ),
                              );
                            },
                            child: Container(
                              width: screenWidth * 0.13,
                              height: screenHeight * 0.06,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.01,
                                ),
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/images/profile.png',
                                  fit: BoxFit.cover,
                                  width: screenWidth * 0.13,
                                  height: screenHeight * 0.06,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sitter["name"]!,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Medium',
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.005),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.star,
                                      color: Colors.yellow[700],
                                      size: 16,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      sitter["experience"]!,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Medium',
                                        color: Colors.black54,
                                      ),
                                    ),
                                    Spacer(),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.black54,
                                      size: screenWidth * 0.03,
                                    ),
                                  ],
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                Center(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (context) => RequestServices(),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryButton,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          screenWidth * 0.03,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      "SEND A REQUEST",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Medium',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
