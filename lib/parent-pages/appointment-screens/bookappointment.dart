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
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/parent-pages/appointment-screens/view-sitter-profile.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/services/service_location_service.dart';
import 'package:leaf_em/services/users_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/utils/string_utils.dart';

import 'package:leaf_em/widgets/appointment_header.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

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
        );
      },
    );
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
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
            child: Column(
              children: [
                AppointmentHeader(
                  title: 'FIND A SITTER',
                  currentStep: 1,
                  totalSteps: 6,
                  screenHeight: screenHeight,
                  icon: Icons.search_rounded,
                ),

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
                              (context) => ViewSitterProfile(sitter: sitter),
                        ),
                      );
                    },
                    onSendRequest: (sitter) {
                      ServiceSelectionState().sitterId = sitter.id;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  AppointmentDateTime(sitterId: sitter.id),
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

// Modern Search Section
class ModernSearchSection extends StatelessWidget {
  final bool isLoadingLocation;
  final String? currentLocation;
  final bool shouldShowLocation;
  final VoidCallback onRefresh;
  final String selectedLocation;
  final ValueChanged<String?> onLocationChanged;
  final String selectedRatingFilter;
  final ValueChanged<String?> onRatingFilterChanged;
  final List<dynamic> availableServices;
  final List<String> selectedServices;
  final bool isServicesLoading;
  final ValueChanged<List<String>> onServicesChanged;
  final ValueChanged<String> onSearchChanged;
  final List<Address> userAddresses;
  final bool isAddressesLoading;
  final String? addressesError;

  const ModernSearchSection({
    super.key,
    required this.isLoadingLocation,
    required this.currentLocation,
    required this.shouldShowLocation,
    required this.onRefresh,
    required this.selectedLocation,
    required this.onLocationChanged,
    required this.selectedRatingFilter,
    required this.onRatingFilterChanged,
    required this.availableServices,
    required this.selectedServices,
    required this.isServicesLoading,
    required this.onServicesChanged,
    required this.onSearchChanged,
    required this.userAddresses,
    required this.isAddressesLoading,
    required this.addressesError,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean Search Field
            TextField(
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
              ),
              decoration: InputDecoration(
                hintText: 'Search for plant sitters...',
                hintStyle: TextStyle(
                  color: AppColors.gray.withOpacity(0.7),
                  fontSize: 16,
                  fontFamily: 'Outfit-Medium',
                ),
                filled: true,
                fillColor: AppColors.neutralBeige.withOpacity(0.3),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.mediumGreen,
                  size: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              onChanged: onSearchChanged,
            ),
            SizedBox(height: screenHeight * 0.015),

            // Enhanced Filter Row
            FilterBadgeRow(
              screenWidth: screenWidth,
              selectedLocation: selectedLocation,
              onLocationChanged: onLocationChanged,
              selectedRatingFilter: selectedRatingFilter,
              onRatingFilterChanged: onRatingFilterChanged,
              availableServices: availableServices,
              selectedServices: selectedServices,
              onServicesChanged: onServicesChanged,
              isServicesLoading: isServicesLoading,
              context: context,
              userAddresses: userAddresses,
              isAddressesLoading: isAddressesLoading,
              addressesError: addressesError,
            ),
          ],
        ),
      ),
    );
  }
}

// Modern Info Box
class ModernInfoBox extends StatelessWidget {
  final VoidCallback onClose;
  final double screenWidth;
  final double screenHeight;

