import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';

class SitterAppointmentOverview extends StatefulWidget {
  final bool showAcceptRejectButtons;
  final String? parentName; // Added for better user experience
  final String? appointmentNumber; // Added for better user experience

  const SitterAppointmentOverview({
    super.key,
    this.showAcceptRejectButtons = true,
    this.parentName,
    this.appointmentNumber,
  });

  @override
  State<SitterAppointmentOverview> createState() =>
      _SitterAppointmentOverviewState();
}

class _SitterAppointmentOverviewState extends State<SitterAppointmentOverview> {
  bool _isAccepted = false;
  bool _saveChanges = false;
  bool _isEditing = false;
  bool _isLoadingLocation = true;
  GoogleMapController? mapController;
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
    mapController?.dispose();
    super.dispose();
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

  void _showEditRateDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        // Reset the controller text when dialog opens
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
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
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
                  prefixIcon: const Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Current Service: $_serviceDescription',
                style: const TextStyle(fontFamily: 'Outfit', fontSize: 14),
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
                    _saveChanges = true;
                    _isEditing = false;
                  });
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid rate greater than 0'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              child: const Text(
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

  void _handleAccept() {
    setState(() {
      _isAccepted = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Appointment accepted successfully!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => PendingAppointments()),
      );
    });
  }

  void _handleReject() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reject Appointment'),
          content: const Text(
            'Are you sure you want to reject this appointment?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to previous screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Appointment rejected'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'REJECT',
                style: TextStyle(color: Colors.white),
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
              // Notification banner when changes are saved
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
                          "Please await ${widget.parentName ?? 'Parent Name'} decision on the updated amount \$${_total.toStringAsFixed(2)} for the Appointment No. ${widget.appointmentNumber ?? '#'}. Thank you for your patience!",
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

              // Location section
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
                          _isLoadingLocation
                              ? const Center(child: CircularProgressIndicator())
                              : _currentLatLng == null
                              ? Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.03,
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'Location not available',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              )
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

              // Appointment summary section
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
                  const Spacer(),
                  if (!_isAccepted && widget.showAcceptRejectButtons)
                    IconButton(
                      icon: Image.asset(
                        'assets/images/edit.png',
                        width: screenWidth * 0.04,
                        color: AppColors.primaryButton,
                      ),
                      onPressed: () {
                        setState(() {
                          _isEditing = !_isEditing;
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
                          if (_isAccepted || _isEditing)
                            Icon(
                              _isEditing ? Icons.edit : Icons.check_circle,
                              color:
                                  _isEditing
                                      ? AppColors.primaryButton
                                      : Colors.green,
                              size: screenWidth * 0.04,
                            ),
                          if (_isAccepted || _isEditing)
                            SizedBox(width: screenWidth * 0.015),
                          Text(
                            _serviceDescription,
                            style: const TextStyle(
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
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit',
                          ),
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
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit',
                          ),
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
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$${_total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              if (widget.showAcceptRejectButtons && !_isAccepted)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _handleAccept,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'ACCEPT',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Outfit-Medium',
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _handleReject,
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
