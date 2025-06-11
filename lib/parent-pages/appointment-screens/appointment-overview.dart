import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rejected-appointmnets.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-payment-method.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class AppointmentOverview extends StatefulWidget {
  final bool showButtons;
  final bool showText;
  final bool hasChanges;
  final bool isAccepted;

  const AppointmentOverview({
    super.key,
    this.showButtons = true,
    this.showText = true,
    this.hasChanges = false,
    this.isAccepted = false,
  });

  @override
  State<AppointmentOverview> createState() => _AppointmentOverviewState();
}

class _AppointmentOverviewState extends State<AppointmentOverview> {
  bool isaccepted = false;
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.03,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Appointment Overview',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Conditionally display buttons and text based on showText and showButtons
              if (widget.showText && !widget.isAccepted)
                Container(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppColors.darkGreen,
                            size: screenWidth * 0.05,
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: Text(
                              "Kirsten Michelle has updated your Appointment No. APT1 amount to \$20.00. Do you accept the changes?",
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.justify,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text(
                                      'Confirm Rejection',
                                      style: TextStyle(
                                        fontFamily: 'Unbounded-Medium',
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                    content: Text(
                                      'Are you sure you want to reject this appointment?',
                                      style: TextStyle(fontFamily: 'Outfit'),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        child: Text(
                                          'CANCEL',
                                          style: TextStyle(
                                            fontFamily: 'Outfit',
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            isaccepted = false;
                                          });
                                          Navigator.of(context).pop();
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      RejectedAppointmnet(),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.primaryButton,
                                        ),
                                        child: Text(
                                          'REJECT',
                                          style: TextStyle(
                                            fontFamily: 'Outfit',
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            child: Text(
                              "REJECT",
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                isaccepted = true;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryButton,
                              padding: EdgeInsets.symmetric(
                                vertical: screenHeight * 0.005,
                                horizontal: screenWidth * 0.03,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.03,
                                ),
                              ),
                            ),
                            child: Text(
                              "ACCEPT",
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              // SizedBox(height: screenHeight * 0.02),
              // Map and address display
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  side: BorderSide(
                    color: AppColors.darkGreen,
                    width: screenWidth * 0.002,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: screenHeight * 0.2,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                        child:
                            _currentLatLng == null
                                ? const Center(
                                  child: CircularProgressIndicator(),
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
              ),
              SizedBox(height: screenHeight * 0.02),
              // Appointment Information Section
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    color: AppColors.mediumGreen,
                    size: screenWidth * 0.06,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    'Appointment Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Unbounded-Medium',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: screenWidth * 0.06,
                            backgroundColor: Colors.grey,
                            child: Icon(
                              Icons.person,
                              size: screenWidth * 0.07,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Appointment No: 96',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Sitter Name',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, color: Colors.grey),
                          SizedBox(width: screenWidth * 0.02),
                          Text(
                            '02/07/2025',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Icon(Icons.access_time, color: Colors.grey),
                          SizedBox(width: screenWidth * 0.02),
                          Text(
                            '12:00 AM – 11:00 PM',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const Text(
                        'Services',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const Text(
                        '6–10 Plants',
                        style: TextStyle(fontSize: 14, fontFamily: 'Outfit'),
                      ),
                      const Text(
                        'Indoor Potted',
                        style: TextStyle(fontSize: 14, fontFamily: 'Outfit'),
                      ),
                      const Text(
                        '• Dust Leaves (5 Plants)',
                        style: TextStyle(fontSize: 14, fontFamily: 'Outfit'),
                      ),
                      const Text(
                        '1–100 Sq.Ft.',
                        style: TextStyle(fontSize: 14, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                children: [
                  Icon(
                    Icons.payment_outlined,
                    color: AppColors.mediumGreen,
                    size: screenWidth * 0.06,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    'Payment Summary',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Unbounded-Medium',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.02),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    children: [
                      _buildPaymentItem('6–10 Plants', '\$15.00'),
                      _buildPaymentItem('INDOOR POTTED', '\$5.00'),
                      _buildPaymentItem('Dust Leaves (5 Plants)', '\$5.00'),
                      _buildPaymentItem('1–100 SQ.FT.', '\$10.00'),
                      _buildPaymentItem('OUTDOOR GARDEN', '\$5.00'),
                      _buildPaymentItem('Harvesting (100 Sq/FT)', '\$5.00'),
                      const Divider(),
                      _buildPaymentItem('SUB TOTAL', '\$35.50', isBold: true),
                      _buildPaymentItem('Platform Fees', '\$3.50'),
                      const Divider(),
                      _buildPaymentItem('TOTAL', '\$38.50', isBold: true),
                    ],
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              widget.showButtons
                  ? widget.isAccepted
                      ? CustomButton(
                        text: 'MAKE PAYMENT',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SelectPaymentMethod(),
                            ),
                          );
                        },
                      )
                      : Container(
                        padding: EdgeInsets.all(screenWidth * 0.05),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'assets/icons/infoBadg.png',
                              width: screenWidth * 0.04,
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            Expanded(
                              child: Text(
                                "Waiting for sitter to accept your appointment request. You'll be able to make payment once they confirm.",
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.justify,
                              ),
                            ),
                          ],
                        ),
                      )
                  : Container(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentItem(String title, String price, {bool isBold = false}) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Outfit',
            ),
          ),
          Text(
            price,
            style: TextStyle(
              fontSize: 18,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Outfit',
            ),
          ),
        ],
      ),
    );
  }
}
