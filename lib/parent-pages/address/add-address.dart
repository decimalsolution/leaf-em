import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/models/address.dart';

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
                              TextField(
                                controller: _addressController,
                                decoration: InputDecoration(
                                  hintText: 'Search Address',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                                onSubmitted: (value) {
                                  if (value.isNotEmpty) {
                                    _searchAddress(value);
                                  }
                                },
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: _addressNameController,
                                decoration: InputDecoration(
                                  hintText: 'Address Name (e.g. Home, Work)',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: _apartmentController,
                                decoration: InputDecoration(
                                  hintText: 'Apartment No',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: _street1Controller,
                                decoration: InputDecoration(
                                  hintText: 'Street 1 *',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: _street2Controller,
                                decoration: InputDecoration(
                                  hintText: 'Street 2',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: _cityController,
                                decoration: InputDecoration(
                                  hintText: 'City',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: _stateController,
                                decoration: InputDecoration(
                                  hintText: 'State',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: _zipCodeController,
                                decoration: InputDecoration(
                                  hintText: 'Zip Code',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: _entryInstructionsController,
                                decoration: InputDecoration(
                                  hintText: 'Entry Instructions',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomButton(
                                text:
                                    widget.initialAddress != null
                                        ? 'SAVE CHANGES'
                                        : 'ADD ADDRESS',
                                onPressed: () async {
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
