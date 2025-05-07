import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class SitterAppointmentOverview extends StatefulWidget {
  const SitterAppointmentOverview({super.key});

  @override
  State<SitterAppointmentOverview> createState() =>
      _SitterAppointmentOverviewState();
}

class _SitterAppointmentOverviewState extends State<SitterAppointmentOverview> {
  bool _isAccepted = false;
  bool _saveChanges = false;
  bool _isEditing = false;
  late GoogleMapController mapController;
  LatLng? _currentLatLng;
  String? _currentAddress;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _currentLatLng = LatLng(position.latitude, position.longitude);
    });

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    if (placemarks.isNotEmpty) {
      final place = placemarks.first;
      setState(() {
        _currentAddress =
            "${place.street}, ${place.locality}, ${place.administrativeArea}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.02,
        title: const Text(
          'Appointment Overview',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Unbounded-Medium',
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.green[900],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_saveChanges)
              Container(
                padding: EdgeInsets.all(screenWidth * 0.03),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/icons/infoBadg.png',
                      width: screenWidth * 0.03,
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Expanded(
                      child: Text(
                        "Please await Parent Name decision on the updated amount \$25.00. for the Appointment No. # Thank you for your patience!",
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.mediumGreen,
                          fontFamily: 'Outfit-Medium',
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ),
                  ],
                ),
              ),
            if (_saveChanges) SizedBox(height: screenHeight * 0.02),
            Row(
              children: [
                Icon(Icons.location_on, color: AppColors.mediumGreen),
                SizedBox(width: screenWidth * 0.02),
                Text(
                  'Appointment Address',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Medium',
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            Container(
              padding: EdgeInsets.all(screenWidth * 0.03),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: screenHeight * 0.2,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    child:
                        _currentLatLng == null
                            ? const Center(child: CircularProgressIndicator())
                            : ClipRRect(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              child: GoogleMap(
                                initialCameraPosition: CameraPosition(
                                  target: _currentLatLng!,
                                  zoom: 15,
                                ),
                                markers: {
                                  Marker(
                                    markerId: const MarkerId('currentLocation'),
                                    position: _currentLatLng!,
                                  ),
                                },
                                onMapCreated: (GoogleMapController controller) {
                                  mapController = controller;
                                },
                                zoomControlsEnabled: false,
                                myLocationButtonEnabled: false,
                              ),
                            ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    _currentAddress ?? 'Fetching location...',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.mediumGreen,
                ),
                SizedBox(width: screenWidth * 0.02),
                Text(
                  'Appointment Summary',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Medium',
                  ),
                ),
                Spacer(),
                if (_isAccepted)
                  IconButton(
                    icon: Image.asset(
                      'assets/images/edit.png',
                      width: screenWidth * 0.04,
                      color: AppColors.primaryButton,
                    ),
                    onPressed: () {
                      setState(() {
                        _isEditing = true;
                      });
                    },
                  ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(screenWidth * 0.03),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      if (_isAccepted)
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.green,
                          size: screenWidth * 0.03,
                        ),
                      SizedBox(width: screenWidth * 0.015),
                      Text(
                        '1-5 Plants',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                      const Spacer(),
                      Text(
                        '\$15.00',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Divider(color: Colors.grey[300], thickness: 1),
                  SizedBox(height: screenHeight * 0.01),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                      Text(
                        '\$15.00',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Platform Service Fee',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                      Text(
                        '\$1.50',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Divider(color: Colors.grey[300], thickness: 1),
                  SizedBox(height: screenHeight * 0.01),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                      Text(
                        '\$16.50',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  if (_isEditing)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _isEditing = false;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.darkGreen),
                              padding: EdgeInsets.symmetric(
                                vertical: screenHeight * 0.015,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.03,
                                ),
                              ),
                            ),
                            child: Text(
                              'DISCARD',
                              style: TextStyle(
                                color: AppColors.darkGreen,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _saveChanges = true;
                                _isEditing = false;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryButton,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'SAVE CHANGES',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  SizedBox(height: screenHeight * 0.01),
                ],
              ),
            ),
            const Spacer(),
            if (!_isAccepted)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isAccepted = true;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'ACCEPT',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.darkGreen),
                        padding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.015,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                      ),
                      child: Text(
                        'REJECT',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontFamily: 'Outfit-Medium',
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