  const ModernInfoBox({
    super.key,
    required this.onClose,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lightbulb_rounded,
                  color: AppColors.lightGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Tip',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-Bold',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.008),
                    Text(
                      "Select a saved address to use your entry instructions automatically. This helps your sitter access your property easily!",
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.darkGreen.withOpacity(0.8),
                        fontFamily: 'Outfit-Medium',
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              GestureDetector(
                onTap: onClose,
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.gray,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Modern Sitter List
class ModernSitterList extends StatelessWidget {
  final List<User> sitters;
  final bool isSittersLoading;
  final String? sittersError;
  final double screenWidth;
  final double screenHeight;
  final void Function(User) onViewProfile;
  final void Function(User) onSendRequest;

  const ModernSitterList({
    super.key,
    required this.sitters,
    required this.isSittersLoading,
    required this.sittersError,
    required this.screenWidth,
    required this.screenHeight,
    required this.onViewProfile,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    if (isSittersLoading) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(screenHeight * 0.025), // Responsive padding
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.lightGreen.withOpacity(0.1),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: screenHeight * 0.06, // Responsive size
                height: screenHeight * 0.06, // Responsive size
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.lightGreen, AppColors.mediumGreen],
                  ),
                  shape: BoxShape.circle,
                ),
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
              SizedBox(height: screenHeight * 0.015), // Responsive spacing
              Text(
                'Finding amazing sitters...',
                style: TextStyle(
                  fontSize: screenHeight * 0.018, // Responsive font size
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-SemiBold',
                ),
              ),
            ],
          ),
        ),
      );
    } else if (sittersError != null) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(screenHeight * 0.02), // Responsive padding
          margin: EdgeInsets.all(screenWidth * 0.04), // Responsive margin
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.coral.withOpacity(0.1),
                AppColors.coral.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.coral.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: AppColors.coral,
                size: screenHeight * 0.05, // Responsive icon size
              ),
              SizedBox(height: screenHeight * 0.015), // Responsive spacing
              Text(
                'Oops! Something went wrong',
                style: TextStyle(
                  fontSize: screenHeight * 0.02, // Responsive font size
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
              SizedBox(height: screenHeight * 0.008), // Responsive spacing
              Text(
                sittersError!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenHeight * 0.016, // Responsive font size
                  color: AppColors.neutralGray,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ],
          ),
        ),
      );
    } else if (sitters.isEmpty) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(screenHeight * 0.02), // Responsive padding
          margin: EdgeInsets.all(screenWidth * 0.04), // Responsive margin
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.lightGreen.withOpacity(0.05),
                AppColors.mediumGreen.withOpacity(0.02),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.lightGreen.withOpacity(0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(
                  screenHeight * 0.015,
                ), // Responsive padding
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.search_off_rounded,
                  color: AppColors.mediumGreen,
                  size: screenHeight * 0.04, // Responsive icon size
                ),
              ),
              SizedBox(height: screenHeight * 0.015), // Responsive spacing
              Text(
                'No sitters found',
                style: TextStyle(
                  fontSize: screenHeight * 0.022, // Responsive font size
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
              SizedBox(height: screenHeight * 0.008), // Responsive spacing
              Text(
                'Try adjusting your filters or search terms',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenHeight * 0.016, // Responsive font size
                  color: AppColors.neutralGray,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: 16),
      itemCount: sitters.length,
      itemBuilder: (context, index) {
        final sitter = sitters[index];
        return ModernSitterCard(
          sitter: sitter,
          screenWidth: screenWidth,
          screenHeight: screenHeight,
          onViewProfile: () => onViewProfile(sitter),
          onSendRequest: () => onSendRequest(sitter),
        );
      },
    );
  }
}

// Modern Sitter Card
class ModernSitterCard extends StatelessWidget {
  final User sitter;
  final double screenWidth;
  final double screenHeight;
  final VoidCallback onViewProfile;
  final VoidCallback onSendRequest;

  const ModernSitterCard({
    super.key,
    required this.sitter,
    required this.screenWidth,
    required this.screenHeight,
    required this.onViewProfile,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top section with profile and basic info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Clean profile image
                CircleAvatar(
                  radius: screenWidth * 0.09,
                  backgroundImage: AssetImage('assets/images/profile.png'),
                ),
                SizedBox(width: screenWidth * 0.04),
                // Enhanced details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${sitter.firstName ?? ''} ${sitter.lastName ?? ''}"
                            .trim(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit-Bold',
                          color: AppColors.darkGreen,
                          letterSpacing: 0.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: screenHeight * 0.008),
                      // Enhanced badges row
                      Row(
                        children: [
                          // Modern rating badge
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.amber.withOpacity(0.15),
                                  Colors.orange.withOpacity(0.1),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.amber.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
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
                                    fontSize: 13,
                                    fontFamily: 'Outfit-Bold',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8),
                          // Experience badge
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.lightGreen.withOpacity(0.15),
                                  AppColors.mediumGreen.withOpacity(0.1),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.eco_rounded,
                                  color: AppColors.mediumGreen,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  sitter.experience != null
                                      ? "${sitter.experience} years experience"
                                      : "Experience varies",
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontFamily: 'Outfit-SemiBold',
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            // Enhanced action buttons
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.lightGreen.withOpacity(0.6),
                        width: 1.5,
                      ),
                    ),
                    child: OutlinedButton(
                      onPressed: onViewProfile,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkGreen,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 18,
                            color: AppColors.mediumGreen,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'View Profile',
                            style: TextStyle(
                              fontFamily: 'Outfit-SemiBold',
                              fontSize: 15,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryButton,
                          AppColors.primaryButton.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryButton.withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: onSendRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Send Request',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Outfit-SemiBold',
                              fontSize: 15,
                            ),
                          ),
                        ],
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
  }
}

