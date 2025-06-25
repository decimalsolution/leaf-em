import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class AddServiceAreaCP extends StatefulWidget {
  const AddServiceAreaCP({super.key});

  @override
  _AddServiceAreaCPState createState() => _AddServiceAreaCPState();
}

class _AddServiceAreaCPState extends State<AddServiceAreaCP> {
  TextEditingController addnewaddressController = TextEditingController();
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  LatLng? _selectedPosition;
  double _radius = 1000;
  Set<Marker> _markers = {
    Marker(
      markerId: MarkerId('selectedLocation'),
      position: LatLng(0, 0),
      infoWindow: InfoWindow(title: 'Selected Location'),
    ),
  };

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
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

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
      _selectedPosition = _currentPosition;
      _updateAddressFromLatLng(_currentPosition!);
      _updateMarker(_currentPosition!);
    });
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
      final dio = Dio();
      final response = await dio.get(
        url.toString(),
        options: Options(
          headers: {
            'User-Agent': 'YourAppName/1.0 (your.email@example.com)',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        final address = data['display_name'] ?? 'Unknown address';
        setState(() {
          addnewaddressController.text = address;
        });
      } else {
        throw Exception('Failed to reverse geocode');
      }
    } catch (e) {
      print('Error reverse geocoding: $e');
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

  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) return;

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=jsonv2&q=${Uri.encodeQueryComponent(query)}&addressdetails=1&limit=1',
      );
      final dio = Dio();
      final response = await dio.get(
        url.toString(),
        options: Options(
          headers: {
            'User-Agent': 'YourAppName/1.0 (your.email@example.com)',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data =
            response.data is String ? jsonDecode(response.data) : response.data;
        if (data.isNotEmpty) {
          final result = data[0];
          final newPosition = LatLng(
            double.parse(result['lat']),
            double.parse(result['lon']),
          );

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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                'No results found for "$query".',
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

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10,
              bottom: screenHeight * 0.02,
              left: screenWidth * 0.05,
              right: screenWidth * 0.05,
            ),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(screenWidth * 0.05),
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Add Service Area',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.lightGreen,
                    fontFamily: 'Outfit-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                ProgressDivider(userType: '', currentStep: 4),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                _selectedPosition == null
                    ? Center(child: CircularProgressIndicator())
                    : GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _selectedPosition!,
                        zoom: 12,
                      ),
                      circles: {
                        Circle(
                          circleId: CircleId('serviceArea'),
                          center: _selectedPosition!,
                          radius: _radius,
                          fillColor: Colors.green.withOpacity(0.3),
                          strokeWidth: 2,
                          strokeColor: Colors.green,
                        ),
                      },
                      markers: _markers,
                      onMapCreated: (GoogleMapController controller) {
                        _mapController = controller;
                      },
                      onTap: (LatLng position) {
                        setState(() {
                          _selectedPosition = position;
                          _updateAddressFromLatLng(position);
                          _updateMarker(position);
                        });
                      },
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                    ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                      vertical: screenHeight * 0.03,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(screenWidth * 0.05),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Add a Service Area",
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Outfit-Bold',
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        TextField(
                          controller: addnewaddressController,
                          keyboardType: TextInputType.streetAddress,
                          maxLines: 1,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontFamily: 'Outfit-Thin',
                            fontWeight: FontWeight.w900,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search address',
                            hintStyle: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontFamily: 'Outfit-Thin',
                              fontWeight: FontWeight.w900,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.025,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.025,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.025,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.025,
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Radius: ${_radius.toStringAsFixed(0)} meters",
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Outfit-Regular',
                                color: Colors.black,
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                value: _radius,
                                min: 100,
                                max: 5000,
                                divisions: 49,
                                activeColor: AppColors.primaryButton,
                                onChanged: (newRadius) {
                                  setState(() {
                                    _radius = newRadius;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        CustomButton(
                          text: 'ADD SERVICE AREA',
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Center(
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          SitterOnboarding(userType: ''),
                                ),
                              );
                            },
                            child: Text(
                              'NEXT',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.primaryButton,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.primaryButton,
                                fontFamily: 'Outfit-Bold',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    addnewaddressController.dispose();
    _mapController?.dispose();
    super.dispose();
  }
}
