import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leaf_em/services/service_area_service.dart';

class AddServiceArea extends StatefulWidget {
  final String? serviceAreaId; // Accept only the id

  const AddServiceArea({super.key, this.serviceAreaId});

  @override
  _AddServiceAreaState createState() => _AddServiceAreaState();
}

class _AddServiceAreaState extends State<AddServiceArea> {
  TextEditingController addressnameController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController zipCodeController = TextEditingController();
  TextEditingController street1Controller = TextEditingController();
  TextEditingController street2Controller = TextEditingController();
  TextEditingController addnewaddressController = TextEditingController();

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
    if (widget.serviceAreaId != null) {
      _loadServiceArea(widget.serviceAreaId!);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Failed to load service area. $_error',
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
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Failed to save service area. ${e.toString()}',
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

  @override
  void dispose() {
    addnewaddressController.dispose();
    addressnameController.dispose();
    stateController.dispose();
    cityController.dispose();
    zipCodeController.dispose();
    street1Controller.dispose();
    street2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final globalContext = context;
    return Scaffold(
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : _selectedPosition == null
              ? Center(child: CircularProgressIndicator())
              : Stack(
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
                        radius: milesToMeters(
                          _radius,
                        ), // Only convert here for map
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: 8),
                              Center(
                                child: Container(
                                  width: screenWidth * 0.5,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              Center(
                                child: Text(
                                  widget.serviceAreaId != null
                                      ? "Edit Service Area"
                                      : "Add a Service Area",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              TextField(
                                controller: addressnameController,
                                decoration: InputDecoration(
                                  hintText:
                                      'Service Area Name (e.g. Home, Office)',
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
                                controller: stateController,
                                decoration: InputDecoration(
                                  hintText: 'State',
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
                                controller: cityController,
                                decoration: InputDecoration(
                                  hintText: 'City',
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
                                controller: zipCodeController,
                                decoration: InputDecoration(
                                  hintText: 'Zip Code',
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
                                controller: street1Controller,
                                decoration: InputDecoration(
                                  hintText: 'Street 1',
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
                                controller: street2Controller,
                                decoration: InputDecoration(
                                  hintText: 'Street 2',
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
                                controller: addnewaddressController,
                                keyboardType: TextInputType.streetAddress,
                                maxLines: 1,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Thin',
                                  fontWeight: FontWeight.w900,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Search service area address',
                                  hintStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Thin',
                                    fontWeight: FontWeight.w900,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                  suffixIcon: Icon(Icons.search),
                                ),
                                onSubmitted: (value) {
                                  _searchAddress(value);
                                },
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              Text(
                                "Radius: " +
                                    _radius.toStringAsFixed(0) +
                                    " miles",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Regular',
                                  color: Colors.black,
                                ),
                              ),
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
                                  value: _radius.clamp(0, 50),
                                  min: 0,
                                  max: 50,
                                  divisions: 50,
                                  activeColor: Colors.green,
                                  // label: "${_radius.toStringAsFixed(0)} miles",
                                  onChanged: (newMiles) {
                                    setState(() {
                                      _radius = newMiles;
                                    });
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                                    widget.serviceAreaId != null
                                        ? 'UPDATE SERVICE AREA'
                                        : 'ADD SERVICE AREA',
                                onPressed: () async {
                                  if (addnewaddressController.text.isNotEmpty &&
                                      _selectedPosition != null) {
                                    await _saveServiceArea();
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(
                                      globalContext,
                                    ).showSnackBar(
                                      SnackBar(
                                        backgroundColor: Colors.green,
                                        content: Text(
                                          widget.serviceAreaId != null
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
                                    Navigator.pop(globalContext, true);
                                  } else {
                                    ScaffoldMessenger.of(
                                      globalContext,
                                    ).showSnackBar(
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

  Widget _buildTickLabel(String value) {
    return Text(
      "$value mi",
      style: TextStyle(fontSize: 12, color: Colors.grey),
    );
  }
}
