import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart'; // Add this import
import 'package:geolocator/geolocator.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/address.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-date-time.dart';
import 'package:leaf_em/parent-pages/appointment-screens/view-sitter-profile.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/services/service_location_service.dart';
import 'package:leaf_em/services/users_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/appointment_header.dart';

import 'widgets/info_box.dart';
// Import the new component files
import 'widgets/search_section.dart';
import 'widgets/sitter_components.dart';

class Bookappointment extends StatefulWidget {
  final String? sitterId;
  const Bookappointment({super.key, this.sitterId});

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
  bool shouldShowLocation = false;

  List<dynamic> availableServices = [];
  bool isServicesLoading = true;
  String? servicesError;

  List<User> sitters = [];
  bool isSittersLoading = true;
  String? sittersError;

  List<Address> userAddresses = [];
  bool isAddressesLoading = true;
  String? addressesError;

  String sitterSearchQuery = '';
  bool _hasShownSitterDialog = false;

  // New state flags
  bool servicesLoaded = false;
  bool addressesLoaded = false;

  @override
  void initState() {
    super.initState();
    print("sitterId: ${widget.sitterId}");
    _fetchServices();
    _fetchAddresses();
  }

  // Helper to coordinate fetching sitters only when both filters are loaded and location is valid
  void _tryFetchSitters() {
    if (servicesLoaded && addressesLoaded && selectedLocation != "Location") {
      _fetchSitters(
        constantDetailsIds: selectedServices,
        locationId: selectedLocation,
      );
    }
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

  Future<void> _fetchSitters({
    List<String>? constantDetailsIds,
    String? locationId,
  }) async {
    setState(() {
      isSittersLoading = true;
      sittersError = null;
    });
    try {
      final result = await UsersService().fetchAllSitters(
        constantDetailsIds:
            (constantDetailsIds != null && constantDetailsIds.isNotEmpty)
                ? constantDetailsIds
                : selectedServices,
        locationId: locationId,
      );
      if (result['success'] == true && result['data'] != null) {
        final List<dynamic> data = result['data'];
        sitters = data.map((json) => User.fromJson(json)).toList();
        setState(() {
          isSittersLoading = false;
        });

        if (widget.sitterId != null && !_hasShownSitterDialog) {
          _hasShownSitterDialog = true;
          _checkSitterAvailability();
        }
      } else {
        setState(() {
          sittersError = result['message'] ?? 'Failed to fetch sitters';
          isSittersLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        sittersError = e.toString();
        isSittersLoading = false;
      });
    }
  }

  Future<void> _fetchServices() async {
    setState(() {
      isServicesLoading = true;
      servicesError = null;
      servicesLoaded = false;
    });
    try {
      final result = await ServiceLocationService().fetchServiceFilters();
      if (result['success'] == true && result['data'] != null) {
        if (result['data'] is List) {
          final services = result['data'];
          setState(() {
            availableServices = services;
            isServicesLoading = false;
            servicesLoaded = true;
            if (selectedServices.isEmpty && services.isNotEmpty) {
              selectedServices =
                  services.map<String>((s) => s["_id"] as String).toList();
            }
          });
          _tryFetchSitters();
        } else {
          setState(() {
            servicesError = 'Unexpected data format';
            isServicesLoading = false;
            servicesLoaded = false;
          });
        }
      } else {
        setState(() {
          servicesError = result['message'] ?? 'Failed to fetch services';
          isServicesLoading = false;
          servicesLoaded = false;
        });
      }
    } catch (e) {
      setState(() {
        servicesError = e.toString();
        isServicesLoading = false;
        servicesLoaded = false;
      });
    }
  }

  Future<void> _fetchAddresses() async {
    setState(() {
      isAddressesLoading = true;
      addressesError = null;
      addressesLoaded = false;
    });
    try {
      final userState = context.read<UserBloc>().state;
      if (userState is! UserLoaded) {
        setState(() {
          addressesError = 'User not loaded';
          isAddressesLoading = false;
          addressesLoaded = false;
        });
        return;
      }
      final fetched = await AddressService().fetchAddresses();
      final filteredAddresses =
          fetched.where((a) => a.userId == userState.user.id).toList();
      setState(() {
        userAddresses = filteredAddresses;
        isAddressesLoading = false;
        addressesLoaded = true;
        if (userAddresses.isNotEmpty &&
            (selectedLocation == "Location" ||
                userAddresses.every((a) => a.id != selectedLocation))) {
          selectedLocation = userAddresses.first.id;
          ServiceSelectionState().selectedLocation = userAddresses.first.id;
        }
      });
      _tryFetchSitters();
    } catch (e) {
      setState(() {
        addressesError = e.toString();
        isAddressesLoading = false;
        addressesLoaded = false;
      });
    }
  }

  List<User> getFilteredSitters() {
    if (selectedRatingFilter == 'All Ratings') {
      // Filter by search query if present
      return _filterSittersBySearch(sitters);
    }
    double filterValue = double.parse(
      selectedRatingFilter!.replaceAll(' +', ''),
    );
    final filteredByRating =
        sitters.where((sitter) {
          double rating = sitter.avgRating ?? 0.0;
          return rating >= filterValue;
        }).toList();
    return _filterSittersBySearch(filteredByRating);
  }

  List<User> _filterSittersBySearch(List<User> input) {
    if (sitterSearchQuery.trim().isEmpty) return input;
    final query = sitterSearchQuery.trim().toLowerCase();
    return input.where((sitter) {
      final first = (sitter.firstName ?? '').toLowerCase();
      final last = (sitter.lastName ?? '').toLowerCase();
      return first.contains(query) || last.contains(query);
    }).toList();
  }

  void _checkSitterAvailability() {
    if (widget.sitterId == null) return;

    // Find the sitter in the fetched list
    final targetSitter = sitters.firstWhere(
      (sitter) => sitter.id == widget.sitterId,
      orElse:
          () => User(
            id: '',
            firstName: '',
            lastName: '',
            email: '',
            password: '',
            role: '',
            status: '',
            isActive: false,
            isVerified: false,
            isOnboarded: false,
            tosAccepted: false,
            isCheckerStatus: false,
            currentStep: '',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
    );

    if (targetSitter.id.isNotEmpty) {
      // Sitter is available, show proceed dialog
      _showSitterAvailableDialog(targetSitter);
    } else {
      // Sitter is not available, show not available dialog
      _showSitterNotAvailableDialog();
    }
  }

  void _showSitterAvailableDialog(User sitter) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.all(screenWidth * 0.06),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sitter info section
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: screenWidth * 0.08,
                        backgroundImage: AssetImage(
                          'assets/images/profile.png',
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${sitter.firstName ?? ''} ${sitter.lastName ?? ''}"
                                  .trim(),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Outfit-Bold',
                                color: AppColors.darkGreen,
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  color: Colors.amber[700],
                                  size: 16,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "${sitter.avgRating?.toStringAsFixed(1) ?? 'N/A'}",
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-SemiBold',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: screenHeight * 0.025),

                // Title and description
                Text(
                  'Sitter Available!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.015),
                Text(
                  'This sitter is available for booking. Would you like to proceed with this sitter or choose another one?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.darkGreen.withOpacity(0.8),
                    fontFamily: 'Outfit-Medium',
                    height: 1.4,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ServiceSelectionState().clearSelections();
                          // Stay on current screen to choose another sitter
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.darkGreen,
                          side: BorderSide(
                            color: AppColors.lightGreen,
                            width: 2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          'Choose Another',
                          style: TextStyle(
                            fontFamily: 'Outfit-SemiBold',
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.03),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          // Validate address selection before proceeding
                          if (!_validateAddressSelection()) {
                            _showAddressSelectionErrorDialog();
                            return;
                          }
                          // Proceed with this sitter - navigate to RequestServices
                          ServiceSelectionState().sitterId = sitter.id;
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      AppointmentDateTime(sitterId: sitter.id),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          'Proceed',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Outfit-SemiBold',
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSitterNotAvailableDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.all(screenWidth * 0.06),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_off_rounded,
                      color: AppColors.coral,
                      size: 40,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.025),

                  // Title and description
                  Text(
                    'Sitter Not Available',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  Text(
                    'This sitter is currently not available for booking. Please choose another sitter from the list below.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.darkGreen.withOpacity(0.8),
                      fontFamily: 'Outfit-Medium',
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // Action button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Stay on current screen to choose another sitter
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Choose Another Sitter',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Outfit-SemiBold',
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddressSelectionErrorDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.all(screenWidth * 0.06),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_off_rounded,
                    color: AppColors.coral,
                    size: 40,
                  ),
                ),
                SizedBox(height: screenHeight * 0.025),

                // Title and description
                Text(
                  'Address Required',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.015),
                Text(
                  'Please select an address from the location dropdown before sending a request to the sitter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.darkGreen.withOpacity(0.8),
                    fontFamily: 'Outfit-Medium',
                    height: 1.4,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),

                // Action button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      'Select Address',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Outfit-SemiBold',
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _validateAddressSelection() {
    return selectedLocation != "Location" && selectedLocation.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final filteredSitters = getFilteredSitters();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Container(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: screenWidth * 0.04),
            child: Column(
              children: [
                AppointmentHeader(
                  title: 'FIND A SITTER',
                  currentStep: 1,
                  totalSteps: 6,
                  screenHeight: screenHeight,
                  icon: Icons.search_rounded,
                  onBackPressed: () {
                    Navigator.of(context).pop();
                  },
                ),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                    ),
                    child: Column(
                      children: [
                        // Enhanced Search & Filter Section
                        ModernSearchSection(
                          isLoadingLocation: isLoadingLocation,
                          currentLocation: currentLocation,
                          shouldShowLocation: shouldShowLocation,
                          onRefresh: _getCurrentLocation,
                          selectedLocation: selectedLocation,
                          onLocationChanged: (value) {
                            setState(() {
                              selectedLocation = value ?? "Location";
                              ServiceSelectionState().selectedLocation = value;
                              if (value != null && value != "Location") {
                                _getCurrentLocation();
                              } else {
                                shouldShowLocation = false;
                                currentLocation = null;
                              }
                            });
                            // Only fetch sitters if both filters are loaded and location is valid
                            if (value != null && value != "Location") {
                              _tryFetchSitters();
                            }
                          },
                          selectedRatingFilter: selectedRatingFilter!,
                          onRatingFilterChanged: (value) {
                            setState(() {
                              selectedRatingFilter = value ?? 'All Ratings';
                            });
                          },
                          availableServices: availableServices,
                          selectedServices: selectedServices,
                          isServicesLoading: isServicesLoading,
                          onServicesChanged: (updatedServices) {
                            setState(() {
                              selectedServices = updatedServices;
                            });
                            // Only fetch sitters if both filters are loaded and location is valid
                            if (selectedLocation != "Location") {
                              _tryFetchSitters();
                            }
                          },
                          onSearchChanged: (value) {
                            setState(() {
                              sitterSearchQuery = value;
                            });
                          },
                          userAddresses: userAddresses,
                          isAddressesLoading: isAddressesLoading,
                          addressesError: addressesError,
                        ),

                        // Info Box
                        if (showInfoBox)
                          ModernInfoBox(
                            onClose: () {
                              setState(() {
                                showInfoBox = false;
                              });
                            },
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                          ),

                        // Enhanced Sitter List
                        Expanded(
                          child: ModernSitterList(
                            sitters: filteredSitters,
                            isSittersLoading: isSittersLoading,
                            sittersError: sittersError,
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                            onViewProfile: (sitter) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          ViewSitterProfile(sitter: sitter),
                                ),
                              );
                            },
                            onSendRequest: (sitter) {
                              if (!_validateAddressSelection()) {
                                _showAddressSelectionErrorDialog();
                                return;
                              }
                              ServiceSelectionState().sitterId = sitter.id;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => AppointmentDateTime(
                                        sitterId: sitter.id,
                                      ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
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
