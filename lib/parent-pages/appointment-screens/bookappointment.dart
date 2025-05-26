import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/filter-alert.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/parent-pages/appointment-screens/view-sitter-profile.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class Bookappointment extends StatefulWidget {
  @override
  _BookappointmentState createState() => _BookappointmentState();
}

class _BookappointmentState extends State<Bookappointment> {
  final List<String> availableServices = [
    "Propagation",
    "Frost Prep - Beds",
    "Frost Prep - Gardens",
    "Frost Prep - Potted",
    "Consultation",
    "Pest Control",
    "Harvesting",
    "Chemical Treatment",
  ];

  List<Map<String, String>> sitters = [
    {
      "name": "Emily Johnson",
      "experience": "2 years experience",
      "rating": "4.5",
    },
    {
      "name": "Michael Smith",
      "experience": "1 year experience",
      "rating": "3.8",
    },
    {"name": "Sophia Lee", "experience": "3 years experience", "rating": "4.9"},
    {
      "name": "James Brown",
      "experience": "5 years experience",
      "rating": "2.7",
    },
    {
      "name": "Olivia Garcia",
      "experience": "4 years experience",
      "rating": "3.3",
    },
    {
      "name": "Liam Martinez",
      "experience": "2 years experience",
      "rating": "5.0",
    },
    {
      "name": "Ava Rodriguez",
      "experience": "1 year experience",
      "rating": "2.9",
    },
    {
      "name": "Noah Wilson",
      "experience": "3 years experience",
      "rating": "2.6",
    },
    {
      "name": "Isabella Anderson",
      "experience": "5 years experience",
      "rating": "1.8",
    },
    {
      "name": "Mason Thomas",
      "experience": "4 years experience",
      "rating": "2.2",
    },
  ];

  List<String> selectedServices = [];
  String selectedLocation = "Location";
  bool showInfoBox = true;
  String? selectedRatingFilter = 'All Ratings'; // State for rating filter

  // Method to filter sitters based on the selected rating
  List<Map<String, String>> getFilteredSitters() {
    if (selectedRatingFilter == 'All Ratings') {
      return sitters;
    }
    double filterValue = double.parse(
      selectedRatingFilter!.replaceAll(' +', ''),
    );
    return sitters.where((sitter) {
      double rating = double.parse(sitter["rating"]!);
      return rating >= filterValue;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Get the filtered list of sitters
    final filteredSitters = getFilteredSitters();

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
                        SizedBox(
                          width: screenWidth * 0.40,
                          child: CustomSearchableDropdown(
                            enableSearch: false,
                            hintText: 'Location(Home/Office)',
                            items: ['Location 1', 'Location 2', 'Location 3'],
                            selectedItems: [selectedLocation],
                            onChanged: (value) {
                              setState(() {
                                selectedLocation = value ?? "Location";
                              });
                            },
                            hasError: false,
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        SizedBox(
                          width: screenWidth * 0.40,
                          child: CustomSearchableDropdown(
                            enableSearch: false,
                            hintText: 'Filter by Rating',
                            items: [
                              'All Ratings',
                              '1 +',
                              '2 +',
                              '3 +',
                              '4 +',
                              '5',
                            ],
                            selectedItems: [selectedRatingFilter!],
                            onChanged: (value) {
                              setState(() {
                                selectedRatingFilter = value ?? 'All Ratings';
                              });
                            },
                            hasError: false,
                            isRatingFilter: true,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    SizedBox(
                      width: screenWidth * 0.9,
                      child: TextField(
                        readOnly: true,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder:
                                (context) => FilterDialog(
                                  availableServices: availableServices,
                                  selectedServices: selectedServices,
                                  onSave: (updatedServices) {
                                    setState(() {
                                      selectedServices = updatedServices;
                                    });
                                  },
                                ),
                          );
                        },
                        controller: TextEditingController(
                          text:
                              selectedServices.isEmpty
                                  ? "Select your services"
                                  : selectedServices.join(", "),
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: Icon(
                            Icons.keyboard_arrow_down_sharp,
                            size: screenWidth * 0.06,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.03,
                            vertical: screenHeight * 0.015,
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                            borderSide: const BorderSide(color: Colors.white),
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Thin',
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(
                          color: AppColors.gray,
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: Icon(Icons.search, color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          selectedLocation = value.isEmpty ? "Location" : value;
                        });
                      },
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
                  itemCount: filteredSitters.length,
                  itemBuilder: (context, index) {
                    final sitter = filteredSitters[index];
                    return Container(
                      margin: EdgeInsets.all(screenWidth * 0.02),
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        border: Border.all(
                          color: AppColors.darkGreen,
                          width: screenWidth * 0.002,
                        ),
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
                                    SizedBox(width: screenWidth * 0.01),
                                    Text(
                                      "${sitter["rating"]}/5", // Ensure rating is displayed
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Medium',
                                        color: Colors.black,
                                      ),
                                    ),
                                    SizedBox(width: screenWidth * 0.02),
                                    Text(
                                      sitter["experience"]!,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Medium',
                                        color: Colors.black54,
                                      ),
                                    ),
                                    Spacer(),
                                    IconButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    ViewSitterProfile(),
                                          ),
                                        );
                                      },
                                      icon: Icon(
                                        Icons.arrow_forward_ios,
                                        color: Colors.black54,
                                        size: screenWidth * 0.03,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(
                                          color: AppColors.darkGreen,
                                          width: screenWidth * 0.002,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            screenWidth * 0.03,
                                          ),
                                        ),
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    ViewSitterProfile(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        'VIEW PROFILE',
                                        style: TextStyle(
                                          color: AppColors.darkGreen,
                                          fontSize: 14,
                                          fontFamily: 'Outfit-Medium',
                                        ),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder:
                                                (context) => RequestServices(),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppColors.primaryButton,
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
                                  ],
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
