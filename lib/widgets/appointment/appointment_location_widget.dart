import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/map_navigation_utils.dart';

class AppointmentLocationWidget extends StatefulWidget {
  final Map<String, dynamic>? appointmentData;

  const AppointmentLocationWidget({super.key, required this.appointmentData});

  @override
  State<AppointmentLocationWidget> createState() =>
      _AppointmentLocationWidgetState();
}

class _AppointmentLocationWidgetState extends State<AppointmentLocationWidget> {
  GoogleMapController? mapController;
  LatLng? _currentLatLng;
  String? _currentAddress;
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  @override
  void dispose() {
    mapController?.dispose();
    super.dispose();
  }

  void _initializeLocation() {
    // First try to get location from appointment data
    final address = widget.appointmentData?['address'];
    bool hasLatLng =
        address != null &&
        address['coordinates'] != null &&
        address['coordinates']['lat'] != null &&
        address['coordinates']['lng'] != null;

    if (hasLatLng) {
      final latLng = LatLng(
        address['coordinates']['lat'],
        address['coordinates']['lng'],
      );
      final formattedAddress =
          (address['streetAddress'] ?? '') +
          (address['apartmentNo'] != null
              ? ' ' + address['apartmentNo'].toString()
              : '') +
          ', ' +
          (address['city'] ?? '') +
          ', ' +
          (address['state'] ?? '');

      setState(() {
        _currentLatLng = latLng;
        _currentAddress = formattedAddress;
        _isLoadingLocation = false;
      });
    } else {
      // Fallback to current location if lat/lng not present
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoadingLocation = false;
          _currentAddress = 'Location services are disabled';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoadingLocation = false;
            _currentAddress = 'Location permissions are denied';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isLoadingLocation = false;
          _currentAddress = 'Location permissions are permanently denied';
        });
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
              "${place.street ?? ''}, ${place.locality ?? ''}, ${place.administrativeArea ?? ''}";
          _isLoadingLocation = false;
        });
      } else {
        setState(() {
          _currentAddress = 'Address not found';
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
        _currentAddress = 'Error getting location: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.location_on_outlined,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Service Location',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                Container(
                  height: screenHeight * 0.18,
                  width: double.infinity,
                  child: _buildMapOrPlaceholder(),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _currentAddress ?? 'Fetching location...',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                      fontFamily: 'Outfit',
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapOrPlaceholder() {
    if (_isLoadingLocation) {
      return Container(
        color: Colors.grey[100],
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentLatLng == null) {
      return Container(
        color: Colors.grey[100],
        child: const Center(
          child: Text(
            'Location not available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () async {
        if (_currentLatLng != null) {
          await MapNavigationUtils.openGoogleMaps(
            _currentLatLng!.latitude,
            _currentLatLng!.longitude,
            label: _currentAddress,
          );
        }
      },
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
        onTap: (LatLng position) async {
          // Open Google Maps with the tapped coordinates
          await MapNavigationUtils.openGoogleMaps(
            position.latitude,
            position.longitude,
            label: _currentAddress,
          );
        },
        zoomControlsEnabled: false,
        myLocationButtonEnabled: false,
      ),
    );
  }
}
