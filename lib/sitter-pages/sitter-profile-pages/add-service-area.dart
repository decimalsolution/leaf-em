import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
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
      _getCurrentLocation();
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

  Future<void> _loadServiceArea(String id) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final area = await _serviceAreaService.getServiceAreaById(id);
      print("Fetched area: $area");
      setState(() {
        addressnameController.text = area['label'] ?? '';
        addnewaddressController.text = area['address'] ?? '';
        _selectedPosition = LatLng(
          area['lat']?.toDouble() ?? 0,
          area['lng']?.toDouble() ?? 0,
        );
        print("Loaded radius: " + area['radius'].toString());
        _radius = (area['radius'] ?? 1).toDouble(); // Store as miles
        print("Set _radius: " + _radius.toString());
        stateController.text = area['state'] ?? '';
        cityController.text = area['city'] ?? '';
        zipCodeController.text = area['postal_code'] ?? '';
        street1Controller.text = area['street_address'] ?? '';
        street2Controller.text = area['street2'] ?? '';
        _updateMarker(_selectedPosition!);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to load service area. $_error');
    }
  }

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

  Future<void> _updateAddressFromLatLng(LatLng position) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${position.latitude}&lon=${position.longitude}&zoom=18',
      );
      final response = await http.get(
        url,
        headers: {'User-Agent': 'YourAppName/1.0 (your.email@example.com)'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data['display_name'] ?? 'Unknown address';
        final addressDetails = data['address'] ?? {};
        setState(() {
          addnewaddressController.text = address;
          street1Controller.text = addressDetails['road'] ?? '';
          street2Controller.text = addressDetails['neighbourhood'] ?? '';
          cityController.text =
              addressDetails['city'] ??
              addressDetails['town'] ??
              addressDetails['village'] ??
              '';
          stateController.text = addressDetails['state'] ?? '';
          zipCodeController.text = addressDetails['postcode'] ?? '';
          _selectedPosition = position;
        });
      } else {
        throw Exception('Failed to reverse geocode');
      }
    } catch (e) {
      print('Error reverse geocoding: $e');
      _showErrorSnackBar('Error fetching address. Please try again.');
    }
  }

  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) return;

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=jsonv2&q=${Uri.encodeQueryComponent(query)}&addressdetails=1&limit=1',
      );
      final response = await http.get(
        url,
        headers: {'User-Agent': 'YourAppName/1.0 (your.email@example.com)'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final result = data[0];
          final newPosition = LatLng(
            double.parse(result['lat']),
            double.parse(result['lon']),
          );
          final addressDetails = result['address'] ?? {};
          setState(() {
            _selectedPosition = newPosition;
            addnewaddressController.text = result['display_name'] ?? query;
            street1Controller.text = addressDetails['road'] ?? '';
            street2Controller.text = addressDetails['neighbourhood'] ?? '';
            cityController.text =
                addressDetails['city'] ??
                addressDetails['town'] ??
                addressDetails['village'] ??
                '';
            stateController.text = addressDetails['state'] ?? '';
            zipCodeController.text = addressDetails['postcode'] ?? '';
            _updateMarker(newPosition);
          });
          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: newPosition, zoom: 12),
            ),
          );
        } else {
          _showErrorSnackBar('No results found for "$query".');
        }
      } else {
        throw Exception('Failed to search address');
      }
    } catch (e) {
      print('Error searching address: $e');
      _showErrorSnackBar('Error searching address. Please try again.');
    }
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
                    GoogleMap(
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
                      myLocationButtonEnabled: true,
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
                                            'Search Address',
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
