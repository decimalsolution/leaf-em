import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/models/address.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';

class AddAddressScreen extends StatefulWidget {
  final String? addressId;

  const AddAddressScreen({super.key, this.addressId});

  @override
  _AddAddressScreenState createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen>
    with TickerProviderStateMixin {
  // Controllers
  TextEditingController _addressController = TextEditingController();
  TextEditingController _addressNameController = TextEditingController();
  TextEditingController _apartmentController = TextEditingController();
  TextEditingController _street1Controller = TextEditingController();
  TextEditingController _street2Controller = TextEditingController();
  TextEditingController _cityController = TextEditingController();
  TextEditingController _stateController = TextEditingController();
  TextEditingController _zipCodeController = TextEditingController();
  TextEditingController _entryInstructionsController = TextEditingController();

  // Focus nodes
  FocusNode _addressNameFocus = FocusNode();
  FocusNode _apartmentFocus = FocusNode();
  FocusNode _street1Focus = FocusNode();
  FocusNode _street2Focus = FocusNode();
  FocusNode _cityFocus = FocusNode();
  FocusNode _stateFocus = FocusNode();
  FocusNode _zipCodeFocus = FocusNode();
  FocusNode _entryInstructionsFocus = FocusNode();
  FocusNode _searchAddressFocus = FocusNode();

  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  Marker? _marker;

  // Animation Controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Bottom sheet controller
  late DraggableScrollableController _sheetController;

  // Loading state
  bool _isLoading = false;

  // Validation state variables
  String? _locationError;
  String? _stateError;
  String? _cityError;
  String? _zipCodeError;
  String? _street1Error;
  String? _apartmentError;
  String? _addressNameError;

  // Selected state value for dropdown
  String? selectedState;

  // Add these variables to the state class
  bool _isStateDropdownExpanded = false;
  final TextEditingController _stateSearchController = TextEditingController();
  OverlayEntry? _stateOverlayEntry;

  // Address data
  Address? _currentAddress;

  void _preFillFieldsFromAddress(String address) {
    List<String> addressParts = address.split(', ');
    if (addressParts.length >= 4) {
      _street1Controller.text = addressParts[0];
      _cityController.text = addressParts[1];
      _zipCodeController.text = addressParts[2];
      _stateController.text = addressParts[3].split(' ').first;
    }
  }

  void _preFillFieldsFromPlacemark(Placemark place) {
    print(place.toJson());
    // Extract street address from placemark
    if (place.street != null && place.street!.isNotEmpty) {
      _street1Controller.text = place.street!;
    }

    // Extract street number/name for potential street 2
    if (place.subThoroughfare != null && place.subThoroughfare!.isNotEmpty) {
      // If we have both street and subThoroughfare, use subThoroughfare for street2
      if (place.thoroughfare != null && place.thoroughfare!.isNotEmpty) {
        _street1Controller.text =
            '${place.subThoroughfare} ${place.thoroughfare}';
      }
    } else if (place.thoroughfare != null && place.thoroughfare!.isNotEmpty) {
      _street1Controller.text = place.thoroughfare!;
    }

    // Extract additional address info for street 2
    if (place.subLocality != null && place.subLocality!.isNotEmpty) {
      _street2Controller.text = place.subLocality!;
    }

    // Extract city
    if (place.locality != null && place.locality!.isNotEmpty) {
      _cityController.text = place.locality!;
    } else if (place.subAdministrativeArea != null &&
        place.subAdministrativeArea!.isNotEmpty) {
      _cityController.text = place.subAdministrativeArea!;
    }

    // Extract state
    if (place.administrativeArea != null &&
        place.administrativeArea!.isNotEmpty) {
      _stateController.text = place.administrativeArea!;
      selectedState = place.administrativeArea!;
    }

    // Extract postal code
    if (place.postalCode != null && place.postalCode!.isNotEmpty) {
      _zipCodeController.text = place.postalCode!;
    }

    // Clear validation errors after prefilling
    _validateStreet1(_street1Controller.text);
    _validateCity(_cityController.text);
    _validateState(_stateController.text);
    _validateZipCode(_zipCodeController.text);
  }

  // New method to prefill all fields from Address object
  void _prefillFieldsFromAddressObject(Address address) {
    _addressNameController.text = address.addressName;
    _apartmentController.text = address.appartmentNo ?? '';
    _street1Controller.text = address.streetAddress ?? '';
    _street2Controller.text = ''; // Not available in the Address model
    _cityController.text = address.city ?? '';
    _stateController.text = address.state ?? '';
    _zipCodeController.text = address.postalCode ?? '';
    _entryInstructionsController.text = address.specialInstructions ?? '';
    _addressController.text = address.address ?? '';

    // Set position from coordinates
    if (address.lat != null && address.lng != null) {
      _currentPosition = LatLng(address.lat!, address.lng!);
      _updateMarker(_currentPosition!);
    }
  }

  // New method to fetch address by ID
  Future<void> _fetchAddressById(String addressId) async {
    try {
      setState(() {
        _isLoading = true;
      });

      final address = await AddressService().fetchAddressById(addressId);
      _currentAddress = address;
      _prefillFieldsFromAddressObject(address);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to load address: ${e.toString()}');
    }
  }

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

    // Load address data if editing, otherwise auto-locate
    if (widget.addressId != null) {
      _fetchAddressById(widget.addressId!);
    } else {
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
      _apartmentFocus,
      _street1Focus,
      _street2Focus,
      _cityFocus,
      _stateFocus,
      _zipCodeFocus,
      _entryInstructionsFocus,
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

    // Dispose focus nodes
    _addressNameFocus.dispose();
    _apartmentFocus.dispose();
    _street1Focus.dispose();
    _street2Focus.dispose();
    _cityFocus.dispose();
    _stateFocus.dispose();
    _zipCodeFocus.dispose();
    _entryInstructionsFocus.dispose();
    _searchAddressFocus.dispose();

    _stateSearchController.dispose();
    _removeStateOverlay();
    super.dispose();
  }

  Future<void> _autoLocateOnFirstLoad() async {
    // Add a small delay to ensure the widget is fully built
    await Future.delayed(Duration(milliseconds: 300));

    // Check if location services are available before attempting
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // If location services are disabled, just set a default position
      setState(() {
        _currentPosition = LatLng(
          37.7749,
          -122.4194,
        ); // Default to San Francisco
        _updateMarker(_currentPosition!);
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
        _currentPosition = LatLng(
          37.7749,
          -122.4194,
        ); // Default to San Francisco
        _updateMarker(_currentPosition!);
      });
      return;
    }

    // If we have permissions, automatically locate the user
    try {
      await _fetchCurrentLocation();
    } catch (e) {
      // If auto-locate fails, fall back to default location
      print('Auto-locate failed: $e');
      setState(() {
        _currentPosition = LatLng(
          37.7749,
          -122.4194,
        ); // Default to San Francisco
        _updateMarker(_currentPosition!);
      });
    }
  }

