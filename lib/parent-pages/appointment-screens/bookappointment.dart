import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/filter-alert.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/parent-pages/appointment-screens/view-sitter-profile.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart'; // Add this import

class Bookappointment extends StatefulWidget {
  const Bookappointment({super.key});

  @override
  _BookappointmentState createState() => _BookappointmentState();
}

class _BookappointmentState extends State<Bookappointment> {
  List<String> selectedServices = [];
  String selectedLocation = "Location";
  String? currentLocation;
  bool showInfoBox = true;
  String? selectedRatingFilter = 'All Ratings';
  bool isLoadingLocation = false;
  bool shouldShowLocation = false; // Flag to control when to show location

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

  @override
  void initState() {
    super.initState();
    // Don't automatically get location on init
    // _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      isLoadingLocation = true;
    });

    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          currentLocation = "Location services are disabled";
          isLoadingLocation = false;
          shouldShowLocation = true;
        });
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            currentLocation = "Location permissions are denied";
            isLoadingLocation = false;
            shouldShowLocation = true;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          currentLocation = "Location permissions are permanently denied";
          isLoadingLocation = false;
          shouldShowLocation = true;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Convert coordinates to address using reverse geocoding
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String address = '';

        // Build a readable address
        if (place.street != null && place.street!.isNotEmpty) {
          address += place.street!;
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          if (address.isNotEmpty) address += ', ';
          address += place.locality!;
        }
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          if (address.isNotEmpty) address += ', ';
          address += place.administrativeArea!;
        }
        if (place.country != null && place.country!.isNotEmpty) {
          if (address.isNotEmpty) address += ', ';
          address += place.country!;
        }

        setState(() {
          currentLocation = address.isNotEmpty ? address : "Address not found";
          isLoadingLocation = false;
          shouldShowLocation = true; // Show location after getting it
        });
      } else {
        setState(() {
          currentLocation = "Address not found";
          isLoadingLocation = false;
          shouldShowLocation = true;
        });
      }
    } catch (e) {
      setState(() {
        currentLocation = "Error getting location: ${e.toString()}";
        isLoadingLocation = false;
        shouldShowLocation = true;
      });
    }
  }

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
                    Row(
                      children: [
                        Text(
                          "Your Location",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                        if (isLoadingLocation) ...[
                          SizedBox(width: screenWidth * 0.02),
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.005),
                    if (shouldShowLocation) ...[
                      Text(
                        isLoadingLocation
                            ? "Getting your location..."
                            : (currentLocation == null ||
                                currentLocation!.isEmpty)
                            ? "Unable to get location"
                            : currentLocation!,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                      // Add refresh button
                      if (!isLoadingLocation && currentLocation != null) ...[
                        SizedBox(height: screenHeight * 0.01),
                        GestureDetector(
                          onTap: _getCurrentLocation,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh,
                                color: Colors.white70,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Text(
                                "Refresh location",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ] else ...[
                      Text(
                        "Select a location to see your current address",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                    ],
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
                                // Get current location when a location is selected
                                if (value != null && value != "Location") {
                                  _getCurrentLocation();
                                } else {
                                  shouldShowLocation = false;
                                  currentLocation = null;
                                }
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
                                      "${sitter["rating"]}/5",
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
