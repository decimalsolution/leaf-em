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
  final Map<String, String>? initialAddress;
  final int? editIndex;

  const AddAddressScreen({super.key, this.initialAddress, this.editIndex});

  @override
  _AddAddressScreenState createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  TextEditingController _addressController = TextEditingController();
  TextEditingController _addressNameController = TextEditingController();
  TextEditingController _apartmentController = TextEditingController();
  TextEditingController _street1Controller = TextEditingController();
  TextEditingController _street2Controller = TextEditingController();
  TextEditingController _cityController = TextEditingController();
  TextEditingController _stateController = TextEditingController();
  TextEditingController _zipCodeController = TextEditingController();
  TextEditingController _entryInstructionsController = TextEditingController();
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  Marker? _marker;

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

  void _preFillFieldsFromAddress(String address) {
    List<String> addressParts = address.split(', ');
    if (addressParts.length >= 4) {
      _street1Controller.text = addressParts[0];
      _cityController.text = addressParts[1];
      _zipCodeController.text = addressParts[2];
      _stateController.text = addressParts[3].split(' ').first;
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialAddress != null) {
      _addressNameController.text = widget.initialAddress!['name']!;
      _addressController.text = widget.initialAddress!['address']!;
      _preFillFieldsFromAddress(widget.initialAddress!['address']!);
      _fetchCoordinatesForAddress(widget.initialAddress!['address']!);
    } else {
      _fetchCurrentLocation();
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

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    _updatePosition(LatLng(position.latitude, position.longitude));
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("No location found for the address"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Error searching address"),
        ),
      );
    }
  }

  void _updatePosition(LatLng position) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    Placemark place = placemarks.first;

    String address =
        "${place.street}, ${place.locality}, ${place.postalCode}, ${place.administrativeArea}";

    setState(() {
      _currentPosition = position;
      _addressController.text = address;
      _preFillFieldsFromAddress(address);
      _marker = Marker(
        markerId: MarkerId('selected-location'),
        position: position,
        draggable: true,
        onDragEnd: (LatLng newPosition) {
          _onMarkerDragged(newPosition);
        },
      );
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
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Please fill all required fields"),
          behavior: SnackBarBehavior.floating,
        ),
      );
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

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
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

      final newAddress = await AddressService().addAddress(addressData);
      Navigator.of(parentContext, rootNavigator: true).pop(); // remove loading
      Navigator.pop(parentContext);
      Navigator.pop(parentContext, {
        'name': newAddress.addressName,
        'address': newAddress.address,
        'entryInstructions': newAddress.specialInstructions,
      });
    } catch (e) {
      Navigator.of(parentContext, rootNavigator: true).pop(); // remove loading
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to add address: ' + e.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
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

    _validateLocation(_addressNameController.text);
    _validateState(selectedState ?? '');
    _validateCity(_cityController.text);
    _validateZipCode(_zipCodeController.text);
    _validateStreet1(_street1Controller.text);
    _validateApartmentNumber(_apartmentController.text);
    _validateAddressName(_addressNameController.text);

    if (_locationError != null ||
        _stateError != null ||
        _cityError != null ||
        _zipCodeError != null ||
        _street1Error != null ||
        _apartmentError != null ||
        _addressNameError != null) {
      isValid = false;
    }

    return isValid;
  }

  // Add this method to the state class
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
  void dispose() {
    _stateSearchController.dispose();
    _removeStateOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body:
          _currentPosition == null
              ? Center(child: CircularProgressIndicator())
              : Stack(
                children: [
                  GoogleMap(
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
                    zoomControlsEnabled: false,
                    mapType: MapType.terrain,
                  ),
                  Positioned(
                    top: screenHeight * 0.04,
                    left: screenWidth * 0.04,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, size: 24),
                      ),
                    ),
                  ),
                  DraggableScrollableSheet(
                    initialChildSize: 0.45,
                    minChildSize: 0.25,
                    maxChildSize: 0.95,
                    builder: (context, scrollController) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(screenWidth * 0.09),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, -2),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.05,
                          vertical: screenHeight * 0.01,
                        ),
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: 8),
                              Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              Text(
                                widget.initialAddress != null
                                    ? "Edit Address"
                                    : "Add a New Address",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomTextInput(
                                controller: _addressController,
                                placeholder: 'Search Address',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                onEditingComplete: () {
                                  if (_addressController.text.isNotEmpty) {
                                    _searchAddress(_addressController.text);
                                  }
                                },
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomTextInput(
                                controller: _addressNameController,
                                placeholder: 'Address Name (e.g. Home, Work)*',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                hasError: _addressNameError != null,
                                errorText: _addressNameError,
                                onChanged: (value) {
                                  _validateAddressName(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomTextInput(
                                controller: _apartmentController,
                                placeholder: 'Apartment No*',
                                maxLines: 1,
                                keyboardType: TextInputType.number,
                                hasError: _apartmentError != null,
                                errorText: _apartmentError,
                                onChanged: (value) {
                                  _validateApartmentNumber(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomTextInput(
                                controller: _street1Controller,
                                placeholder: 'Street 1*',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                hasError: _street1Error != null,
                                errorText: _street1Error,
                                onChanged: (value) {
                                  _validateStreet1(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomTextInput(
                                controller: _street2Controller,
                                placeholder: 'Street 2',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomTextInput(
                                controller: _cityController,
                                placeholder: 'City*',
                                maxLines: 1,
                                keyboardType: TextInputType.text,
                                hasError: _cityError != null,
                                errorText: _cityError,
                                onChanged: (value) {
                                  _validateCity(value);
                                },
                              ),
                              // SizedBox(height: screenHeight * 0.02),
                              // GestureDetector(
                              //   behavior: HitTestBehavior.opaque,
                              //   onTap: () {
                              //     if (_isStateDropdownExpanded)
                              //       _toggleStateDropdown();
                              //   },
                              //   child: Column(
                              //     crossAxisAlignment: CrossAxisAlignment.start,
                              //     children: [
                              //       InkWell(
                              //         onTap: _toggleStateDropdown,
                              //         child: Container(
                              //           height: screenHeight * 0.06,
                              //           width: screenWidth * 0.88,
                              //           decoration: BoxDecoration(
                              //             color: Colors.white,
                              //             borderRadius: BorderRadius.circular(
                              //               screenWidth * 0.035,
                              //             ),
                              //             border: Border.all(
                              //               color:
                              //                   _stateError != null
                              //                       ? AppColors.coral
                              //                       : AppColors.darkGreen,
                              //               width: screenWidth * 0.003,
                              //             ),
                              //           ),
                              //           padding: EdgeInsets.symmetric(
                              //             horizontal: screenWidth * 0.03,
                              //             vertical: screenHeight * 0.01,
                              //           ),
                              //           child: Row(
                              //             mainAxisAlignment:
                              //                 MainAxisAlignment.spaceBetween,
                              //             children: [
                              //               Flexible(
                              //                 child: RichText(
                              //                   text: TextSpan(
                              //                     style: const TextStyle(
                              //                       overflow:
                              //                           TextOverflow.ellipsis,
                              //                     ),
                              //                     children: [
                              //                       TextSpan(
                              //                         text:
                              //                             selectedState ??
                              //                             'Select State*',
                              //                         style: TextStyle(
                              //                           color:
                              //                               selectedState ==
                              //                                       null
                              //                                   ? const Color(
                              //                                     0xff6C6963,
                              //                                   )
                              //                                   : Colors
                              //                                       .black87,
                              //                           fontSize: 14,
                              //                           fontFamily:
                              //                               'Outfit-Thin',
                              //                           fontWeight:
                              //                               FontWeight.w900,
                              //                         ),
                              //                       ),
                              //                     ],
                              //                   ),
                              //                   overflow: TextOverflow.ellipsis,
                              //                 ),
                              //               ),
                              //               Icon(
                              //                 _isStateDropdownExpanded
                              //                     ? Icons.keyboard_arrow_up
                              //                     : Icons.keyboard_arrow_down,
                              //                 color: AppColors.darkGreen,
                              //                 size: screenWidth * 0.06,
                              //               ),
                              //             ],
                              //           ),
                              //         ),
                              //       ),
                              //       if (_stateError != null)
                              //         Padding(
                              //           padding: EdgeInsets.only(
                              //             left: screenWidth * 0.03,
                              //             top: 4,
                              //           ),
                              //           child: Text(
                              //             _stateError!,
                              //             style: TextStyle(
                              //               color: AppColors.coral,
                              //               fontSize: 14,
                              //               fontFamily: 'Outfit-Regular',
                              //             ),
                              //           ),
                              //         ),
                              //     ],
                              //   ),
                              // ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomTextInput(
                                controller: _zipCodeController,
                                placeholder: 'Zip Code*',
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
                              CustomTextInput(
                                controller: _entryInstructionsController,
                                placeholder: 'Entry Instructions',
                                maxLines: 3,
                                keyboardType: TextInputType.text,
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomButton(
                                text:
                                    widget.initialAddress != null
                                        ? 'SAVE CHANGES'
                                        : 'ADD ADDRESS',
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
                                  }
                                },
                              ),
                              SizedBox(height: screenHeight * 0.02),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
    );
  }
}
