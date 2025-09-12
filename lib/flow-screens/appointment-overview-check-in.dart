import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/flow-screens/check-in.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/utils/map_navigation_utils.dart';

class AppointmentOverviewCheckIn extends StatefulWidget {
  const AppointmentOverviewCheckIn({super.key});

  @override
  _AppointmentOverviewCheckInState createState() =>
      _AppointmentOverviewCheckInState();
}

class _AppointmentOverviewCheckInState
    extends State<AppointmentOverviewCheckIn> {
  // ignore: unused_field
  GoogleMapController? _mapController;
  Position? _currentPosition;
  String _currentAddress = "Fetching location...";
  bool _isLoading = true;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _currentAddress = "Location services are disabled";
          _isLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _currentAddress = "Location permissions are denied";
            _isLoading = false;
          });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _currentAddress = "Location permissions are permanently denied";
          _isLoading = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
        _markers.add(
          Marker(
            markerId: const MarkerId('currentLocation'),
            position: LatLng(position.latitude, position.longitude),
          ),
        );
      });

      await _getAddressFromLatLng();
    } catch (e) {
      setState(() {
        _currentAddress = "Error: ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  Future<void> _getAddressFromLatLng() async {
    try {
      if (_currentPosition != null) {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          setState(() {
            _currentAddress =
                "${place.street}, ${place.locality}, ${place.administrativeArea} ${place.postalCode}, ${place.country}";
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        _currentAddress = "Address not available";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: -screenWidth * 0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.darkGreen),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Appointment overview',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: screenWidth * 0.045,
                    color: AppColors.darkGreen,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    'Appointment Address',
                    style: TextStyle(fontSize: 16, fontFamily: 'Outfit-Medium'),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.02),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
                elevation: 0,
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                          child: SizedBox(
                            height: screenHeight * 0.25,
                            child: Stack(
                              children: [
                                _isLoading || _currentPosition == null
                                    ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                    : GestureDetector(
                                      onTap: () async {
                                        if (_currentPosition != null) {
                                          await MapNavigationUtils.openGoogleMaps(
                                            _currentPosition!.latitude,
                                            _currentPosition!.longitude,
                                            label: _currentAddress,
                                          );
                                        }
                                      },
                                      child: GoogleMap(
                                        initialCameraPosition: CameraPosition(
                                          target: LatLng(
                                            _currentPosition!.latitude,
                                            _currentPosition!.longitude,
                                          ),
                                          zoom: 15,
                                        ),
                                        markers: _markers,
                                        zoomControlsEnabled: false,
                                        mapToolbarEnabled: false,
                                        myLocationButtonEnabled: false,
                                        onMapCreated: (
                                          GoogleMapController controller,
                                        ) {
                                          _mapController = controller;
                                        },
                                        onTap: (LatLng position) async {
                                          // Open Google Maps with the tapped coordinates
                                          await MapNavigationUtils.openGoogleMaps(
                                            position.latitude,
                                            position.longitude,
                                            label: _currentAddress,
                                          );
                                        },
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        _currentAddress,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: screenWidth * 0.045,
                    color: AppColors.darkGreen,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    'Appointment Summary',
                    style: TextStyle(fontSize: 16, fontFamily: 'Outfit-Medium'),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.02),
              Container(
                padding: EdgeInsets.all(screenWidth * 0.03),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          '1-5 Plants',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                        Text(
                          '20.00',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    const Divider(),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Subtotal',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                        Text(
                          '\$20.00',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Platform Service Fee',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                        Text(
                          '\$2.00',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    const Divider(),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Bold',
                          ),
                        ),
                        Text(
                          '\$22.00',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Bold',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'CHECK-IN',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return CheckInScreen();
                      },
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: screenWidth * 0.02),
            Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
                border: Border.all(
                  color: AppColors.darkGreen,
                  width: screenWidth * 0.002,
                ),
              ),
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return const MainScreen(initialIndex: 3);
                      },
                    ),
                  );
                },
                icon: SvgPicture.asset(
                  'assets/icons/chat.svg',
                  color: AppColors.darkGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
