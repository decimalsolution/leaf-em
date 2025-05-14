import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/app-colors.dart';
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
      // Fallback to current location if address geocoding fails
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
        "${place.street}, ${place.locality}, ${place.postalCode}, ${place.country}";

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
                          SizedBox(height: screenHeight * 0.01),
                          TextField(
                            controller: _addressNameController,
                            decoration: InputDecoration(
                              hintText: 'Address Name (e.g. Home, Work)',
                              hintStyle: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit-Medium',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.03,
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.darkGreen,
                                  width: 1,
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
                                    ? 'SAVE CHANGES'
                                    : 'ADD ADDRESS',
                            onPressed: () {
                              if (_addressNameController.text.isEmpty ||
                                  _addressController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: Colors.red,
                                    content: Text(
                                      "Please enter address name and select a location",
                                    ),
                                  ),
                                );
                                return;
                              }

                              Navigator.pop(context, {
                                'name': _addressNameController.text,
                                'address': _addressController.text,
                              });
                            },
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
