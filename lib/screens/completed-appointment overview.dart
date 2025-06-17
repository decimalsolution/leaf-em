import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';

class CompletedAppointmentOverview extends StatefulWidget {
  final String appointmentId;
  final String userType;
  const CompletedAppointmentOverview({
    super.key,
    required this.appointmentId,
    this.userType = 'plant_parent',
  });

  @override
  State<CompletedAppointmentOverview> createState() =>
      _CompletedAppointmentOverviewState();
}

class _CompletedAppointmentOverviewState
    extends State<CompletedAppointmentOverview> {
  Map<String, dynamic>? _appointmentData;
  bool _isLoading = true;
  String? _error;
  LatLng? _currentLatLng;
  String? _currentAddress;

  @override
  void initState() {
    super.initState();
    _fetchAppointment();
  }

  Future<void> _fetchAppointment() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await AppointmentService().fetchAppointmentById(
        widget.appointmentId,
        userType: widget.userType,
      );
      if (result['success'] == true && result['data'] != null) {
        final data = result['data'];
        setState(() {
          _appointmentData = data;
          // Try to get lat/lng and address if available
          final loc = data['location'] ?? {};
          if (loc['latitude'] != null && loc['longitude'] != null) {
            _currentLatLng = LatLng(
              (loc['latitude'] as num).toDouble(),
              (loc['longitude'] as num).toDouble(),
            );
          }
          _currentAddress = loc['address'] ?? data['address'] ?? '';
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = result['message'] ?? 'Unknown error';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          titleSpacing: -screenWidth * 0.02,
          title: const Text(
            'Completed Appointment',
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
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          titleSpacing: -screenWidth * 0.02,
          title: const Text(
            'Completed Appointment',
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
        body: Center(
          child: Text(_error!, style: const TextStyle(color: Colors.red)),
        ),
      );
    }
    final data = _appointmentData;
    final summaries = data?['appointment_slot_service_summaries'] ?? [];
    final subTotal = summaries.firstWhere(
      (s) => s['type'] == 'sub_total',
      orElse: () => null,
    );
    final platformFee = summaries.firstWhere(
      (s) => s['type'] == 'platform_fee',
      orElse: () => null,
    );
    final total = summaries.firstWhere(
      (s) => s['type'] == 'total',
      orElse: () => null,
    );
    final services = summaries.where((s) => s['type'] == 'services').toList();
    final appointmentDate =
        data?['appointment_start_date'] != null
            ? DateFormat(
              'MMM d, yyyy',
            ).format(DateTime.parse(data?['appointment_start_date']))
            : '';
    final appointmentTime =
        (data?['appointment_start_date'] != null &&
                data?['appointment_end_date'] != null)
            ? "${DateFormat('h:mm a').format(DateTime.parse(data?['appointment_start_date']))} - ${DateFormat('h:mm a').format(DateTime.parse(data?['appointment_end_date']))}"
            : '';
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.02,
        title: const Text(
          'Completed Appointment',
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
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _currentLatLng ?? LatLng(33, 73),
                            zoom: 15,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId('currentLocation'),
                              position: _currentLatLng ?? LatLng(33, 73),
                            ),
                          },
                          zoomControlsEnabled: false,
                          myLocationButtonEnabled: false,
                          liteModeEnabled: true,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      _currentAddress ?? 'No Address',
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
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Date',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          Text(
                            appointmentDate,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(color: Colors.grey[300]),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Time',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          Text(
                            appointmentTime,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(color: Colors.grey[300]),
                    ...services.map<Widget>(
                      (service) => Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.green,
                            size: screenWidth * 0.03,
                          ),
                          SizedBox(width: screenWidth * 0.015),
                          Text(
                            service['label'] ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${(service['value'] * service['quantity']).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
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
                          subTotal != null
                              ? '${subTotal['value'].toStringAsFixed(2)}'
                              : '-',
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
                          platformFee != null
                              ? '${platformFee['value'].toStringAsFixed(2)}'
                              : '-',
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
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                        Text(
                          total != null
                              ? '${total['value'].toStringAsFixed(2)}'
                              : '-',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.share, color: AppColors.darkGreen),
                      label: Text(
                        'SHARE',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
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
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download, color: Colors.white),
                      label: const Text(
                        'DOWNLOAD',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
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
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.03),
            ],
          ),
        ),
      ),
    );
  }
}
