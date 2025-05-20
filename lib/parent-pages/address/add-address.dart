import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class AddAddressScreen extends StatefulWidget {
  final Map<String, String>? initialAddress;
  final int? editIndex;

  const AddAddressScreen({this.initialAddress, this.editIndex});

  @override
  _AddAddressScreenState createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  TextEditingController _addressController = TextEditingController();
  TextEditingController _addressNameController = TextEditingController();
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  Marker? _marker;

  @override
  void initState() {
    super.initState();
    if (widget.initialAddress != null) {
      _addressNameController.text = widget.initialAddress!['name']!;
      _addressController.text = widget.initialAddress!['address']!;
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

  void _showAddressFormBottomSheet() {
    final TextEditingController _apartmentController = TextEditingController();
    final TextEditingController _street1Controller = TextEditingController();
    final TextEditingController _street2Controller = TextEditingController();
    final TextEditingController _cityController = TextEditingController();
    final TextEditingController _stateController = TextEditingController();
    final TextEditingController _zipCodeController = TextEditingController();
    final TextEditingController _entryInstructionsController =
        TextEditingController();
    final TextEditingController _fullAddressController = TextEditingController(
      text: _addressController.text,
    );

    // Pre-fill fields based on current address
    if (_addressController.text.isNotEmpty) {
      List<String> addressParts = _addressController.text.split(', ');
      if (addressParts.length >= 4) {
        _street1Controller.text = addressParts[0];
        _cityController.text = addressParts[1];
        _zipCodeController.text = addressParts[2];
        _stateController.text = addressParts[3].split(' ').first;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final screenHeight = MediaQuery.of(context).size.height;
        final screenWidth = MediaQuery.of(context).size.width;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: screenWidth * 0.05,
            right: screenWidth * 0.05,
            top: screenHeight * 0.02,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.initialAddress != null
                      ? "Edit Address"
                      : "Add a New Address",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _fullAddressController,
                  decoration: InputDecoration(
                    hintText: 'Enter your address',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _addressNameController,
                  decoration: InputDecoration(
                    hintText: 'Address Name (e.g. Home, Work)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _apartmentController,
                  decoration: InputDecoration(
                    hintText: 'Apartment No',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _street1Controller,
                  decoration: InputDecoration(
                    hintText: 'Street 1 *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _street2Controller,
                  decoration: InputDecoration(
                    hintText: 'Street 2',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    hintText: 'City',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _stateController,
                  decoration: InputDecoration(
                    hintText: 'State',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _zipCodeController,
                  decoration: InputDecoration(
                    hintText: 'Zip Code',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                TextField(
                  controller: _entryInstructionsController,
                  decoration: InputDecoration(
                    hintText: 'Entry Instructionss',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, fontFamily: 'Outfit-Medium'),
                ),
                SizedBox(height: screenHeight * 0.02),
                CustomButton(
                  text:
                      widget.initialAddress != null
                          ? 'SAVE CHANGES'
                          : 'ADD ADDRESS',
                  onPressed: () {
                    if (_addressNameController.text.isEmpty ||
                        _street1Controller.text.isEmpty ||
                        _cityController.text.isEmpty ||
                        _stateController.text.isEmpty ||
                        _zipCodeController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.red,
                          content: Text("Please fill all required fields"),
                        ),
                      );
                      return;
                    }

                    String fullAddress = [
                      _apartmentController.text.isNotEmpty
                          ? _apartmentController.text
                          : null,
                      _street1Controller.text,
                      _street2Controller.text.isNotEmpty
                          ? _street2Controller.text
                          : null,
                      _cityController.text,
                      _stateController.text,
                      _zipCodeController.text,
                    ].where((element) => element != null).join(', ');

                    Navigator.pop(context);
                    Navigator.pop(context, {
                      'name': _addressNameController.text,
                      'address': fullAddress,
                      'entryInstructions':
                          _entryInstructionsController.text.isNotEmpty
                              ? _entryInstructionsController.text
                              : null,
                    });
                  },
                ),
                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        );
      },
    );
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
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: screenHeight * 0.25,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(screenWidth * 0.09),
                        ),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                        vertical: screenHeight * 0.01,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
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
                          SizedBox(height: screenHeight * 0.015),
                          CustomButton(
                            text:
                                widget.initialAddress != null
                                    ? 'NEXT'
                                    : 'ADD ADDRESS',
                            onPressed: _showAddressFormBottomSheet,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
