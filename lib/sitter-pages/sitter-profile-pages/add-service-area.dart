import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leaf_em/services/service_area_service.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class AddServiceArea extends StatefulWidget {
  final String? serviceAreaId; // Accept only the id

  const AddServiceArea({super.key, this.serviceAreaId});

  @override
  _AddServiceAreaState createState() => _AddServiceAreaState();
}

class _AddServiceAreaState extends State<AddServiceArea>
    with TickerProviderStateMixin {
  // Controllers
  TextEditingController addressnameController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController zipCodeController = TextEditingController();
  TextEditingController street1Controller = TextEditingController();
  TextEditingController street2Controller = TextEditingController();
  TextEditingController addnewaddressController = TextEditingController();

  // Focus nodes
  FocusNode _addressNameFocus = FocusNode();
  FocusNode _stateFocus = FocusNode();
  FocusNode _cityFocus = FocusNode();
  FocusNode _zipCodeFocus = FocusNode();
  FocusNode _street1Focus = FocusNode();
  FocusNode _street2Focus = FocusNode();
  FocusNode _searchAddressFocus = FocusNode();

  // Bottom sheet controller
  late DraggableScrollableController _sheetController;

  // Search debounce timer
  Timer? _searchDebounceTimer;

  // Animation Controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Validation state variables
  String? _addressNameError;
  String? _stateError;
  String? _cityError;
  String? _zipCodeError;
  String? _street1Error;
  String? _street2Error;

  // Validation functions
  void _validateAddressName(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        _addressNameError = 'Service area name is required';
      } else {
        _addressNameError = null;
      }
    });
  }

  void _validateState(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        _stateError = 'State is required';
      } else {
        _stateError = null;
      }
    });
  }

  void _validateCity(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        _cityError = 'City is required';
      } else if (!RegExp(r'^[a-zA-Z\s-]+$').hasMatch(value.trim())) {
        _cityError = 'City should contain only letters, spaces, and hyphens';
      } else {
        _cityError = null;
      }
    });
  }

  void _validateZipCode(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        _zipCodeError = 'Zip code is required';
      } else if (!RegExp(r'^\d{5}(-\d{4})?$').hasMatch(value.trim())) {
        _zipCodeError = 'Enter a valid zip code (e.g., 12345 or 12345-6789)';
      } else {
        _zipCodeError = null;
      }
    });
  }

  void _validateStreet1(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        _street1Error = 'Street 1 is required';
      } else if (value.trim().length < 5) {
        _street1Error = 'Street 1 must be at least 5 characters';
      } else {
        _street1Error = null;
      }
    });
  }

  bool _validateAllFields() {
    bool isValid = true;

    _validateAddressName(addressnameController.text);
    _validateState(stateController.text);
    _validateCity(cityController.text);
    _validateZipCode(zipCodeController.text);
    _validateStreet1(street1Controller.text);

    if (_addressNameError != null ||
        _stateError != null ||
        _cityError != null ||
        _zipCodeError != null ||
        _street1Error != null) {
      isValid = false;
    }

    return isValid;
  }

  double metersToMiles(double meters) {
    return meters / 1609.34;
  }

  double milesToMeters(double miles) {
    return miles * 1609.34;
  }

  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  LatLng? _selectedPosition;
  double _radius = 1; // Now in miles, default to 1 mile
  Set<Marker> _markers = {
    Marker(
      markerId: MarkerId('selectedLocation'),
      position: LatLng(0, 0),
      infoWindow: InfoWindow(title: 'Selected Location'),
    ),
  };

  final ServiceAreaService _serviceAreaService = ServiceAreaService();
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    // Initialize bottom sheet controller
    _sheetController = DraggableScrollableController();

    // Initialize animations
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
    );

    // Setup focus listeners
    _setupFocusListeners();

    if (widget.serviceAreaId != null) {
      _loadServiceArea(widget.serviceAreaId!);
    } else {
      // Automatically locate user when creating new service area
      _autoLocateOnFirstLoad();
    }

    // Start animations
    _fadeController.forward();
    Future.delayed(Duration(milliseconds: 200), () {
      _slideController.forward();
    });
  }

  void _setupFocusListeners() {
    List<FocusNode> focusNodes = [
      _addressNameFocus,
      _stateFocus,
      _cityFocus,
      _zipCodeFocus,
      _street1Focus,
      _street2Focus,
      _searchAddressFocus,
    ];

    for (FocusNode focusNode in focusNodes) {
      focusNode.addListener(() {
        if (focusNode.hasFocus) {
          // Expand bottom sheet when any input is focused
          _sheetController.animateTo(
            0.95,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    addnewaddressController.dispose();
    addressnameController.dispose();
    stateController.dispose();
    cityController.dispose();
    zipCodeController.dispose();
    street1Controller.dispose();
    street2Controller.dispose();

    // Dispose focus nodes
    _addressNameFocus.dispose();
    _stateFocus.dispose();
    _cityFocus.dispose();
    _zipCodeFocus.dispose();
    _street1Focus.dispose();
    _street2Focus.dispose();
    _searchAddressFocus.dispose();

    // Cancel debounce timer
    _searchDebounceTimer?.cancel();

    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showErrorSnackBar('Location services are disabled.');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showErrorSnackBar('Location permission denied.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showErrorSnackBar('Location permission permanently denied.');
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    print("Current position: " + position.latitude.toString());

    LatLng currentPosition = LatLng(position.latitude, position.longitude);
    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
      _selectedPosition = _currentPosition;
      _updateAddressFromLatLng(currentPosition);
      _updateMarker(_currentPosition!);
    });
  }

  Future<void> _locateMe() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showErrorSnackBar(
        'Location services are disabled. Please enable them in settings.',
      );
      return;
    }

    // Check location permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showErrorSnackBar(
          'Location permission denied. Please grant permission to use this feature.',
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showErrorSnackBar(
        'Location permission permanently denied. Please enable it in app settings.',
      );
      return;
    }

    try {
      // Show loading indicator
      setState(() {
        _isLoading = true;
      });

      // Get current position with high accuracy
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );

      print(
        "Located current position: ${position.latitude}, ${position.longitude}",
      );

      LatLng currentPosition = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentPosition = currentPosition;
        _selectedPosition = currentPosition;
        _isLoading = false;
      });

      // Update address fields with current location
      await _updateAddressFromLatLng(currentPosition);

      // Update marker on map
      _updateMarker(currentPosition);

      // Animate camera to current location
      if (_mapController != null) {
        await _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: currentPosition, zoom: 15),
          ),
        );
      }

      // Show success message
      _showSuccessSnackBar('Location updated successfully!');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error getting current location: $e');

      if (e.toString().contains('timeout')) {
        _showErrorSnackBar('Location request timed out. Please try again.');
      } else {
        _showErrorSnackBar('Failed to get current location. Please try again.');
      }
    }
  }

  Future<void> _autoLocateOnFirstLoad() async {
    // Add a small delay to ensure the widget is fully built
    await Future.delayed(Duration(milliseconds: 300));

    // Check if location services are available before attempting
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // If location services are disabled, just set a default position
      setState(() {
        _selectedPosition = LatLng(
          37.7749,
          -122.4194,
        ); // Default to San Francisco
        _updateMarker(_selectedPosition!);
      });
      return;
    }

    // Check permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      // If permission denied, set default position without showing error
      setState(() {
        _selectedPosition = LatLng(
          37.7749,
          -122.4194,
        ); // Default to San Francisco
        _updateMarker(_selectedPosition!);
      });
      return;
    }

    // If we have permissions, automatically locate the user
    try {
      await _locateMe();
    } catch (e) {
      // If auto-locate fails, fall back to default location
      print('Auto-locate failed: $e');
      setState(() {
        _selectedPosition = LatLng(
          37.7749,
          -122.4194,
        ); // Default to San Francisco
        _updateMarker(_selectedPosition!);
      });
    }
  }

  Future<void> _loadServiceArea(String id) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final area = await _serviceAreaService.getServiceAreaById(id);
      print("Fetched area: $area");

      // Safely destructure and validate the data
      final String label = area['label']?.toString().trim() ?? '';
      final String address = area['address']?.toString().trim() ?? '';
      final double lat =
          (area['lat'] is String)
              ? double.tryParse(area['lat']) ?? 0.0
              : area['lat']?.toDouble() ?? 0.0;
      final double lng =
          (area['lng'] is String)
              ? double.tryParse(area['lng']) ?? 0.0
              : area['lng']?.toDouble() ?? 0.0;
      final double radius =
          (area['radius'] is String)
              ? double.tryParse(area['radius']) ?? 1.0
              : area['radius']?.toDouble() ?? 1.0;
      final String state = area['state']?.toString().trim() ?? '';
      final String city = area['city']?.toString().trim() ?? '';
      final String postalCode = area['postal_code']?.toString().trim() ?? '';
      final String streetAddress =
          area['street_address']?.toString().trim() ?? '';
      final String street2 = area['street2']?.toString().trim() ?? '';

      // Validate that required coordinates are valid
      if (lat == 0.0 && lng == 0.0) {
        throw Exception('Invalid location coordinates in service area data');
      }

      setState(() {
        // Prefill all text controllers
        addressnameController.text = label;
        addnewaddressController.text = address;
        stateController.text = state;
        cityController.text = city;
        zipCodeController.text = postalCode;
        street1Controller.text = streetAddress;
        street2Controller.text = street2;

        // Set position and radius
        _selectedPosition = LatLng(lat, lng);
        _radius = radius;

        print(
          "Loaded data - Label: $label, Radius: $radius, Position: $lat,$lng",
        );

        // Clear any existing validation errors since we're loading valid data
        _addressNameError = null;
        _stateError = null;
        _cityError = null;
        _zipCodeError = null;
        _street1Error = null;
        _street2Error = null;

        // Update map elements
        _updateMarker(_selectedPosition!);
        _isLoading = false;

        // Move camera to loaded position after a brief delay to ensure map is ready
        Future.delayed(Duration(milliseconds: 100), () {
          if (_mapController != null && _selectedPosition != null) {
            _mapController!.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(target: _selectedPosition!, zoom: 12),
              ),
            );
          }
        });
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
      print('Error loading service area: $e');
      _showErrorSnackBar('Failed to load service area. ${e.toString()}');
    }
  }

  void _updateMarker(LatLng position) {
    setState(() {
      _markers = {
        Marker(
          markerId: MarkerId('serviceAreaLocation'),
          position: position,
          infoWindow: InfoWindow(
            title:
                addressnameController.text.isNotEmpty
                    ? addressnameController.text
                    : 'Service Area Location',
            snippet:
                addnewaddressController.text.isNotEmpty
                    ? addnewaddressController.text
                    : 'Tap to select location',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      };
    });
  }

  Future<void> _updateAddressFromLatLng(LatLng position) async {
    try {
      // Use higher zoom level and address details for better accuracy
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${position.latitude}&lon=${position.longitude}&zoom=18&addressdetails=1&extratags=1',
      );
      final dio = Dio();
      final response = await dio.get(
        url.toString(),
        options: Options(
          headers: {
            'User-Agent': 'LeafEm/1.0 (contact@leafem.com)',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        print('Reverse geocoding response: $data');

        if (data['error'] != null) {
          throw Exception('Geocoding error: ${data['error']}');
        }

        final addressDetails = data['address'] ?? {};

        // Extract and clean address components with fallbacks
        final String displayName =
            data['display_name']?.toString() ?? 'Unknown address';
        final String road = _extractAddressComponent(addressDetails, [
          'road',
          'street',
          'pedestrian',
          'footway',
          'path',
        ]);
        final String houseNumber = _extractAddressComponent(addressDetails, [
          'house_number',
          'building_number',
        ]);
        final String neighbourhood = _extractAddressComponent(addressDetails, [
          'neighbourhood',
          'suburb',
          'district',
          'quarter',
          'residential',
        ]);
        final String city = _extractAddressComponent(addressDetails, [
          'city',
          'town',
          'village',
          'municipality',
          'hamlet',
        ]);
        final String state = _extractAddressComponent(addressDetails, [
          'state',
          'province',
          'state_district',
        ]);
        final String country = _extractAddressComponent(addressDetails, [
          'country',
        ]);
        final String postcode = _extractAddressComponent(addressDetails, [
          'postcode',
          'postal_code',
          'zipcode',
        ]);

        // Construct street address with house number if available
        String street1 = '';
        if (houseNumber.isNotEmpty && road.isNotEmpty) {
          street1 = '$houseNumber $road';
        } else if (road.isNotEmpty) {
          street1 = road;
        }

        // Use neighbourhood as street2 if available
        String street2 = neighbourhood;

        setState(() {
          addnewaddressController.text = displayName;
          street1Controller.text = street1;
          street2Controller.text = street2;
          cityController.text = city;
          stateController.text = state;
          zipCodeController.text = postcode;
          _selectedPosition = position;

          // Clear validation errors since we have new data
          _street1Error = null;
          _cityError = null;
          _stateError = null;
          _zipCodeError = null;
        });

        print(
          'Address filled - Street1: $street1, City: $city, State: $state, Zip: $postcode',
        );

        // Update marker with new address info
        _updateMarker(position);
      } else {
        throw Exception(
          'HTTP ${response.statusCode}: Failed to reverse geocode',
        );
      }
    } catch (e) {
      print('Error reverse geocoding: $e');
      // Don't show error for reverse geocoding failures as it's not critical
      // Just log the error and continue
      setState(() {
        _selectedPosition = position;
        addnewaddressController.text =
            'Location: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      });
      _updateMarker(position);
    }
  }

  /// Helper method to extract address components with fallbacks
  String _extractAddressComponent(
    Map<String, dynamic> addressDetails,
    List<String> keys,
  ) {
    for (String key in keys) {
      final value = addressDetails[key]?.toString().trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) return;

    // Add debouncing to prevent too many API calls
    if (_searchDebounceTimer?.isActive ?? false) {
      _searchDebounceTimer!.cancel();
    }

    _searchDebounceTimer = Timer(Duration(milliseconds: 500), () async {
      try {
        final url = Uri.parse(
          'https://nominatim.openstreetmap.org/search?format=jsonv2&q=${Uri.encodeQueryComponent(query)}&addressdetails=1&limit=3&countrycodes=us',
        );
        final dio = Dio();
        final response = await dio.get(
          url.toString(),
          options: Options(
            headers: {
              'User-Agent': 'LeafEm/1.0 (contact@leafem.com)',
              'Accept': 'application/json',
            },
          ),
        );

        if (response.statusCode == 200) {
          final data =
              response.data is String
                  ? jsonDecode(response.data)
                  : response.data;
          print('Search response: $data');

          if (data.isNotEmpty) {
            final result = data[0]; // Take the first (best) result
            final newPosition = LatLng(
              double.parse(result['lat']),
              double.parse(result['lon']),
            );
            final addressDetails = result['address'] ?? {};

            // Use the same enhanced address extraction logic
            final String displayName =
                result['display_name']?.toString() ?? query;
            final String road = _extractAddressComponent(addressDetails, [
              'road',
              'street',
              'pedestrian',
              'footway',
              'path',
            ]);
            final String houseNumber = _extractAddressComponent(
              addressDetails,
              ['house_number', 'building_number'],
            );
            final String neighbourhood = _extractAddressComponent(
              addressDetails,
              ['neighbourhood', 'suburb', 'district', 'quarter', 'residential'],
            );
            final String city = _extractAddressComponent(addressDetails, [
              'city',
              'town',
              'village',
              'municipality',
              'hamlet',
            ]);
            final String state = _extractAddressComponent(addressDetails, [
              'state',
              'province',
              'state_district',
            ]);
            final String postcode = _extractAddressComponent(addressDetails, [
              'postcode',
              'postal_code',
              'zipcode',
            ]);

            // Construct street address with house number if available
            String street1 = '';
            if (houseNumber.isNotEmpty && road.isNotEmpty) {
              street1 = '$houseNumber $road';
            } else if (road.isNotEmpty) {
              street1 = road;
            }

            // Use neighbourhood as street2 if available
            String street2 = neighbourhood;

            setState(() {
              _selectedPosition = newPosition;
              addnewaddressController.text = displayName;
              street1Controller.text = street1;
              street2Controller.text = street2;
              cityController.text = city;
              stateController.text = state;
              zipCodeController.text = postcode;

              // Clear validation errors since we have new data
              _street1Error = null;
              _cityError = null;
              _stateError = null;
              _zipCodeError = null;

              _updateMarker(newPosition);
            });

            print(
              'Search filled - Street1: $street1, City: $city, State: $state, Zip: $postcode',
            );

            _mapController?.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(target: newPosition, zoom: 15),
              ),
            );
          } else {
            _showErrorSnackBar('No results found for "$query".');
          }
        } else {
          throw Exception(
            'HTTP ${response.statusCode}: Failed to search address',
          );
        }
      } catch (e) {
        print('Error searching address: $e');
        _showErrorSnackBar('Error searching address. Please try again.');
      }
    });
  }

  Future<void> _saveServiceArea() async {
    setState(() {
      _isLoading = true;
    });
    Map<String, dynamic> serviceAreaData = {
      'label': addressnameController.text,
      'address': addnewaddressController.text,
      'lat': _selectedPosition!.latitude,
      'lng': _selectedPosition!.longitude,
      'radius': _radius, // Save as miles
      'state': stateController.text,
      'city': cityController.text,
      'postal_code': zipCodeController.text,
      'street_address': street1Controller.text,
      'street2': street2Controller.text,
    };
    try {
      if (widget.serviceAreaId != null && widget.serviceAreaId!.isNotEmpty) {
        await _serviceAreaService.updateServiceArea(
          widget.serviceAreaId!,
          serviceAreaData,
        );
      } else {
        await _serviceAreaService.createServiceArea(serviceAreaData);
      }
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      _showSuccessSnackBar(
        widget.serviceAreaId != null
            ? 'Service area updated successfully!'
            : 'Service area saved successfully!',
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (!mounted) return;
      _showErrorSnackBar('Failed to save service area. ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.coral,
        content: Text(
          message,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontFamily: 'Outfit-Medium',
          ),
        ),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.lightGreen,
        content: Text(
          message,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontFamily: 'Outfit-Medium',
          ),
        ),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.mediumGreen.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
              strokeWidth: 3,
            ),
            SizedBox(height: 20),
            Text(
              'Loading service area...',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(double screenWidth) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: screenWidth * -0.03,
      elevation: 0,
      backgroundColor: AppColors.darkGreen,
      leading: IconButton(
        icon: Container(
          padding: EdgeInsets.all(8),

          child: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.04,
            color: Colors.white,
          ),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        widget.serviceAreaId != null ? 'Edit Service Area' : 'Add Service Area',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontFamily: 'Unbounded-Bold',
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(3),
        child: Container(
          height: 3,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.lightGreen.withOpacity(0.6),
                AppColors.mediumGreen.withOpacity(0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTickLabel(String value) {
    return Text(
      "$value mi",
      style: TextStyle(
        fontSize: 12,
        color: AppColors.gray,
        fontFamily: 'Outfit-Regular',
      ),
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
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 10,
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
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.location_on,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                "Service Radius: ${_radius.toStringAsFixed(0)} miles",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6.0,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10.0),
              overlayShape: RoundSliderOverlayShape(overlayRadius: 20.0),
              activeTrackColor: AppColors.lightGreen,
              inactiveTrackColor: AppColors.neutralBeige,
              thumbColor: AppColors.darkGreen,
              overlayColor: AppColors.lightGreen.withOpacity(0.3),
            ),
            child: Slider(
              value: _radius.clamp(0, 50),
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
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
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

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _buildAppBar(screenWidth),
      body:
          _isLoading
              ? _buildLoadingState()
              : _selectedPosition == null
              ? _buildLoadingState()
              : FadeTransition(
                opacity: _fadeAnimation,
                child: Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.only(
                        bottom:
                            screenHeight *
                            0.27, // Add bottom padding to account for bottom sheet
                      ),
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: _selectedPosition!,
                          zoom: 12,
                        ),
                        circles: {
                          Circle(
                            circleId: CircleId('serviceArea'),
                            center: _selectedPosition!,
                            radius: milesToMeters(_radius),
                            fillColor: AppColors.lightGreen.withOpacity(0.3),
                            strokeWidth: 2,
                            strokeColor: AppColors.darkGreen,
                          ),
                        },
                        markers: _markers,
                        onMapCreated: (GoogleMapController controller) {
                          _mapController = controller;
                        },
                        onTap: (LatLng position) {
                          setState(() {
                            _selectedPosition = position;
                            print("Selected position: " + position.toString());
                            _updateAddressFromLatLng(position);
                            _updateMarker(position);
                          });
                        },
                        myLocationEnabled: true,
                        myLocationButtonEnabled:
                            false, // Disable default button, we'll use custom
                      ),
                    ),
                    // Custom Locate Me Button
                    Positioned(
                      top: 20,
                      right: 20,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          shape: CircleBorder(),
                          child: InkWell(
                            customBorder: CircleBorder(),
                            onTap: _isLoading ? null : _locateMe,
                            child: Container(
                              child: Center(
                                child:
                                    _isLoading
                                        ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  AppColors.darkGreen,
                                                ),
                                          ),
                                        )
                                        : Icon(
                                          Icons.my_location,
                                          color: AppColors.darkGreen,
                                          size: 22,
                                        ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    DraggableScrollableSheet(
                      initialChildSize: 0.55,
                      minChildSize: 0.35,
                      maxChildSize: 0.95,
                      snap: true,
                      snapSizes: [0.35, 0.55, 0.95],
                      controller: _sheetController,
                      builder: (context, scrollController) {
                        return SlideTransition(
                          position: _slideAnimation,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(28),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 20,
                                  offset: Offset(0, -5),
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: NotificationListener<ScrollNotification>(
                              onNotification: (notification) {
                                return false; // Allow the scroll to bubble up
                              },
                              child: CustomScrollView(
                                controller: scrollController,
                                slivers: [
                                  // Handle bar - make it draggable
                                  SliverToBoxAdapter(
                                    child: GestureDetector(
                                      onPanUpdate: (details) {
                                        // Allow drag gestures to pass through to DraggableScrollableSheet
                                      },
                                      child: Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        child: Center(
                                          child: Container(
                                            width: 50,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: AppColors.gray,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Header - make it draggable
                                  SliverToBoxAdapter(
                                    child: GestureDetector(
                                      onPanUpdate: (details) {
                                        // Allow drag gestures to pass through to DraggableScrollableSheet
                                      },
                                      child: Container(
                                        padding: EdgeInsets.fromLTRB(
                                          24,
                                          20,
                                          24,
                                          16,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding: EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    AppColors.lightGreen,
                                                    AppColors.mediumGreen,
                                                  ],
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: AppColors.lightGreen
                                                        .withOpacity(0.3),
                                                    blurRadius: 8,
                                                    offset: Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: Icon(
                                                widget.serviceAreaId != null
                                                    ? Icons.edit_location
                                                    : Icons.add_location,
                                                color: Colors.white,
                                                size: 22,
                                              ),
                                            ),
                                            SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    widget.serviceAreaId != null
                                                        ? "Edit Service Area"
                                                        : "Add Service Area",
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontFamily:
                                                          'Unbounded-Bold',
                                                      color:
                                                          AppColors.darkGreen,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    "Configure your service location and coverage area",
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontFamily:
                                                          'Outfit-Regular',
                                                      color: AppColors.gray,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Content
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: screenWidth * 0.06,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildFieldLabel(
                                            'Service Area Name',
                                            true,
                                          ),
                                          SizedBox(height: 8),
                                          CustomTextInput(
                                            controller: addressnameController,
                                            focusNode: _addressNameFocus,
                                            placeholder:
                                                'Enter service area name (e.g. Home, Office)',
                                            maxLines: 1,
                                            keyboardType: TextInputType.text,
                                            hasError: _addressNameError != null,
                                            errorText: _addressNameError,
                                            onChanged: (value) {
                                              _validateAddressName(value);
                                            },
                                          ),
                                          SizedBox(height: screenHeight * 0.02),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    _buildFieldLabel(
                                                      'State',
                                                      true,
                                                    ),
                                                    SizedBox(height: 8),
                                                    CustomTextInput(
                                                      controller:
                                                          stateController,
                                                      focusNode: _stateFocus,
                                                      placeholder:
                                                          'Enter state',
                                                      maxLines: 1,
                                                      keyboardType:
                                                          TextInputType.text,
                                                      hasError:
                                                          _stateError != null,
                                                      errorText: _stateError,
                                                      onChanged: (value) {
                                                        _validateState(value);
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                width: screenWidth * 0.03,
                                              ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    _buildFieldLabel(
                                                      'City',
                                                      true,
                                                    ),
                                                    SizedBox(height: 8),
                                                    CustomTextInput(
                                                      controller:
                                                          cityController,
                                                      focusNode: _cityFocus,
                                                      placeholder: 'Enter city',
                                                      maxLines: 1,
                                                      keyboardType:
                                                          TextInputType.text,
                                                      hasError:
                                                          _cityError != null,
                                                      errorText: _cityError,
                                                      onChanged: (value) {
                                                        _validateCity(value);
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: screenHeight * 0.02),
                                          _buildFieldLabel('Zip Code', true),
                                          SizedBox(height: 8),
                                          CustomTextInput(
                                            controller: zipCodeController,
                                            focusNode: _zipCodeFocus,
                                            placeholder: 'Enter zip code',
                                            maxLines: 1,
                                            keyboardType: TextInputType.number,
                                            inputFormatters: [
                                              LengthLimitingTextInputFormatter(
                                                5,
                                              ),
                                            ],
                                            hasError: _zipCodeError != null,
                                            errorText: _zipCodeError,
                                            onChanged: (value) {
                                              _validateZipCode(value);
                                            },
                                          ),
                                          SizedBox(height: screenHeight * 0.02),
                                          _buildFieldLabel(
                                            'Street Address 1',
                                            true,
                                          ),
                                          SizedBox(height: 8),
                                          CustomTextInput(
                                            controller: street1Controller,
                                            focusNode: _street1Focus,
                                            placeholder: 'Enter street address',
                                            maxLines: 1,
                                            keyboardType: TextInputType.text,
                                            hasError: _street1Error != null,
                                            errorText: _street1Error,
                                            onChanged: (value) {
                                              _validateStreet1(value);
                                            },
                                          ),
                                          SizedBox(height: screenHeight * 0.02),
                                          _buildFieldLabel(
                                            'Street Address 2',
                                            false,
                                          ),
                                          SizedBox(height: 8),
                                          CustomTextInput(
                                            controller: street2Controller,
                                            focusNode: _street2Focus,
                                            placeholder:
                                                'Enter additional address info (optional)',
                                            maxLines: 1,
                                            keyboardType: TextInputType.text,
                                          ),
                                          SizedBox(height: screenHeight * 0.02),
                                          _buildFieldLabel(
                                            'Full Address',
                                            true,
                                          ),
                                          SizedBox(height: 8),
                                          CustomTextInput(
                                            controller: addnewaddressController,
                                            focusNode: _searchAddressFocus,
                                            placeholder:
                                                'Search and select service area address',
                                            maxLines: 1,
                                            keyboardType:
                                                TextInputType.streetAddress,
                                            hasError:
                                                addnewaddressController
                                                    .text
                                                    .isEmpty,
                                            errorText:
                                                addnewaddressController
                                                        .text
                                                        .isEmpty
                                                    ? 'Address is required'
                                                    : null,
                                            onChanged: (value) {
                                              _searchAddress(value);
                                            },
                                          ),
                                          SizedBox(
                                            height: screenHeight * 0.025,
                                          ),
                                          _buildRadiusSlider(
                                            screenWidth,
                                            screenHeight,
                                          ),
                                          SizedBox(height: screenHeight * 0.03),
                                          CustomButton(
                                            text:
                                                widget.serviceAreaId != null
                                                    ? 'UPDATE SERVICE AREA'
                                                    : 'ADD SERVICE AREA',
                                            isLoading: _isLoading,
                                            onPressed: () async {
                                              if (_validateAllFields() &&
                                                  addnewaddressController
                                                      .text
                                                      .isNotEmpty &&
                                                  _selectedPosition != null) {
                                                await _saveServiceArea();
                                              } else {
                                                _showErrorSnackBar(
                                                  'Please fill all required fields correctly.',
                                                );
                                              }
                                            },
                                          ),
                                          SizedBox(height: screenHeight * 0.03),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
    );
  }
}
