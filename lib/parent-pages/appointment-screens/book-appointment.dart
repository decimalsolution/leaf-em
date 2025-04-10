import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/filters.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile-info.dart';

class BookAppointmnet extends StatefulWidget {
  const BookAppointmnet({super.key});

  @override
  _BookAppointmnetState createState() => _BookAppointmnetState();
}

class _BookAppointmnetState extends State<BookAppointmnet> {
  bool showInfoBox = true;
  bool showMapView = false;
  List<String> selectedServices = [];
  String selectedLocation = "Test";

  final List<Map<String, String>> sitters = [
    {"name": "Jen Vorel", "experience": "4 years of Experience"},
    {"name": "Alex Green", "experience": "2 years of Experience"},
    {"name": "Sam Leaf", "experience": "5 years of Experience"},
  ];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Book an Appointment",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
              color: AppColors.darkGreen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Your Location",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontFamily: 'Outfit-Medium',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  if (!showMapView) ...[
                    Text(
                      "Click on edit to add your location",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontFamily: 'Outfit-Medium',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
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
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context)
                                .push(
                                  MaterialPageRoute(
                                    builder: (context) => FilterScreen(),
                                  ),
                                )
                                .then((result) {
                                  if (result != null) {
                                    setState(() {
                                      showMapView = true;
                                      selectedServices = result as List<String>;
                                    });
                                  }
                                });
                          },
                          child: Container(
                            padding: EdgeInsets.all(10),
                            child: Stack(
                              children: [
                                Icon(
                                  Icons.tune,
                                  color: Colors.white,
                                  size: screenWidth * 0.07,
                                ),
                                if (selectedServices.isNotEmpty)
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      padding: EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        selectedServices.length.toString(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                  ] else ...[
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      selectedLocation,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontFamily: 'Outfit-Medium',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Wrap(
                      children:
                          selectedServices.map((service) {
                            return Chip(
                              label: Text(
                                service,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            );
                          }).toList(),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                  ],
                ],
              ),
            ),
            if (showInfoBox && !showMapView)
              Container(
                padding: EdgeInsets.all(screenWidth * 0.03),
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
                          fontSize: 16,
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
                        size: screenWidth * 0.06,
                      ),
                    ),
                  ],
                ),
              ),
            if (showMapView) ...[
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      color: Colors.grey[300],
                      child: Center(
                        child: Text(
                          "Map Placeholder",
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: screenHeight * 0.02,
                      left: screenWidth * 0.02,
                      right: screenWidth * 0.02,
                      child: Container(
                        height: screenHeight * 0.2,
                        padding: EdgeInsets.all(screenWidth * 0.03),
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: sitters.length,
                          itemBuilder: (context, index) {
                            final sitter = sitters[index];
                            return Container(
                              width: screenWidth * 0.7,
                              margin: EdgeInsets.only(
                                right: screenWidth * 0.02,
                              ),
                              padding: EdgeInsets.all(10),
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
                                  Container(
                                    width: screenWidth * 0.13,
                                    height: screenHeight * 0.06,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[400],
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.01,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        sitter["name"]![0],
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontFamily: 'Outfit-Medium',
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: screenWidth * 0.02),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          sitter["name"]!,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'Outfit-Medium',
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black,
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        InkWell(
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        SitterProfileInfo(),
                                              ),
                                            );
                                          },
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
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
                                                size: screenWidth * 0.04,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Center(
                                          child: Container(
                                            padding: EdgeInsets.all(
                                              screenWidth * 0.004,
                                            ),
                                            child: ElevatedButton(
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder:
                                                        (context) =>
                                                            RequestServices(),
                                                  ),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primaryButton,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              child: Text(
                                                "SEND A REQUEST",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontFamily: 'Outfit-Bold',
                                                ),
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
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
