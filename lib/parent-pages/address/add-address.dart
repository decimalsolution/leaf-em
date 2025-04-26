import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class AddAddressScreen extends StatefulWidget {
  @override
  _AddAddressScreenState createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  TextEditingController _addressController = TextEditingController();
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  Marker? _marker;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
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

    if (_mapController != null) {
      _mapController!.animateCamera(CameraUpdate.newLatLng(position));
    }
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
                    myLocationEnabled: true,
                    zoomControlsEnabled: false,
                    mapType: MapType.normal,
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
                    initialChildSize: 0.28,
                    minChildSize: 0.28,
                    maxChildSize: 0.5,
                    builder: (context, scrollController) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(screenWidth * 0.09),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.05,
                        ),
                        child: ListView(
                          controller: scrollController,
                          children: [
                            SizedBox(height: screenHeight * 0.02),
                            Text(
                              "Add a New Address",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.015),
                            TextField(
                              controller: _addressController,
                              readOnly: true,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.grey[300],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.07,
                                  ),
                                  borderSide: BorderSide(
                                    color: Colors.green.shade900,
                                    width: screenWidth * 0.003,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.07,
                                  ),
                                  borderSide: BorderSide(
                                    color: Colors.green.shade900,
                                    width: screenWidth * 0.0045,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.07,
                                  ),
                                  borderSide: BorderSide(
                                    color: Colors.green.shade900,
                                    width: screenWidth * 0.003,
                                  ),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.05,
                                  vertical: screenHeight * 0.02,
                                ),
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            CustomButton(
                              text: 'ADD ADDRESS',
                              onPressed: () {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: Colors.green,
                                    content: Text(
                                      "Address Added Successfully",
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: screenHeight * 0.02),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
    );
  }
}
