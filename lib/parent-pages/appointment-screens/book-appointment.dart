import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/filters.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/parent-pages/appointment-screens/view-sitter-profile.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class BookAppointmnet extends StatefulWidget {
  const BookAppointmnet({super.key});

  @override
  _BookAppointmnetState createState() => _BookAppointmnetState();
}

class _BookAppointmnetState extends State<BookAppointmnet> {
  LatLng? _currentLocation;
  bool showInfoBox = true;
  bool showMapView = false;
  List<String> selectedServices = [];
  String selectedLocation = "Location";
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

  final List<Map<String, String>> sitters = [
    {"name": "Jen Vorel", "experience": "4 years of Experience"},
    {"name": "Alex Green", "experience": "2 years of Experience"},
    {"name": "Sam Leaf", "experience": "5 years of Experience"},
  ];
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) return;
    }

    // Position position = await Geolocator.getCurrentPosition(
    //   desiredAccuracy: LocationAccuracy.high,
    // );

    // setState(() {
    //   _currentLocation = LatLng(position.latitude, position.longitude);
    // });
  }

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
            size: screenWidth * 0.04,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Book an Appointment",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
            color: AppColors.darkGreen,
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
                if (!showMapView) ...[
                  Text(
                    "Click on edit to add your location",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    "You've to choose from the filters to search the Sitters",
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
                                showMapView = true;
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
                ] else ...[
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    selectedLocation,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Row(
                    children: [
                      Wrap(
                        children:
                            selectedServices.map((service) {
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.007,
                                ),
                                child: Chip(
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
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.06,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                      // Spacer(),
                      // IconButton(
                      //   onPressed: () {
                      //     showModalBottomSheet(
                      //       context: context,
                      //       isScrollControlled: true,
                      //       backgroundColor: Colors.transparent,
                      //       builder: (context) => FilterScreen(),
                      //     ).then((result) {
                      //       if (result != null) {
                      //         setState(() {
                      //           showMapView = true;
                      //           if (result is Map) {
                      //             selectedServices =
                      //                 (result['services'] as List<dynamic>)
                      //                     .cast<String>();
                      //             if (result['location'] != null) {
                      //               selectedLocation =
                      //                   result['location'] as String;
                      //             }
                      //           } else {
                      //             selectedServices = result as List<String>;
                      //           }
                      //         });
                      //       }
                      //     });
                      //   },
                      //   icon: Image.asset(
                      //     'assets/icons/Filter.png',
                      //     width: screenWidth * 0.07,
                      //     height: screenHeight * 0.04,
                      //   ),
                      // ),
                    ],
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
          if (showMapView) ...[
            Expanded(
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _currentLocation ?? LatLng(0, 0),
                      zoom: 14.4746,
                    ),
                    onMapCreated: (GoogleMapController controller) {
                      if (_currentLocation != null) {
                        controller.animateCamera(
                          CameraUpdate.newLatLng(_currentLocation!),
                        );
                      }
                    },
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    markers:
                        _currentLocation != null
                            ? {
                              Marker(
                                markerId: MarkerId("currentLocation"),
                                position: _currentLocation!,
                                infoWindow: InfoWindow(title: "You are here"),
                              ),
                            }
                            : {},
                  ),
                  Positioned(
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
                            margin: EdgeInsets.only(right: screenWidth * 0.02),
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
                                        fontSize: 18,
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                      InkWell(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      ViewSitterProfile(),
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
                                              size: screenWidth * 0.03,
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
                                                    BorderRadius.circular(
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
    );
  }
}
