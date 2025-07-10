import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/parentprofile.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/widgets/profile_progress_header.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddresstoCompleteProfile extends StatefulWidget {
  final String userType;
  const AddresstoCompleteProfile({super.key, required this.userType});

  @override
  State<AddresstoCompleteProfile> createState() =>
      _AddresstoCompleteProfileState();
}

class _AddresstoCompleteProfileState extends State<AddresstoCompleteProfile> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController zipCodeController = TextEditingController();
  final TextEditingController apartmentNumberController =
      TextEditingController();
  final TextEditingController entryInstructionsController =
      TextEditingController();
  final TextEditingController addnewaddressController = TextEditingController();
  final TextEditingController street1Controller = TextEditingController();
  final TextEditingController street2Controller = TextEditingController();

  late int currentStep;
  late int totalSteps;
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  LatLng? _selectedPosition;
  double _radius = 5; // Initialize in miles, default to 5 miles
  bool _mapInitialized = false;
  Map<String, dynamic>? _pendingServiceAreaData;

  // Validation state variables
  String? _locationError;
  String? _stateError;
  String? _cityError;
  String? _zipCodeError;
  String? _street1Error;
  String? _street2Error;
  String? _apartmentError;
  String? _entryInstructionsError;

  // Selected state value for dropdown
  String? selectedState;

  // Loading state for button
  bool _isLoading = false;
  bool _isPrefillingAddress = false;

  final AuthService _authService = AuthService();

  // Add the valid states list at the class level
  final List<String> validStates = [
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
  ];

  // Validation functions
  bool _validateAllFields() {
    bool isValid = true;

    _validateLocation(locationController.text);
    _validateState(selectedState ?? '');
    _validateCity(cityController.text);
    _validateZipCode(zipCodeController.text);
    _validateStreet1(street1Controller.text);
    _validateStreet2(street2Controller.text);

    if (widget.userType == 'Plant Parent') {
      _validateApartmentNumber(apartmentNumberController.text);
      _validateEntryInstructions(entryInstructionsController.text);
    }

    // Check if any validation errors exist
    if (_locationError != null ||
        _stateError != null ||
        _cityError != null ||
        _zipCodeError != null ||
        _street1Error != null ||
        _street2Error != null ||
        (widget.userType == 'Plant Parent' && _apartmentError != null) ||
        (widget.userType == 'Plant Parent' &&
            _entryInstructionsError != null)) {
      isValid = false;
    }

    return isValid;
  }

  void _validateLocation(String value) {
    setState(() {
      _locationError = Validators.validateLocationEnhanced(value);
    });
  }

  void _validateState(String value) {
    setState(() {
      _stateError = Validators.validateState(value);
    });
  }

  void _validateCity(String value) {
    setState(() {
      _cityError = Validators.validateCity(value);
    });
  }

  void _validateZipCode(String value) {
    setState(() {
      _zipCodeError = Validators.validateZipCodeEnhanced(value);
    });
  }

  void _validateStreet1(String value) {
    setState(() {
      _street1Error = Validators.validateStreetAddress(value);
    });
  }

  void _validateStreet2(String value) {
    setState(() {
      _street2Error = Validators.validateStreet2(value);
    });
  }

  void _validateApartmentNumber(String value) {
    setState(() {
      _apartmentError = Validators.validateApartmentNumber(value);
    });
  }

  void _validateEntryInstructions(String value) {
    setState(() {
      _entryInstructionsError = Validators.validateEntryInstructions(value);
    });
  }

  Set<Marker> _markers = {
    Marker(
      markerId: MarkerId('selectedLocation'),
      position: LatLng(0, 0),
      infoWindow: InfoWindow(title: 'Selected Location'),
    ),
  };

  double metersToMiles(double meters) {
    return meters / 1609.34;
  }

  double milesToMeters(double miles) {
    return miles * 1609.34;
  }

  @override
  void initState() {
    super.initState();
    if (widget.userType == 'Plant Parent') {
      _getCurrentLocation();
    } else {
      _getCurrentLocation();
      setState(() {
        _isPrefillingAddress = true;
        _radius = 5.0; // Initialize to 5 miles
      });
      _fetchAndPrefillServiceArea();
    }
  }

  @override
  void dispose() {
    apartmentNumberController.dispose();
    locationController.dispose();
    stateController.dispose();
    cityController.dispose();
    zipCodeController.dispose();
    _mapController?.dispose();
    addnewaddressController.dispose();
    entryInstructionsController.dispose();
    street1Controller.dispose();
    street2Controller.dispose();
    super.dispose();
  }

  // Function to get the current location and set the initial position
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.coral,
          content: Text(
            'Location services are disabled.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.coral,
            content: Text(
              'Location permission denied.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontFamily: 'Outfit-Thin',
              ),
            ),
          ),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.coral,
          content: Text(
            'Location permission permanently denied.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Location request timed out');
        },
      );
      if (!mounted) return;
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _selectedPosition = _currentPosition;
        _radius = 5.0; // Set to 5 miles
        _updateAddressFromLatLng(_currentPosition!);
        _updateMarker(_currentPosition!);
      });
    } catch (e) {
      print("error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Error fetching location. Please try again.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
    }
  }

  // Function to update the marker on the map
  void _updateMarker(LatLng position) {
    setState(() {
      _markers = {
        Marker(
          markerId: MarkerId('addnewaddressController'),
          position: position,
          infoWindow: InfoWindow(title: addnewaddressController.text),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      };
    });
  }

  // Function to update the address from latitude and longitude
  Future<void> _updateAddressFromLatLng(LatLng position) async {
    print("position: $position");
    try {
      final url =
          'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${position.latitude}&lon=${position.longitude}&zoom=18';
      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(
          headers: {'User-Agent': 'LeafemFlutter/1.0 (contact@leafem.com)'},
        ),
      );
      print("response: ${response.data}");
      if (response.statusCode == 200) {
        final data = response.data;
        final address = data['display_name'] ?? 'Unknown address';
        final addressDetails = data['address'] ?? {};
        // Extract fields
        final street1 = [
          addressDetails['house_number'],
          addressDetails['road'],
        ].where((e) => e != null && e.toString().trim().isNotEmpty).join(' ');
        final street2 = [
          addressDetails['neighbourhood'],
          addressDetails['suburb'],
        ].where((e) => e != null && e.toString().trim().isNotEmpty).join(', ');
        final city =
            addressDetails['city'] ??
            addressDetails['town'] ??
            addressDetails['village'] ??
            '';
        final state = addressDetails['state'] ?? '';
        final zip = addressDetails['postcode'] ?? '';
        if (!mounted) return;
        setState(() {
          addnewaddressController.text = address;
          street1Controller.text = street1;
          street2Controller.text = street2;
          cityController.text = city;
          zipCodeController.text = zip;
          // Validate state before setting it
          selectedState = validStates.contains(state) ? state : null;
          if (selectedState == null && state.isNotEmpty) {
            print("Warning: Received invalid state from geocoding: $state");
          }
        });
      } else {
        throw Exception('Failed to reverse geocode');
      }
    } catch (e) {
      print('Error reverse geocoding: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Error fetching address. Please try again.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
    }
  }

  // Function to search for an address using Nominatim API
  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) return;

    try {
      final url =
          'https://nominatim.openstreetmap.org/search?format=jsonv2&q=${Uri.encodeQueryComponent(query)}&addressdetails=1&limit=1';
      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(
          headers: {'User-Agent': 'LeafemFlutter/1.0 (contact@leafem.com)'},
        ),
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data.isNotEmpty) {
          final result = data[0];
          final newPosition = LatLng(
            double.parse(result['lat']),
            double.parse(result['lon']),
          );

          if (!mounted) return;
          setState(() {
            _selectedPosition = newPosition;
            addnewaddressController.text = result['display_name'] ?? query;
            _updateMarker(newPosition);
          });

          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: newPosition, zoom: 12),
            ),
          );
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                'No results found for "${query}".',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontFamily: 'Outfit-Thin',
                ),
              ),
            ),
          );
        }
      } else {
        throw Exception('Failed to search address');
      }
    } catch (e) {
      print('Error searching address: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Error searching address. Please try again.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _fetchAndPrefillServiceArea() async {
    try {
      final accessToken = _authService.getAccessToken();
      if (accessToken == null) {
        setState(() {
          _isPrefillingAddress = false;
        });
        return;
      }
      final dio = _authService.getDio();
      final response = await dio.get(
        '$apiBaseUrl/service-areas/onboarding-service-area',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'];
        if (!_mapInitialized) {
          _pendingServiceAreaData = data;
        } else {
          _applyServiceAreaPrefill(data);
        }
      }
    } catch (e) {
      print('Error fetching onboarding service area: $e');
    } finally {
      setState(() {
        _isPrefillingAddress = false;
      });
    }
  }

  void _applyServiceAreaPrefill(Map<String, dynamic> data) {
    setState(() {
      locationController.text = data['address_name'] ?? '';
      // Validate state before setting it
      final fetchedState = data['state'] ?? '';
      selectedState = validStates.contains(fetchedState) ? fetchedState : null;
      cityController.text = data['city'] ?? '';
      zipCodeController.text = data['postal_code'] ?? '';
      street1Controller.text = data['street_address'] ?? '';
      street2Controller.text = data['street2'] ?? '';
      addnewaddressController.text = data['address'] ?? '';

      if (data['lat'] != null && data['lng'] != null) {
        final lat = double.tryParse(data['lat'].toString());
        final lng = double.tryParse(data['lng'].toString());
        if (lat != null && lng != null) {
          _selectedPosition = LatLng(lat, lng);
          _updateMarker(_selectedPosition!);
          if (_mapController != null) {
            _mapController!.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(target: _selectedPosition!, zoom: 14),
              ),
            );
          }
        }
      }

      // Handle radius in miles
      if (data['radius'] != null) {
        final radius = double.tryParse(data['radius'].toString());
        if (radius != null) {
          _radius = radius.clamp(0.0, 50.0); // Ensure radius is within bounds
        } else {
          _radius = 5.0; // Default to 5 miles if parsing fails
        }
      } else {
        _radius = 5.0; // Default to 5 miles if no radius data
      }
    });
  }

  Widget _buildGoogleMap({
    required LatLng selectedPosition,
    required Set<Marker> markers,
    bool scrollGesturesEnabled = true,
    bool showRadius = false,
    double radius = 0,
    void Function(LatLng)? onTap,
    required void Function(GoogleMapController) onMapCreated,
  }) {
    return GoogleMap(
      key: UniqueKey(),
      scrollGesturesEnabled: scrollGesturesEnabled,
      initialCameraPosition: CameraPosition(target: selectedPosition, zoom: 14),
      markers: markers,
      circles:
          showRadius
              ? {
                Circle(
                  circleId: CircleId('serviceArea'),
                  center: selectedPosition,
                  radius: milesToMeters(
                    radius,
                  ), // Convert miles to meters for the circle
                  fillColor: Colors.green.withOpacity(0.3),
                  strokeWidth: 2,
                  strokeColor: Colors.green,
                ),
              }
              : {},
      onMapCreated: onMapCreated,
      onTap: onTap,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
        Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
      },
    );
  }

  Widget _buildFieldLabel(String label, bool isRequired) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.coral,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRadiusSlider(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.location_on,
                  color: AppColors.darkGreen,
                  size: 16,
                ),
              ),
              SizedBox(width: 8),
              Text(
                "Service Radius: ${_radius.toStringAsFixed(0)} miles",
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4.0,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.0),
              overlayShape: RoundSliderOverlayShape(overlayRadius: 16.0),
              activeTrackColor: AppColors.lightGreen,
              inactiveTrackColor: AppColors.neutralBeige,
              thumbColor: AppColors.darkGreen,
              overlayColor: AppColors.lightGreen.withOpacity(0.3),
            ),
            child: Slider(
              value: _radius,
              min: 0,
              max: 50,
              divisions: 50,
              onChanged: (newMiles) {
                setState(() {
                  _radius = newMiles;
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTickLabel("0"),
                _buildTickLabel("10"),
                _buildTickLabel("20"),
                _buildTickLabel("30"),
                _buildTickLabel("40"),
                _buildTickLabel("50"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTickLabel(String value) {
    return Text(
      "$value mi",
      style: TextStyle(
        fontSize: 10,
        color: AppColors.gray,
        fontFamily: 'Outfit-Regular',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(140),
        child: SafeArea(
          child: ProfileProgressHeader(
            userType: widget.userType,
            currentStep: 2,
            totalSteps: widget.userType == 'Plant Parent' ? 2 : 5,
            stepTitle:
                widget.userType == 'Plant Parent'
                    ? 'Add Parent Address'
                    : 'Add Sitter Address',
            onProfileTap: () {
              widget.userType == 'Plant Parent'
                  ? Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => Parentprofile(isLimitedView: true),
                    ),
                  )
                  : Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => SitterProfile(isLimitedView: true),
                    ),
                  );
            },
            onSkip: () {
              widget.userType == 'Plant Parent'
                  ? Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => MainScreen(initialIndex: 0),
                    ),
                  )
                  : Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              SitterBackground(userType: widget.userType),
                    ),
                  );
            },
          ),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.04,
                        vertical: screenHeight * 0.01,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Location Name', true),
                              SizedBox(height: 8),
                              CustomTextInput(
                                controller: locationController,
                                placeholder: 'Enter Location (Home/Office)',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                hasError: _locationError != null,
                                errorText: _locationError,
                                onChanged: (value) {
                                  _validateLocation(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              _buildFieldLabel('State', true),
                              SizedBox(height: 8),
                              CustomSearchableDropdown(
                                hintText: 'Select States',
                                items:
                                    validStates, // Use the validStates list here
                                initialValue: selectedState,
                                hasError: _stateError != null,
                                errorText: _stateError,
                                onChanged: (value) {
                                  setState(() {
                                    selectedState = value;
                                  });
                                  _validateState(value!);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              _buildFieldLabel('City', true),
                              SizedBox(height: 8),
                              CustomTextInput(
                                controller: cityController,
                                placeholder: 'Enter City',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                hasError: _cityError != null,
                                errorText: _cityError,
                                onChanged: (value) {
                                  _validateCity(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              _buildFieldLabel('Zip Code', true),
                              SizedBox(height: 8),
                              CustomTextInput(
                                controller: zipCodeController,
                                placeholder: 'Enter Zip Code',
                                maxLines: 1,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(5),
                                ],
                                hasError: _zipCodeError != null,
                                errorText: _zipCodeError,
                                onChanged: (value) {
                                  _validateZipCode(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              _buildFieldLabel('Street Address 1', true),
                              SizedBox(height: 8),
                              CustomTextInput(
                                placeholder: 'Enter Street Address',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                controller: street1Controller,
                                hasError: _street1Error != null,
                                errorText: _street1Error,
                                onChanged: (value) {
                                  _validateStreet1(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              _buildFieldLabel('Street Address 2', false),
                              SizedBox(height: 8),
                              CustomTextInput(
                                placeholder:
                                    'Enter Additional Address Info (Optional)',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                controller: street2Controller,
                              ),
                              if (widget.userType == 'Plant Parent') ...[
                                SizedBox(height: screenHeight * 0.01),
                                _buildFieldLabel('Apartment Number', true),
                                SizedBox(height: 8),
                                CustomTextInput(
                                  placeholder: 'Enter Apartment Number',
                                  maxLines: 1,
                                  controller: apartmentNumberController,
                                  keyboardType: TextInputType.number,
                                  hasError: _apartmentError != null,
                                  errorText: _apartmentError,
                                  onChanged: (value) {
                                    _validateApartmentNumber(value);
                                  },
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                _buildFieldLabel('Entry Instructions', true),
                                SizedBox(height: 8),
                                CustomTextInput(
                                  controller: entryInstructionsController,
                                  maxLines: 3,
                                  keyboardType: TextInputType.multiline,
                                  placeholder:
                                      'Let your sitter know how to get into your home/office...',
                                  hasError: _entryInstructionsError != null,
                                  errorText: _entryInstructionsError,
                                  onChanged: (value) {
                                    _validateEntryInstructions(value);
                                  },
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                SizedBox(
                                  height: screenHeight * 0.25,
                                  child:
                                      _selectedPosition == null
                                          ? Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.primaryButton,
                                            ),
                                          )
                                          : _buildGoogleMap(
                                            selectedPosition:
                                                _selectedPosition!,
                                            markers: _markers,
                                            scrollGesturesEnabled: false,
                                            showRadius: false,
                                            onMapCreated: (controller) {
                                              _mapController = controller;
                                              _mapInitialized = true;
                                              if (_pendingServiceAreaData !=
                                                  null) {
                                                _applyServiceAreaPrefill(
                                                  _pendingServiceAreaData!,
                                                );
                                                _pendingServiceAreaData = null;
                                              }
                                            },
                                          ),
                                ),
                              ],
                              if (widget.userType != 'Plant Parent') ...[
                                SizedBox(height: screenHeight * 0.01),
                                _buildRadiusSlider(screenWidth, screenHeight),
                                SizedBox(height: screenHeight * 0.02),
                                _buildFieldLabel('Search Address', true),
                                SizedBox(height: 8),
                                CustomTextInput(
                                  placeholder: 'Search service area address',
                                  keyboardType: TextInputType.text,
                                  maxLines: 1,
                                  controller: addnewaddressController,
                                  onChanged: (value) {
                                    if (value.isNotEmpty) {
                                      _searchAddress(value);
                                    }
                                  },
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                SizedBox(
                                  height: screenHeight * 0.25,
                                  child:
                                      _selectedPosition == null
                                          ? Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.primaryButton,
                                            ),
                                          )
                                          : _buildGoogleMap(
                                            selectedPosition:
                                                _selectedPosition!,
                                            markers: _markers,
                                            scrollGesturesEnabled: true,
                                            showRadius: true,
                                            radius: _radius,
                                            onTap: (position) {
                                              setState(() {
                                                _selectedPosition = position;
                                                print(
                                                  "Selected position: " +
                                                      position.toString(),
                                                );
                                                _updateAddressFromLatLng(
                                                  position,
                                                );
                                                _updateMarker(position);
                                              });
                                            },
                                            onMapCreated: (controller) {
                                              _mapController = controller;
                                              _mapInitialized = true;
                                              if (_pendingServiceAreaData !=
                                                  null) {
                                                _applyServiceAreaPrefill(
                                                  _pendingServiceAreaData!,
                                                );
                                                _pendingServiceAreaData = null;
                                              }
                                            },
                                          ),
                                ),
                              ],
                              SizedBox(height: screenHeight * 0.03),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      left: screenWidth * 0.03,
                      right: screenWidth * 0.03,
                      bottom:
                          MediaQuery.of(context).viewInsets.bottom > 0
                              ? screenHeight * 0.01
                              : screenHeight * 0.01,
                    ),
                    child: CustomButton(
                      text: 'NEXT',
                      onPressed: _isLoading ? null : () => _handleNextPressed(),
                      isLoading: _isLoading,
                    ),
                  ),
                ],
              ),
            ),
            if (_isPrefillingAddress)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryButton,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleNextPressed() async {
    if (_validateAllFields()) {
      setState(() {
        _isLoading = true;
      });
      final addressData = {
        'address_name': locationController.text,
        'label': locationController.text,
        'state': selectedState,
        'city': cityController.text,
        'postal_code': zipCodeController.text,
        'street_address': street1Controller.text,
        'street2': street2Controller.text,
        'appartment_no': apartmentNumberController.text,
        'special_instructions': entryInstructionsController.text,
        'lat': _selectedPosition?.latitude,
        'lng': _selectedPosition?.longitude,
        'radius': _radius, // Already in miles, no conversion needed
        'address':
            '${street1Controller.text} ${street2Controller.text} ${apartmentNumberController.text}',
        'country': 'US',
      };

      if (entryInstructionsController.text.isEmpty) {
        addressData.remove('special_instructions');
      }

      final result = await _authService.completeProfile(
        addressData,
        widget.userType == 'Plant Parent' ? 'address' : 'service_area',
      );
      setState(() {
        _isLoading = false;
      });
      if (result['success']) {
        // Fetch updated progress
        final setupProgress = await _authService.fetchSetupProgress();
        if (setupProgress['success'] == true && setupProgress['data'] != null) {
          final steps = context.read<SetupProgressCubit>().state;
          steps.add(
            widget.userType == 'Plant Parent' ? 'address' : 'service_area',
          );
          if (mounted) {
            context.read<SetupProgressCubit>().setCompletedSteps(steps);
          }
        }
        if (widget.userType == 'Plant Parent') {
          final double screenWidth = MediaQuery.of(context).size.width;
          final double screenHeight = MediaQuery.of(context).size.height;
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                contentPadding: EdgeInsets.all(screenWidth * 0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
                backgroundColor: Colors.white,
                content: SizedBox(
                  width: screenWidth * 0.8,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: screenWidth * 0.135,
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        "Success",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontFamily: 'Unbounded-Medium',
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        "You've Completed Your Profile Successfully!",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Outfit-Regular',
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      SizedBox(
                        width: screenWidth * 0.3,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder:
                                    (context) => MainScreen(initialIndex: 0),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryButton,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.1,
                              vertical: screenHeight * 0.015,
                            ),
                          ),
                          child: Text(
                            'OK',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Outfit-Regular',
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
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SitterBackground(userType: widget.userType),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Address update failed')),
        );
      }
    }
  }
}
