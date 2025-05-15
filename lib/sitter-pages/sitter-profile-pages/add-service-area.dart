import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddServiceArea extends StatefulWidget {
  final Map<String, dynamic>? serviceArea; // For editing existing service area
  final int? index; // Index of the service area being edited

  const AddServiceArea({Key? key, this.serviceArea, this.index})
    : super(key: key);

  @override
  _AddServiceAreaState createState() => _AddServiceAreaState();
}

class _AddServiceAreaState extends State<AddServiceArea> {
  TextEditingController addnewaddressController = TextEditingController();
  TextEditingController addressnameController = TextEditingController();

  double metersToMiles(double meters) {
    return meters / 1609.34;
  }

  double milesToMeters(double miles) {
    return miles * 1609.34;
  }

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
    if (widget.serviceArea != null) {
      setState(() {
        addressnameController.text = widget.serviceArea!['name'] ?? '';
        addnewaddressController.text = widget.serviceArea!['address'] ?? '';
        _selectedPosition = LatLng(
          widget.serviceArea!['latitude'] ?? 0,
          widget.serviceArea!['longitude'] ?? 0,
        );
        _radius = widget.serviceArea!['radius'] ?? 1000;
        _updateMarker(_selectedPosition!);
      });
    } else {
      _getCurrentLocation();
    }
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
          infoWindow: InfoWindow(title: '${addnewaddressController.text}'),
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
        setState(() {
          addnewaddressController.text = address;
          _selectedPosition = position;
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
          setState(() {
            _selectedPosition = newPosition;
            addnewaddressController.text = result['display_name'] ?? query;
            _updateMarker(newPosition);
          });
          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: newPosition, zoom: 8),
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

  Future<void> _saveServiceArea() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> serviceAreas = prefs.getStringList('service_areas') ?? [];

    Map<String, dynamic> newServiceArea = {
      'name': addressnameController.text,
      'address': addnewaddressController.text,
      'latitude': _selectedPosition!.latitude,
      'longitude': _selectedPosition!.longitude,
      'radius': _radius,
    };

    if (widget.index != null) {
      serviceAreas[widget.index!] = jsonEncode(newServiceArea);
    } else {
      serviceAreas.add(jsonEncode(newServiceArea));
    }

    await prefs.setStringList('service_areas', serviceAreas);
  }

  @override
  void dispose() {
    addnewaddressController.dispose();
    addressnameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Column(
        children: [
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
                          controller: addressnameController,
                          keyboardType: TextInputType.streetAddress,
                          maxLines: 1,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontFamily: 'Outfit-Thin',
                            fontWeight: FontWeight.w900,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Name Address (e.g. Home, Office)',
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
                            showValueIndicator: ShowValueIndicator.always,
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
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
                        SizedBox(height: screenHeight * 0.02),
                        CustomButton(
                          text:
                              widget.index != null
                                  ? 'UPDATE SERVICE AREA'
                                  : 'ADD SERVICE AREA',
                          onPressed: () async {
                            if (addnewaddressController.text.isNotEmpty &&
                                _selectedPosition != null) {
                              await _saveServiceArea();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.green,
                                  content: Text(
                                    widget.index != null
                                        ? 'Service area updated successfully!'
                                        : 'Service area saved successfully!',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontFamily: 'Outfit-Thin',
                                    ),
                                  ),
                                ),
                              );
                              Navigator.pop(context, true);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text(
                                    'Please select a valid address.',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontFamily: 'Outfit-Thin',
                                    ),
                                  ),
                                ),
                              );
                            }
                          },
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

  Widget _buildTickLabel(String value) {
    return Text(
      "$value mi",
      style: TextStyle(fontSize: 12, color: Colors.grey),
    );
  }
}