// FilterBadgeRow widget
class FilterBadgeRow extends StatelessWidget {
  final double screenWidth;
  final String selectedLocation;
  final ValueChanged<String?> onLocationChanged;
  final String selectedRatingFilter;
  final ValueChanged<String?> onRatingFilterChanged;
  final List<dynamic> availableServices;
  final List<String> selectedServices;
  final ValueChanged<List<String>> onServicesChanged;
  final bool isServicesLoading;
  final BuildContext context;
  final List<Address> userAddresses;
  final bool isAddressesLoading;
  final String? addressesError;

  const FilterBadgeRow({
    super.key,
    required this.screenWidth,
    required this.selectedLocation,
    required this.onLocationChanged,
    required this.selectedRatingFilter,
    required this.onRatingFilterChanged,
    required this.availableServices,
    required this.selectedServices,
    required this.onServicesChanged,
    required this.isServicesLoading,
    required this.context,
    required this.userAddresses,
    required this.isAddressesLoading,
    required this.addressesError,
  });

  @override
  Widget build(BuildContext context) {
    // Map selectedLocation (id) to addressName
    String locationLabel = "Location";
    if (selectedLocation != "Location") {
      final address = userAddresses.firstWhere(
        (a) => a.id == selectedLocation,
        orElse:
            () => Address(
              id: '',
              userId: '',
              addressName: '',
              isPrimary: false,
              label: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
      );
      if (address.id.isNotEmpty && address.addressName.isNotEmpty) {
        locationLabel = address.addressName;
      }
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterBadge(
            label: locationLabel,
            icon: Icons.location_on,
            onTap: () async {
              final result = await showModalBottomSheet<String>(
                context: this.context,
                builder:
                    (ctx) => _LocationDropdownSheet(
                      selected: selectedLocation,
                      addresses: userAddresses,
                      isLoading: isAddressesLoading,
                      error: addressesError,
                    ),
              );
              if (result != null) onLocationChanged(result);
            },
          ),
          SizedBox(width: 8),
          FilterBadge(
            label:
                selectedServices.isEmpty
                    ? "Services"
                    : "${selectedServices.length} Service${selectedServices.length == 1 ? '' : 's'}",
            icon: Icons.miscellaneous_services,
            onTap: () async {
              final result = await showModalBottomSheet<List<String>>(
                context: this.context,
                isScrollControlled: true,
                builder:
                    (context) => _ServicesBottomSheet(
                      availableServices: availableServices,
                      selectedServices: selectedServices,
                    ),
              );
              if (result != null) onServicesChanged(result);
            },
            isLoading: isServicesLoading,
          ),
          SizedBox(width: 8),
          FilterBadge(
            label: selectedRatingFilter,
            icon: Icons.star,
            onTap: () async {
              final result = await showModalBottomSheet<String>(
                context: this.context,
                builder:
                    (ctx) =>
                        _RatingDropdownSheet(selected: selectedRatingFilter),
              );
              if (result != null) onRatingFilterChanged(result);
            },
          ),
        ],
      ),
    );
  }
}

class FilterBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isLoading;
  const FilterBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isLoading = false,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.darkGreen, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.darkGreen, size: 18),
            SizedBox(width: 6),
            isLoading
                ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.darkGreen,
                  ),
                )
                : Text(
                  label,
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Medium',
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            Icon(Icons.arrow_drop_down, color: AppColors.darkGreen, size: 18),
          ],
        ),
      ),
    );
  }
}