  Future<void> _fetchCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return;
      }
    }

    try {
      setState(() {
        _isLoading = true;
      });

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );

      _updatePosition(LatLng(position.latitude, position.longitude));

      setState(() {
        _isLoading = false;
      });

      _showSuccessSnackBar('Location updated successfully!');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to get current location. Please try again.');
    }
  }

  void _updateMarker(LatLng position) {
    setState(() {
      _marker = Marker(
        markerId: MarkerId('selected-location'),
        position: position,
        infoWindow: InfoWindow(
          title:
              _addressNameController.text.isNotEmpty
                  ? _addressNameController.text
                  : 'Selected Location',
          snippet:
              _addressController.text.isNotEmpty
                  ? _addressController.text
                  : 'Tap to select location',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        draggable: true,
        onDragEnd: (LatLng newPosition) {
          _onMarkerDragged(newPosition);
        },
      );
    });
  }

  Future<void> _fetchCoordinatesForAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        Location location = locations.first;
        LatLng position = LatLng(location.latitude, location.longitude);
        _updatePosition(position);
        _mapController?.animateCamera(CameraUpdate.newLatLng(position));
      }
    } catch (e) {
      _fetchCurrentLocation();
    }
  }

  Future<void> _searchAddress(String query) async {
    try {
      List<Location> locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        Location location = locations.first;
        LatLng newPosition = LatLng(location.latitude, location.longitude);
        _updatePosition(newPosition);
        _mapController?.animateCamera(CameraUpdate.newLatLng(newPosition));
      } else {
        _showErrorSnackBar("No location found for the address");
      }
    } catch (e) {
      _showErrorSnackBar("Error searching address");
    }
  }

  void _updatePosition(LatLng position) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    Placemark place = placemarks.first;

    // Build full address string for display
    List<String> addressComponents = [];
    if (place.street != null && place.street!.isNotEmpty) {
      addressComponents.add(place.street!);
    }
    if (place.locality != null && place.locality!.isNotEmpty) {
      addressComponents.add(place.locality!);
    }
    if (place.postalCode != null && place.postalCode!.isNotEmpty) {
      addressComponents.add(place.postalCode!);
    }
    if (place.administrativeArea != null &&
        place.administrativeArea!.isNotEmpty) {
      addressComponents.add(place.administrativeArea!);
    }

    String address = addressComponents.join(', ');

    setState(() {
      _currentPosition = position;
      _addressController.text = address;
      _preFillFieldsFromPlacemark(place);
      _updateMarker(position);
    });
  }

  void _onMarkerDragged(LatLng newPosition) {
    _updatePosition(newPosition);
  }

  Future<void> _submitAddress(
    TextEditingController addressNameController,
    TextEditingController street1Controller,
    TextEditingController street2Controller,
    TextEditingController cityController,
    TextEditingController stateController,
    TextEditingController zipCodeController,
    TextEditingController apartmentController,
    TextEditingController entryInstructionsController,
    LatLng? currentPosition,
    BuildContext parentContext,
  ) async {
    if (addressNameController.text.isEmpty ||
        street1Controller.text.isEmpty ||
        cityController.text.isEmpty ||
        stateController.text.isEmpty ||
        zipCodeController.text.isEmpty) {
      _showErrorSnackBar("Please fill all required fields");
      return;
    }

    String fullAddress = [
      apartmentController.text.isNotEmpty ? apartmentController.text : null,
      street1Controller.text,
      street2Controller.text.isNotEmpty ? street2Controller.text : null,
      cityController.text,
      stateController.text,
      zipCodeController.text,
    ].where((element) => element != null).join(', ');

    setState(() {
      _isLoading = true;
    });

    try {
      final addressData = {
        'address_name': addressNameController.text,
        'label': addressNameController.text,
        'street_address': street1Controller.text,
        'street2': street2Controller.text,
        'city': cityController.text,
        'state': stateController.text,
        'postal_code': zipCodeController.text,
        'appartment_no': apartmentController.text,
        'special_instructions': entryInstructionsController.text,
        'address': fullAddress,
        'lat': currentPosition?.latitude,
        'lng': currentPosition?.longitude,
        'is_primary': false,
        'country': 'US',
      };

      if (entryInstructionsController.text.isEmpty) {
        addressData.remove('special_instructions');
      }

      Address newAddress;
      if (widget.addressId != null) {
        // Update existing address
        newAddress = await AddressService().updateAddress(
          widget.addressId!,
          addressData,
        );
      } else {
        // Add new address
        newAddress = await AddressService().addAddress(addressData);
      }

      setState(() {
        _isLoading = false;
      });

      _showSuccessSnackBar(
        widget.addressId != null
            ? 'Address updated successfully!'
            : 'Address added successfully!',
      );

      // Navigator.pop(parentContext);
      Navigator.pop(parentContext, {
        'name': newAddress.addressName,
        'address': newAddress.address,
        'entryInstructions': newAddress.specialInstructions,
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to save address: ' + e.toString());
    }
  }

  // Validation functions
  void _validateLocation(String value) {
    setState(() {
      _locationError = Validators.validateLocation(value);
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
      _zipCodeError = Validators.validateZipCode(value);
    });
  }

  void _validateStreet1(String value) {
    setState(() {
      _street1Error = Validators.validateAddress(value);
    });
  }

  void _validateApartmentNumber(String value) {
    setState(() {
      _apartmentError = Validators.validateApartmentNumber(value);
    });
  }

  void _validateAddressName(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        _addressNameError = 'Address name is required';
      } else {
        _addressNameError = null;
      }
    });
  }

  bool _validateAllFields() {
    bool isValid = true;

    _validateAddressName(_addressNameController.text);
    _validateState(_stateController.text);
    _validateCity(_cityController.text);
    _validateZipCode(_zipCodeController.text);
    _validateStreet1(_street1Controller.text);
    _validateApartmentNumber(_apartmentController.text);

    if (_addressNameError != null ||
        _stateError != null ||
        _cityError != null ||
        _zipCodeError != null ||
        _street1Error != null ||
        _apartmentError != null) {
      isValid = false;
    }

    return isValid;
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
              'Loading address...',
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
        widget.addressId != null ? 'Edit Address' : 'Add New Address',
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

  // Add these methods to the state class
  void _toggleStateDropdown() {
    if (_isStateDropdownExpanded) {
      _removeStateOverlay();
    } else {
      _showStateOverlay();
    }
    setState(() {
      _isStateDropdownExpanded = !_isStateDropdownExpanded;
      if (!_isStateDropdownExpanded) {
        _stateSearchController.clear();
      }
    });
  }

  void _showStateOverlay() {
    final overlay = Overlay.of(context);
    final size = MediaQuery.of(context).size;
    _stateOverlayEntry = OverlayEntry(
      builder:
          (context) => Positioned(
            top: size.height * 0.45,
            left: size.width * 0.05,
            width: size.width * 0.88,
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                  border: Border.all(color: AppColors.darkGreen),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.03,
                        vertical: size.height * 0.01,
                      ),
                      child: Container(
                        height: size.height * 0.03,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(
                            size.width * 0.035,
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.01,
                        ),
                        alignment: Alignment.centerLeft,
                        child: TextFormField(
                          controller: _stateSearchController,
                          onChanged: (value) => setState(() {}),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Outfit-Thin',
                            fontWeight: FontWeight.w900,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search',
                            hintStyle: TextStyle(
                              color: Color(0xff6C6963),
                              fontSize: 18,
                              fontFamily: 'Outfit-Thin',
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                        ),
                      ),
                    ),
                    Divider(height: size.height * 0.01),
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: size.height * 0.15,
                      ),
                      child:
                          _getFilteredStates().isEmpty
                              ? const ListTile(
                                title: Text(
                                  'No results found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontFamily: 'Outfit-Thin',
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                dense: true,
                              )
                              : ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: _getFilteredStates().length,
                                itemBuilder: (context, index) {
                                  final state = _getFilteredStates()[index];
                                  return ListTile(
                                    title: Text(
                                      state,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        color: Colors.black,
                                        fontFamily: 'Outfit-Thin',
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    onTap: () {
                                      setState(() {
                                        selectedState = state;
                                        _stateController.text = state;
                                        _isStateDropdownExpanded = false;
                                      });
                                      _validateState(state);
                                      _removeStateOverlay();
                                    },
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

    overlay.insert(_stateOverlayEntry!);
  }

  void _removeStateOverlay() {
    _stateOverlayEntry?.remove();
    _stateOverlayEntry = null;
  }

  List<String> _getFilteredStates() {
    final states = [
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

    if (_stateSearchController.text.isEmpty) {
      return states;
    }

    return states
        .where(
          (state) => state.toLowerCase().contains(
            _stateSearchController.text.toLowerCase(),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _buildAppBar(screenWidth),
      body:
          _currentPosition == null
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
                          target: _currentPosition!,
                          zoom: 17,
                        ),
                        markers: _marker != null ? {_marker!} : {},
                        onMapCreated: (controller) {
                          _mapController = controller;
                        },
                        onTap: (LatLng position) {
                          _updatePosition(position);
                          _mapController?.animateCamera(
                            CameraUpdate.newLatLng(position),
                          );
                        },
                        myLocationEnabled: true,
                        myLocationButtonEnabled:
                            false, // Disable default button, we'll use custom
                        zoomControlsEnabled: false,
                        mapType: MapType.terrain,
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
                            onTap: _isLoading ? null : _fetchCurrentLocation,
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
                            child: CustomScrollView(
                              controller: scrollController,
                              slivers: [
                                // Handle bar
                                SliverToBoxAdapter(
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: Container(
                                        width: 50,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: AppColors.gray,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Header
                                SliverToBoxAdapter(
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
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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
                                            widget.addressId != null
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
                                                widget.addressId != null
                                                    ? "Edit Address"
                                                    : "Add New Address",
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontFamily: 'Unbounded-Bold',
                                                  color: AppColors.darkGreen,
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                "Configure your address details and location",
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontFamily: 'Outfit-Regular',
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
                                        _buildFieldLabel('Full Address', false),
                                        SizedBox(height: 8),
                                        CustomTextInput(
                                          controller: _addressController,
                                          focusNode: _searchAddressFocus,
                                          placeholder: 'Full Address',
                                          maxLines: 1,
                                          keyboardType: TextInputType.text,
                                          onEditingComplete: () {
                                            if (_addressController
                                                .text
                                                .isNotEmpty) {
                                              _searchAddress(
                                                _addressController.text,
                                              );
                                            }
                                          },
                                        ),
                                        SizedBox(height: screenHeight * 0.02),
                                        _buildFieldLabel('Address Name', true),
                                        SizedBox(height: 8),
                                        CustomTextInput(
                                          controller: _addressNameController,
                                          focusNode: _addressNameFocus,
                                          placeholder:
                                              'Address Name (e.g. Home, Work)',
                                          maxLines: 1,
                                          keyboardType: TextInputType.text,
                                          hasError: _addressNameError != null,
                                          errorText: _addressNameError,
                                          onChanged: (value) {
                                            _validateAddressName(value);
                                          },
                                        ),
                                        SizedBox(height: screenHeight * 0.02),
                                        _buildFieldLabel(
                                          'Apartment/Unit Number',
                                          true,
                                        ),
                                        SizedBox(height: 8),
                                        CustomTextInput(
                                          controller: _apartmentController,
                                          focusNode: _apartmentFocus,
                                          placeholder:
                                              'Apartment/Unit Number (optional)',
                                          maxLines: 1,
                                          keyboardType: TextInputType.text,
                                          hasError: _apartmentError != null,
                                          errorText: _apartmentError,
                                          onChanged: (value) {
                                            _validateApartmentNumber(value);
                                          },
                                        ),
                                        SizedBox(height: screenHeight * 0.02),
                                        _buildFieldLabel(
                                          'Street Address 1',
                                          true,
                                        ),
                                        SizedBox(height: 8),
                                        CustomTextInput(
                                          controller: _street1Controller,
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
                                          controller: _street2Controller,
                                          focusNode: _street2Focus,
                                          placeholder:
                                              'Additional address info (optional)',
                                          maxLines: 1,
                                          keyboardType: TextInputType.text,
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
                                                    'City',
                                                    true,
                                                  ),
                                                  SizedBox(height: 8),
                                                  CustomTextInput(
                                                    controller: _cityController,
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
                                            SizedBox(width: screenWidth * 0.03),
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
                                                        _stateController,
                                                    focusNode: _stateFocus,
                                                    placeholder: 'Enter state',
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
                                          ],
                                        ),
                                        SizedBox(height: screenHeight * 0.02),
                                        _buildFieldLabel('Zip Code', true),
                                        SizedBox(height: 8),
                                        CustomTextInput(
                                          controller: _zipCodeController,
                                          focusNode: _zipCodeFocus,
                                          placeholder: 'Enter zip code',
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
                                        SizedBox(height: screenHeight * 0.02),
                                        _buildFieldLabel(
                                          'Entry Instructions',
                                          false,
                                        ),
                                        SizedBox(height: 8),
                                        CustomTextInput(
                                          controller:
                                              _entryInstructionsController,
                                          focusNode: _entryInstructionsFocus,
                                          placeholder:
                                              'Special delivery instructions (optional)',
                                          maxLines: 3,
                                          keyboardType: TextInputType.text,
                                        ),
                                        SizedBox(height: screenHeight * 0.03),
                                        CustomButton(
                                          text:
                                              widget.addressId != null
                                                  ? 'SAVE CHANGES'
                                                  : 'ADD ADDRESS',
                                          isLoading: _isLoading,
                                          onPressed: () async {
                                            if (_validateAllFields()) {
                                              await _submitAddress(
                                                _addressNameController,
                                                _street1Controller,
                                                _street2Controller,
                                                _cityController,
                                                _stateController,
                                                _zipCodeController,
                                                _apartmentController,
                                                _entryInstructionsController,
                                                _currentPosition,
                                                context,
                                              );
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
                        );
                      },
                    ),
                  ],
                ),
              ),
    );
  }
}
