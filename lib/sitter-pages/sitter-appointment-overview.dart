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
  double _baseRate = 15.00;
  final double _serviceFeePercentage = 0.10;
  final String _serviceDescription = '1-5 Plants';
  double get _serviceFee => _baseRate * _serviceFeePercentage;
  double get _total => _baseRate + _serviceFee;

  final TextEditingController _rateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _rateController.text = _baseRate.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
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

  void _showEditRateDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        _rateController.text = _baseRate.toStringAsFixed(2);
        return AlertDialog(
          title: Text(
            'Edit Service Rate',
            style: TextStyle(
              fontFamily: 'Unbounded-Medium',
              fontSize: 18,
              color: AppColors.mediumGreen,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _rateController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'Rate (\$)',
                  hintStyle: TextStyle(
                    color: AppColors.mediumGreen,
                    fontFamily: 'Outfit',
                  ),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: AppColors.darkGreen,
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: AppColors.darkGreen,
                      width: 1,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Current Service: $_serviceDescription',
                style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'CANCEL',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                double? newRate = double.tryParse(_rateController.text);
                if (newRate != null && newRate > 0) {
                  setState(() {
                    _baseRate = newRate;
                  });
                }
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              child: Text(
                'SAVE',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
          ],
        );
      },
    );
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
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: SingleChildScrollView(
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
                          "Please await Parent Name decision on the updated amount \$${_total.toStringAsFixed(2)}. for the Appointment No. # Thank you for your patience!",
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
                                      markerId: const MarkerId(
                                        'currentLocation',
                                      ),
                                      position: _currentLatLng!,
                                    ),
                                  },
                                  onMapCreated: (
                                    GoogleMapController controller,
                                  ) {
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
                    InkWell(
                      onTap: _isEditing ? _showEditRateDialog : null,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          if (_isAccepted)
                            Icon(
                              _isEditing ? Icons.edit : Icons.arrow_forward_ios,
                              color:
                                  _isEditing
                                      ? AppColors.primaryButton
                                      : Colors.green,
                              size: screenWidth * 0.03,
                            ),
                          SizedBox(width: screenWidth * 0.015),
                          Text(
                            _serviceDescription,
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '\$${_baseRate.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                              color:
                                  _isEditing
                                      ? AppColors.primaryButton
                                      : Colors.black,
                            ),
                          ),
                          if (_isEditing)
                            Icon(
                              Icons.arrow_forward_ios,
                              color: AppColors.primaryButton,
                              size: screenWidth * 0.03,
                            ),
                        ],
                      ),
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
                          '\$${_baseRate.toStringAsFixed(2)}',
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
                          '\$${_serviceFee.toStringAsFixed(2)}',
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
                          'Total',
                          style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                        ),
                        Text(
                          '\$${_total.toStringAsFixed(2)}',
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
                                  _rateController.text = _baseRate
                                      .toStringAsFixed(2);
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
                                padding: EdgeInsets.symmetric(
                                  vertical: screenHeight * 0.015,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.03,
                                  ),
                                ),
                              ),
                              child: const Text(
                                'SAVE CHANGES',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    SizedBox(height: screenHeight * 0.01),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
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
                          padding: EdgeInsets.symmetric(vertical: 16),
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
                    SizedBox(width: screenWidth * 0.02),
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
      ),
    );
  }
}
