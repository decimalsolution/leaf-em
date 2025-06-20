import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart'; // Add this import
import 'package:geolocator/geolocator.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/address.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/parent-pages/appointment-screens/view-sitter-profile.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/services/service_location_service.dart';
import 'package:leaf_em/services/users_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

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

  @override
  void initState() {
    super.initState();
    // Don't automatically get location on init
    // _getCurrentLocation();
    _fetchSitters();
    _fetchServices();
    _fetchAddresses();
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

  Future<void> _fetchSitters({List<String>? constantDetailsIds}) async {
    setState(() {
      isSittersLoading = true;
      sittersError = null;
    });
    try {
      final result = await UsersService().fetchAllSitters(
        constantDetailsIds: constantDetailsIds,
      );
      if (result['success'] == true && result['data'] != null) {
        final List<dynamic> data = result['data'];
        sitters = data.map((json) => User.fromJson(json)).toList();
        setState(() {
          isSittersLoading = false;
        });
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
    });
    try {
      final result = await ServiceLocationService().fetchServiceFilters();
      if (result['success'] == true && result['data'] != null) {
        // If the API returns a list of service names directly
        if (result['data'] is List) {
          final services = result['data'];
          setState(() {
            availableServices = services;
            isServicesLoading = false;
            // By default, check all services if none are selected
            if (selectedServices.isEmpty && services.isNotEmpty) {
              selectedServices =
                  services.map<String>((s) => s["_id"] as String).toList();
            }
          });
        } else {
          setState(() {
            servicesError = 'Unexpected data format';
            isServicesLoading = false;
          });
        }
      } else {
        setState(() {
          servicesError = result['message'] ?? 'Failed to fetch services';
          isServicesLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        servicesError = e.toString();
        isServicesLoading = false;
      });
    }
  }

  Future<void> _fetchAddresses() async {
    setState(() {
      isAddressesLoading = true;
      addressesError = null;
    });
    try {
      final userState = context.read<UserBloc>().state;
      if (userState is! UserLoaded) {
        setState(() {
          addressesError = 'User not loaded';
          isAddressesLoading = false;
        });
        return;
      }
      final fetched = await AddressService().fetchAddresses();
      final filteredAddresses =
          fetched.where((a) => a.userId == userState.user.id).toList();
      setState(() {
        userAddresses = filteredAddresses;
        isAddressesLoading = false;
        // Set default selectedLocation to first address id if available
        if (userAddresses.isNotEmpty &&
            (selectedLocation == "Location" ||
                userAddresses.every((a) => a.id != selectedLocation))) {
          selectedLocation = userAddresses.first.id;
          ServiceSelectionState().selectedLocation = userAddresses.first.id;
        }
      });
    } catch (e) {
      setState(() {
        addressesError = e.toString();
        isAddressesLoading = false;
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
                  fontSize: 16,
                  color: AppColors.lightGreen,
                  fontFamily: 'Unbounded-Bold',
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              ProgressDivider(currentStep: 1, totalSteps: 6),
              SizedBox(height: screenHeight * 0.02),
              LocationSelector(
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
                  _fetchSitters(constantDetailsIds: updatedServices);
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
              if (showInfoBox)
                Dismissible(
                  key: ValueKey('info_box'),
                  direction: DismissDirection.horizontal,
                  onDismissed: (_) {
                    setState(() {
                      showInfoBox = false;
                    });
                  },
                  child: InfoBox(
                    onClose: () {
                      setState(() {
                        showInfoBox = false;
                      });
                    },
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                  ),
                ),
              Expanded(
                child: SitterList(
                  sitters: filteredSitters,
                  isSittersLoading: isSittersLoading,
                  sittersError: sittersError,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  onViewProfile: (sitter) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ViewSitterProfile(sitter: sitter),
                      ),
                    );
                  },
                  onSendRequest: (sitter) {
                    ServiceSelectionState().sitterId = sitter.id;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) => RequestServices(sitterId: sitter.id),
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

// LocationSelector widget
class LocationSelector extends StatelessWidget {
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

  const LocationSelector({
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
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            style: TextStyle(
              color: AppColors.gray,
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
            ),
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
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: onSearchChanged,
          ),
          SizedBox(height: screenHeight * 0.01),
          // Horizontal scrollable filter badges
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
    );
  }
}

// InfoBox widget
class InfoBox extends StatelessWidget {
  final VoidCallback onClose;
  final double screenWidth;
  final double screenHeight;
  const InfoBox({
    super.key,
    required this.onClose,
    required this.screenWidth,
    required this.screenHeight,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      margin: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.01,
        vertical: screenHeight * 0.012,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.035),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
        border: Border(left: BorderSide(color: AppColors.lightGreen, width: 6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(right: screenWidth * 0.03),
            child: Icon(
              Icons.info_rounded,
              color: AppColors.lightGreen,
              size: screenWidth * 0.09,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Important',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.004),
                Text(
                  "Be sure to select a saved address to use your saved entry instructions! Otherwise, you'll need to tell your sitter via chat how to enter your property.",
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: screenWidth * 0.01),
          GestureDetector(
            onTap: onClose,
            child: Icon(
              Icons.close,
              color: Colors.black54,
              size: screenWidth * 0.05,
            ),
          ),
        ],
      ),
    );
  }
}

// SitterList widget
class SitterList extends StatelessWidget {
  final List<User> sitters;
  final bool isSittersLoading;
  final String? sittersError;
  final double screenWidth;
  final double screenHeight;
  final void Function(User) onViewProfile;
  final void Function(User) onSendRequest;
  const SitterList({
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
      return Center(child: CircularProgressIndicator());
    } else if (sittersError != null) {
      return Center(child: Text(sittersError!));
    } else if (sitters.isEmpty) {
      return Center(child: Text('No sitters found.'));
    }
    return ListView.builder(
      itemCount: sitters.length,
      itemBuilder: (context, index) {
        final sitter = sitters[index];
        return SitterCard(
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

// SitterCard widget
class SitterCard extends StatelessWidget {
  final User sitter;
  final double screenWidth;
  final double screenHeight;
  final VoidCallback onViewProfile;
  final VoidCallback onSendRequest;
  const SitterCard({
    super.key,
    required this.sitter,
    required this.screenWidth,
    required this.screenHeight,
    required this.onViewProfile,
    required this.onSendRequest,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onViewProfile,
      child: Container(
        margin: EdgeInsets.symmetric(
          vertical: screenHeight * 0.012,
          horizontal: screenWidth * 0.01,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(screenWidth * 0.045),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Accent bar
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(screenWidth * 0.045),
                    bottomLeft: Radius.circular(screenWidth * 0.045),
                  ),
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              // Main content column
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: screenHeight * 0.025,
                    // left: screenWidth * 0.01,
                    right: screenWidth * 0.03,
                    bottom: screenHeight * 0.025,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row: image and details
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile image
                          Container(
                            width: screenWidth * 0.18,
                            height: screenWidth * 0.18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.lightGreen,
                                  AppColors.darkGreen,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.lightGreen.withOpacity(0.25),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(3.0),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/profile.png',
                                  fit: BoxFit.cover,
                                  width: screenWidth * 0.16,
                                  height: screenWidth * 0.16,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.04),
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Name and rating
                                Text(
                                  (sitter.firstName ?? '') +
                                      (sitter.lastName != null
                                          ? ' ' + sitter.lastName!
                                          : ''),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: screenHeight * 0.008),
                                Row(
                                  children: [
                                    // Rating pill (smaller)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.lightGreen.withOpacity(
                                          0.13,
                                        ),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: AppColors.lightGreen,
                                          width: 1,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.yellow[700]!
                                                .withOpacity(0.12),
                                            blurRadius: 4,
                                            offset: Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.star,
                                            color: Colors.yellow[700],
                                            size: 16,
                                            shadows: [
                                              Shadow(
                                                color: Colors.yellow[700]!
                                                    .withOpacity(0.3),
                                                blurRadius: 4,
                                                offset: Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            "${sitter.avgRating?.toStringAsFixed(1) ?? 'N/A'}",
                                            style: TextStyle(
                                              color: AppColors.darkGreen,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13.5,
                                              fontFamily: 'Outfit-Bold',
                                              letterSpacing: 0.1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    // Experience chip (bigger)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: AppColors.lightGreen,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(18),
                                        color: AppColors.lightGreen.withOpacity(
                                          0.08,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.work_outline,
                                            color: AppColors.darkGreen,
                                            size: 17,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            sitter.experience != null
                                                ? "${sitter.experience} yrs exp."
                                                : "Experience N/A",
                                            style: TextStyle(
                                              color: AppColors.darkGreen,
                                              fontFamily: 'Outfit-Bold',
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13.5,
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
                      SizedBox(height: screenHeight * 0.018),
                      // Bottom row: action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: onViewProfile,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.darkGreen,
                                side: BorderSide(
                                  color: AppColors.darkGreen,
                                  width: 1.5,
                                ),
                                textStyle: TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 10),
                              ),
                              child: Text('View Profile'),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: onSendRequest,
                              icon: Icon(
                                Icons.send,
                                size: 16,
                                color: Colors.white,
                              ),
                              label: Text(
                                'Send Request',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Outfit-Medium',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryButton,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