// Helper bottom sheets for dropdowns
class _LocationDropdownSheet extends StatelessWidget {
  final String selected;
  final List<Address> addresses;
  final bool isLoading;
  final String? error;
  const _LocationDropdownSheet({
    super.key,
    required this.selected,
    required this.addresses,
    this.isLoading = false,
    this.error,
  });
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      initialChildSize: 0.9,
      builder: (context, scrollController) {
        if (isLoading) {
          return Center(child: CircularProgressIndicator());
        }
        if (error != null) {
          return Center(child: Text(error!));
        }
        if (addresses.isEmpty) {
          return Center(child: Text('No saved addresses found.'));
        }
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
            shrinkWrap: true,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                'Select Location',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
              SizedBox(height: 8),
              Divider(),
              SizedBox(height: 8),
              ...addresses.map(
                (address) => Container(
                  decoration: BoxDecoration(
                    color:
                        selected == address.id
                            ? AppColors.lightGreen.withOpacity(0.15)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      address.addressName,
                      style: TextStyle(
                        fontWeight:
                            selected == address.id
                                ? FontWeight.bold
                                : FontWeight.normal,
                        color: AppColors.darkGreen,
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    subtitle:
                        address.address != null
                            ? Text(
                              address.address!,
                              style: TextStyle(
                                color: AppColors.darkGreen.withOpacity(0.7),
                                fontSize: 14,
                                fontFamily: 'Outfit',
                              ),
                            )
                            : null,
                    trailing:
                        selected == address.id
                            ? Icon(Icons.check, color: AppColors.darkGreen)
                            : null,
                    onTap: () => Navigator.of(context).pop(address.id),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RatingDropdownSheet extends StatelessWidget {
  final String selected;
  const _RatingDropdownSheet({super.key, required this.selected});
  @override
  Widget build(BuildContext context) {
    final ratings = ['All Ratings', '1 +', '2 +', '3 +', '4 +', '5'];
    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      initialChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
            shrinkWrap: true,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                'Select Rating',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
              SizedBox(height: 8),
              Divider(),
              SizedBox(height: 8),
              ...ratings.map(
                (r) => Container(
                  decoration: BoxDecoration(
                    color:
                        selected == r
                            ? AppColors.lightGreen.withOpacity(0.15)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      r,
                      style: TextStyle(
                        fontWeight:
                            selected == r ? FontWeight.bold : FontWeight.normal,
                        color: AppColors.darkGreen,
                        fontSize: 14,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    trailing:
                        selected == r
                            ? Icon(Icons.check, color: AppColors.darkGreen)
                            : null,
                    onTap: () => Navigator.of(context).pop(r),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Add this new bottom sheet for services selection
class _ServicesBottomSheet extends StatefulWidget {
  final List<dynamic> availableServices;
  final List<String> selectedServices;
  const _ServicesBottomSheet({
    super.key,
    required this.availableServices,
    required this.selectedServices,
  });
  @override
  State<_ServicesBottomSheet> createState() => _ServicesBottomSheetState();
}

class _ServicesBottomSheetState extends State<_ServicesBottomSheet> {
  late List<String> _selected;
  @override
  void initState() {
    super.initState();
    _selected = List<String>.from(widget.selectedServices);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.8,
      minChildSize: 0.3,
      initialChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: EdgeInsets.only(top: 12, bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Heading
                    Text(
                      'Select Services',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: 8),
                    Divider(),
                    // Selected chips
                    if (_selected.isNotEmpty) ...[
                      SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children:
                              _selected.map((service) {
                                final serviceName =
                                    widget.availableServices.firstWhere(
                                      (s) => s["_id"] == service,
                                      orElse: () => {"name": "Unknown"},
                                    )["name"];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: Chip(
                                    label: Text(
                                      StringUtils.capitalizeWords(
                                        serviceName ?? '',
                                      ),
                                    ),
                                    backgroundColor: AppColors.lightGreen
                                        .withOpacity(0.2),
                                    labelStyle: TextStyle(
                                      color: AppColors.darkGreen,
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                    deleteIcon: Icon(Icons.close, size: 18),
                                    onDeleted: () {
                                      setState(() {
                                        _selected.remove(service);
                                      });
                                    },
                                  ),
                                );
                              }).toList(),
                        ),
                      ),
                      SizedBox(height: 8),
                      Divider(),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 8),
              // Scrollable area for checkboxes
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView(
                    controller: scrollController,
                    children: [
                      ...widget.availableServices.map(
                        (service) => Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color:
                                    _selected.contains(service["_id"])
                                        ? AppColors.lightGreen.withOpacity(0.15)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: CheckboxListTile(
                                value: _selected.contains(service["_id"]),
                                title: Text(
                                  StringUtils.capitalizeWords(
                                    service['name'] ?? '',
                                  ),
                                  style: TextStyle(
                                    fontWeight:
                                        _selected.contains(service["_id"])
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                    color: AppColors.darkGreen,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                                activeColor: AppColors.darkGreen,
                                onChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _selected.add(service["_id"]);
                                    } else {
                                      _selected.remove(service["_id"]);
                                    }
                                  });
                                },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                            ),
                            SizedBox(height: 3),
                          ],
                        ),
                      ),
                      SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              // Sticky action buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('Cancel'),
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(_selected),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.darkGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text('Save'),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
