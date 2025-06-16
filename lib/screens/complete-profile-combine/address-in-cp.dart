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
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/utils/validators.dart';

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
  double _radius = 8046.7;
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

  double milesToMeters(double miles) => miles * 1609.34;
  double metersToMiles(double meters) => meters / 1609.34;

  @override
  void initState() {
    super.initState();
    if (widget.userType == 'Plant Parent') {
      _getCurrentLocation();
    } else {
      _getCurrentLocation();
      setState(() {
        _isPrefillingAddress = true;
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
        _radius = milesToMeters(5);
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
          headers: {'User-Agent': 'YourAppName/1.0 (your.email@example.com)'},
        ),
      );
      print("response: ${response.data}");
      if (response.statusCode == 200) {
        final data = response.data;
        final address = data['display_name'] ?? 'Unknown address';
        if (!mounted) return;
        setState(() {
          addnewaddressController.text = address;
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
          headers: {'User-Agent': 'YourAppName/1.0 (your.email@example.com)'},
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
      selectedState = data['state'] ?? null;
      cityController.text = data['city'] ?? '';
      zipCodeController.text = data['postal_code'] ?? '';
      street1Controller.text = data['street_address'] ?? '';
      street2Controller.text = data['street2'] ?? '';
      addnewaddressController.text = data['address'] ?? '';
      // Apartment and entry instructions are not used for sitters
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
      if (data['radius'] != null) {
        final radiusMiles = double.tryParse(data['radius'].toString());
        if (radiusMiles != null) {
          _radius = milesToMeters(radiusMiles);
        }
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
                  radius: radius,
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

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
                        horizontal: screenWidth * 0.05,
                        vertical: screenHeight * 0.02,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Step 2:',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppColors.darkGreen,
                                  fontFamily: 'Unbounded-Bold',
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Text(
                                widget.userType == 'Plant Parent'
                                    ? 'Add Parent Address'
                                    : 'Add Sitter Address',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.lightGreen,
                                  fontFamily: 'Unbounded-Medium',
                                ),
                              ),
                              Spacer(),
                              IconButton(
                                icon: SvgPicture.asset(
                                  'assets/icons/user-rounded.svg',
                                  color: AppColors.lightGreen,
                                  width: screenWidth * 0.06,
                                ),
                                onPressed: () {
                                  widget.userType == 'Plant Parent'
                                      ? Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder:
                                              (context) => Parentprofile(
                                                userType: '',
                                                isLimitedView: true,
                                              ),
                                        ),
                                      )
                                      : Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder:
                                              (context) => SitterProfile(
                                                userType: '',
                                                isLimitedView: true,
                                              ),
                                        ),
                                      );
                                },
                              ),
                              TextButton(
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
                                          contentPadding: EdgeInsets.all(
                                            screenWidth * 0.05,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              screenWidth * 0.03,
                                            ),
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
                                                SizedBox(
                                                  height: screenHeight * 0.01,
                                                ),
                                                Text(
                                                  "Success",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 20,
                                                    fontFamily:
                                                        'Unbounded-Medium',
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: screenHeight * 0.01,
                                                ),
                                                Text(
                                                  "You've Completed Your Profile Successfully!",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                    fontFamily:
                                                        'Outfit-Regular',
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: screenHeight * 0.02,
                                                ),
                                                SizedBox(
                                                  width: screenWidth * 0.3,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      Navigator.of(
                                                        context,
                                                      ).pop();
                                                      Navigator.of(
                                                        context,
                                                      ).push(
                                                        MaterialPageRoute(
                                                          builder:
                                                              (
                                                                context,
                                                              ) => MainScreen(
                                                                userType:
                                                                    widget
                                                                        .userType,
                                                                initialIndex: 0,
                                                              ),
                                                        ),
                                                      );
                                                    },
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          AppColors
                                                              .primaryButton,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8.0,
                                                            ),
                                                      ),
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal:
                                                                screenWidth *
                                                                0.1,
                                                            vertical:
                                                                screenHeight *
                                                                0.015,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      'OK',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 16,
                                                        fontFamily:
                                                            'Outfit-Regular',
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
                                        builder:
                                            (context) => SitterBackground(
                                              userType: widget.userType,
                                            ),
                                      ),
                                    );
                                  }
                                },
                                child: Text('Skip'),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          ProgressDivider(
                            userType: widget.userType,
                            currentStep:
                                widget.userType == 'Plant Parent' ? 2 : 2,
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Center(
                            child: Text(
                              widget.userType == 'Plant Parent'
                                  ? 'Add Parent Address'
                                  : 'Add Sitter Address',
                              style: TextStyle(
                                fontSize: 20,
                                color: AppColors.mediumGreen,
                                fontFamily: 'Unbounded-Medium',
                              ),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '* ',
                                    style: TextStyle(
                                      color: AppColors.coral,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    'Indicates a required field',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Regular',
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: screenHeight * 0.015),
                              CustomTextInput(
                                controller: locationController,
                                placeholder: 'Enter Location (Home/Office)*',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                hasError: _locationError != null,
                                errorText: _locationError,
                                onChanged: (value) {
                                  _validateLocation(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.015),
                              CustomSearchableDropdown(
                                hintText: 'Select States *',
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
                                // selectedItems: [],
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
                              SizedBox(height: screenHeight * 0.015),
                              CustomTextInput(
                                controller: cityController,
                                placeholder: 'Enter City*',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                hasError: _cityError != null,
                                errorText: _cityError,
                                onChanged: (value) {
                                  _validateCity(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.015),
                              CustomTextInput(
                                controller: zipCodeController,
                                placeholder: 'Enter Zip Code*',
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
                              SizedBox(height: screenHeight * 0.015),
                              CustomTextInput(
                                placeholder: 'Enter Street 1*',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                controller: street1Controller,
                                hasError: _street1Error != null,
                                errorText: _street1Error,
                                onChanged: (value) {
                                  _validateStreet1(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.015),
                              CustomTextInput(
                                placeholder: 'Enter Street 2',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                controller: street2Controller,
                              ),
                              if (widget.userType == 'Plant Parent') ...[
                                SizedBox(height: screenHeight * 0.015),
                                CustomTextInput(
                                  placeholder: 'Apartment Number*',
                                  maxLines: 1,
                                  controller: apartmentNumberController,
                                  keyboardType: TextInputType.number,
                                  hasError: _apartmentError != null,
                                  errorText: _apartmentError,
                                  onChanged: (value) {
                                    _validateApartmentNumber(value);
                                  },
                                ),
                                SizedBox(height: screenHeight * 0.015),
                                Text(
                                  'Entry Instructions',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.015),
                                TextField(
                                  controller: entryInstructionsController,
                                  maxLines: 3,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20,
                                    fontFamily: 'Outfit-Thin',
                                    fontWeight: FontWeight.w900,
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white,
                                    hintText:
                                        'Let your sitter know how to get into your home/office...',
                                    hintStyle: TextStyle(
                                      color: Color(0xff6C6963),
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Thin',
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.035,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.darkGreen,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.035,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.darkGreen,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.035,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.darkGreen,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.015),
                                SizedBox(
                                  height: screenHeight * 0.3,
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
                                SizedBox(height: screenHeight * 0.015),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Radius: ${metersToMiles(_radius).toStringAsFixed(0)} miles",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'Outfit-Regular',
                                        color: Colors.black,
                                      ),
                                    ),
                                    SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        trackHeight: 4.0,
                                        thumbShape: RoundSliderThumbShape(
                                          enabledThumbRadius: 8.0,
                                        ),
                                        overlayShape: RoundSliderOverlayShape(
                                          overlayRadius: 16.0,
                                        ),
                                        tickMarkShape: RoundSliderTickMarkShape(
                                          tickMarkRadius: 2.0,
                                        ),
                                        showValueIndicator:
                                            ShowValueIndicator.always,
                                      ),
                                      child: Slider(
                                        value: metersToMiles(_radius),
                                        min: 0,
                                        max: 50,
                                        divisions: 50,
                                        activeColor: AppColors.primaryButton,
                                        label:
                                            "${metersToMiles(_radius).toStringAsFixed(0)} miles",
                                        onChanged: (newMiles) {
                                          setState(() {
                                            _radius = milesToMeters(newMiles);
                                          });
                                        },
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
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
                                SizedBox(height: screenHeight * 0.02),
                                TextField(
                                  controller: addnewaddressController,
                                  keyboardType: TextInputType.streetAddress,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Thin',
                                    fontWeight: FontWeight.w900,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Search service area address',
                                    hintStyle: TextStyle(
                                      color: AppColors.gray,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Thin',
                                      fontWeight: FontWeight.w900,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.035,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.darkGreen,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.035,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.darkGreen,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.035,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.darkGreen,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.035,
                                      ),
                                      borderSide: BorderSide(
                                        color: Colors.red,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.04,
                                      vertical: screenHeight * 0.015,
                                    ),
                                    suffixIcon: Icon(Icons.search),
                                  ),
                                  onSubmitted: (value) {
                                    _searchAddress(value);
                                  },
                                ),
                                SizedBox(height: screenHeight * 0.015),
                                SizedBox(
                                  height: screenHeight * 0.3,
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
                              ? screenHeight * 0.02
                              : screenHeight * 0.02,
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

  Widget _buildTickLabel(String value) {
    return Text(
      "$value mi",
      style: TextStyle(fontSize: 12, color: Colors.grey),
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
        'radius': metersToMiles(_radius),
        'address':
            '${street1Controller.text} ${street2Controller.text} ${apartmentNumberController.text}',
        'country': 'US',
      };
      final result = await _authService.completeProfile(
        addressData,
        widget.userType == 'Plant Parent' ? 'address' : 'service_area',
      );
      setState(() {
        _isLoading = false;
      });
      if (result['success']) {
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
                                    (context) => MainScreen(
                                      userType:
                                          widget.userType == 'Plant Parent'
                                              ? 'parent'
                                              : 'sitter',
                                      initialIndex: 0,
                                    ),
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
