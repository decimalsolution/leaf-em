import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rejected-appointmnets.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-payment-method.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';

class AppointmentOverview extends StatefulWidget {
  final bool showButtonsAndText;
  final String appointmentId;

  const AppointmentOverview({
    Key? key,
    this.showButtonsAndText = true,
    required this.appointmentId,
  }) : super(key: key);

  @override
  State<AppointmentOverview> createState() => _AppointmentOverviewState();
}

class _AppointmentOverviewState extends State<AppointmentOverview> {
  bool isaccepted = false;
  late GoogleMapController mapController;
  LatLng? _currentLatLng;
  String? _currentAddress;

  Map<String, dynamic>? _appointmentData;
  bool _isLoadingAppointment = true;
  String? _appointmentError;

  @override
  void initState() {
    super.initState();
    _fetchAppointment();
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
            "${place.street}, ${place.locality}, ${place.administrativeArea}";
      });
    }
  }

  Future<void> _fetchAppointment() async {
    setState(() {
      _isLoadingAppointment = true;
      _appointmentError = null;
    });
    try {
      final result = await AppointmentService().fetchAppointmentById(
        widget.appointmentId,
        userType: 'parent',
      );
      if (result['success'] == true) {
        final data = result['data'];
        final address = data['appointment_address_id'];
        bool hasLatLng =
            address != null && address['lat'] != null && address['lng'] != null;
        LatLng? latLng;
        String? formattedAddress;
        if (hasLatLng) {
          latLng = LatLng(address['lat'], address['lng']);
          formattedAddress =
              (address['street_address'] ?? '') +
              (address['appartment_no'] != null
                  ? ' ' + address['appartment_no'].toString()
                  : '') +
              ', ' +
              (address['city'] ?? '') +
              ', ' +
              (address['state'] ?? '');
        }
        setState(() {
          _appointmentData = data;
          isaccepted =
              data['appointment_slots']['approval_status'] == 'accepted' &&
              data['appointment_slots']['status'] == 'pending';
          _currentLatLng = latLng;
          _currentAddress = formattedAddress;
          _isLoadingAppointment = false;
        });
        if (!hasLatLng) {
          // Fallback to current location if lat/lng not present
          await _getCurrentLocation();
        }
      } else {
        setState(() {
          _appointmentError = result['message'] ?? 'Unknown error';
          _isLoadingAppointment = false;
        });
      }
    } catch (e) {
      setState(() {
        _appointmentError = e.toString();
        _isLoadingAppointment = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final List<dynamic> summaries =
        _appointmentData?['appointment_slot_service_summaries'] ?? [];
    final total = summaries.firstWhere(
      (s) => s['type'] == 'total',
      orElse: () => null,
    );

    final address = _appointmentData?['appointment_address_id'];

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
      body:
          _isLoadingAppointment
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Print appointment data for demonstration
                      // if (_isLoadingAppointment) const CircularProgressIndicator(),
                      // Conditionally display buttons and text based on `showButtonsAndText`
                      // if (widget.showButtonsAndText && !isaccepted)
                      //   Container(
                      //     padding: EdgeInsets.all(screenWidth * 0.03),
                      //     decoration: BoxDecoration(
                      //       color: AppColors.lightGreen.withOpacity(0.3),
                      //       borderRadius: BorderRadius.circular(8),
                      //     ),
                      //     child: Column(
                      //       children: [
                      //         Row(
                      //           mainAxisAlignment: MainAxisAlignment.start,
                      //           crossAxisAlignment: CrossAxisAlignment.center,
                      //           children: [
                      //             Icon(
                      //               Icons.info_outline,
                      //               color: Colors.blue,
                      //               size: screenWidth * 0.05,
                      //             ),
                      //             SizedBox(width: screenWidth * 0.02),
                      //             Expanded(
                      //               child: Text(
                      //                 "Kirsten Michelle has updated your Appointment No. APT1 amount to \$20.00. Do you accept the changes?",
                      //                 style: TextStyle(
                      //                   fontFamily: 'Outfit',
                      //                   fontSize: 14,
                      //                 ),
                      //                 textAlign: TextAlign.justify,
                      //               ),
                      //             ),
                      //             SizedBox(width: screenWidth * 0.02),
                      //           ],
                      //         ),
                      //         SizedBox(height: screenHeight * 0.01),
                      //         Row(
                      //           mainAxisAlignment: MainAxisAlignment.end,
                      //           children: [
                      //             TextButton(
                      //               onPressed: () {
                      //                 setState(() {
                      //                   isaccepted = false;
                      //                 });
                      //               },
                      //               child: Text(
                      //                 "REJECT",
                      //                 style: TextStyle(
                      //                   fontFamily: 'Outfit',
                      //                   color: Colors.black,
                      //                   fontSize: 14,
                      //                 ),
                      //               ),
                      //             ),
                      //             SizedBox(width: screenWidth * 0.02),
                      //             ElevatedButton(
                      //               onPressed: () {
                      //                 setState(() {
                      //                   isaccepted = true;
                      //                 });
                      //               },
                      //               style: ElevatedButton.styleFrom(
                      //                 backgroundColor: AppColors.primaryButton,
                      //                 padding: EdgeInsets.symmetric(
                      //                   vertical: screenHeight * 0.005,
                      //                   horizontal: screenWidth * 0.03,
                      //                 ),
                      //                 shape: RoundedRectangleBorder(
                      //                   borderRadius: BorderRadius.circular(
                      //                     screenWidth * 0.03,
                      //                   ),
                      //                 ),
                      //               ),
                      //               child: Text(
                      //                 "ACCEPT",
                      //                 style: TextStyle(
                      //                   fontFamily: 'Outfit',
                      //                   color: Colors.white,
                      //                   fontSize: 14,
                      //                 ),
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // SizedBox(height: screenHeight * 0.02),
                      // Map and address display
                      Card(
                        color: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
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
                                            initialCameraPosition:
                                                CameraPosition(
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
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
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
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Appointment No: ${_appointmentData?['_id'].substring(0, 6)}',
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.035,
                                            fontFamily: 'Outfit',
                                            color: Colors.grey,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${_appointmentData?['plant_sitter']['first_name']} ${_appointmentData?['plant_sitter']['last_name']}',
                                          style: TextStyle(
                                            fontFamily: 'Outfit-Bold',
                                            fontSize: screenWidth * 0.04,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(width: screenWidth * 0.02),
                                      Flexible(
                                        child: Text(
                                          _appointmentData?['appointment_start_date'] !=
                                                  null
                                              ? "${DateFormat('MMM d, yyyy').format(DateTime.parse(_appointmentData?['appointment_start_date']))}"
                                              : '',
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.04,
                                            fontFamily: 'Outfit',
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: screenHeight * 0.02),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.access_time,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(width: screenWidth * 0.02),
                                      Flexible(
                                        child: Text(
                                          _appointmentData?['appointment_start_date'] !=
                                                      null &&
                                                  _appointmentData?['appointment_end_date'] !=
                                                      null
                                              ? "${DateFormat('h:mm a').format(DateTime.parse(_appointmentData?['appointment_start_date']))} - ${DateFormat('h:mm a').format(DateTime.parse(_appointmentData?['appointment_end_date']))}"
                                              : '',
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.04,
                                            fontFamily: 'Outfit',
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              const Text(
                                'Services',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Bold',
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount:
                                    _appointmentData?['appointment_slot_service_summaries']
                                        ?.where(
                                          (service) =>
                                              service['type'] == 'services',
                                        )
                                        .length ??
                                    0,
                                itemBuilder: (context, index) {
                                  final services =
                                      _appointmentData?['appointment_slot_service_summaries']
                                          ?.where(
                                            (service) =>
                                                service['type'] == 'services',
                                          )
                                          .toList();
                                  final service =
                                      services != null ? services[index] : null;
                                  return service == null
                                      ? SizedBox.shrink()
                                      : Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: screenHeight * 0.003,
                                        ),
                                        child: Text(
                                          StringUtils.capitalizeWords(
                                            service['label'] ?? '',
                                          ),
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.037,
                                            fontFamily: 'Outfit',
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                },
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
                              ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount:
                                    _appointmentData?['appointment_slot_service_summaries']
                                        ?.where(
                                          (service) =>
                                              service['type'] == 'services',
                                        )
                                        .length ??
                                    0,
                                itemBuilder: (context, index) {
                                  final services =
                                      _appointmentData?['appointment_slot_service_summaries']
                                          ?.where(
                                            (service) =>
                                                service['type'] == 'services',
                                          )
                                          .toList();
                                  final service =
                                      services != null ? services[index] : null;
                                  return service == null
                                      ? SizedBox.shrink()
                                      : _buildPaymentItem(
                                        StringUtils.capitalizeWords(
                                          service['label'] ?? '',
                                        ),
                                        '${service['value'] * service['quantity']}',
                                      );
                                },
                              ),
                              const Divider(),
                              _buildPaymentItem(
                                'SUB TOTAL',
                                '${_appointmentData?['appointment_slot_service_summaries'].firstWhere((service) => service['type'] == 'sub_total')['value']}',
                                isBold: true,
                              ),
                              _buildPaymentItem(
                                'Platform Fees',
                                '${_appointmentData?['appointment_slot_service_summaries'].firstWhere((service) => service['type'] == 'platform_fee')['value']}',
                              ),
                              const Divider(),
                              _buildPaymentItem(
                                'TOTAL',
                                '${_appointmentData?['appointment_slot_service_summaries'].firstWhere((service) => service['type'] == 'total')['value']}',
                                isBold: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      widget.showButtonsAndText
                          ? isaccepted
                              ? CustomButton(
                                text: 'MAKE PAYMENT',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => SelectPaymentMethod(
                                            appointmentId: widget.appointmentId,
                                            totalAmount: double.parse(
                                              total['value'].toString(),
                                            ),
                                          ),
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
    final screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                fontSize: screenWidth * 0.045,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontFamily: 'Outfit',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            // Modularize the price to always show up to 2 decimal places
            "\$${double.parse(price).toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: screenWidth * 0.045,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Outfit',
            ),
          ),
        ],
      ),
    );
  }
}
