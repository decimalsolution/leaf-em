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
    _getCurrentLocation();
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
            "${place.street}, ${place.locality}, ${place.administrativeArea}";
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
        print('result: ${result['data']}');
        print(
          'appointment_slot_service_summaries: ${result['data']['appointment_slot_service_summaries']}',
        );
        setState(() {
          _appointmentData = result['data'];
          isaccepted =
              result['data']['appointment_slots']['approval_status'] ==
                  'accepted' &&
              result['data']['appointment_slots']['status'] == 'pending';
          _isLoadingAppointment = false;
        });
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        titleSpacing: 0,
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),

              child: Icon(
                Icons.arrow_back_ios_new,
                size: 18,
                color: AppColors.darkGreen,
              ),
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
        title: Text(
          'Appointment Overview',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-SemiBold',
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body:
          _isLoadingAppointment
              ? _buildLoadingState()
              : _appointmentError != null
              ? _buildErrorState()
              : RefreshIndicator(
                onRefresh: _fetchAppointment,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLocationCard(screenWidth, screenHeight),
                      SizedBox(height: screenHeight * 0.025),
                      _buildSectionHeader(
                        'Appointment Details',
                        Icons.event_note_rounded,
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      _buildAppointmentInfoCard(screenWidth, screenHeight),
                      SizedBox(height: screenHeight * 0.025),
                      _buildSectionHeader(
                        'Payment Summary',
                        Icons.receipt_long_rounded,
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      _buildPaymentSummaryCard(screenWidth, screenHeight),
                      SizedBox(height: screenHeight * 0.03),
                      if (widget.showButtonsAndText)
                        _buildActionSection(screenWidth, screenHeight, total),
                      SizedBox(height: screenHeight * 0.02),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.lightGreen.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Loading appointment details...',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _appointmentError ?? 'Unable to load appointment details',
              style: const TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit',
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchAppointment,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.lightGreen.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.mediumGreen, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-SemiBold',
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationCard(double screenWidth, double screenHeight) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: screenHeight * 0.22,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              color: Colors.grey.shade100,
            ),
            child:
                _currentLatLng == null
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.mediumGreen,
                            ),
                            strokeWidth: 3,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Loading location...',
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit',
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                    : ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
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
                            icon: BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueGreen,
                            ),
                          ),
                        },
                        onMapCreated: (GoogleMapController controller) {
                          mapController = controller;
                        },
                        zoomControlsEnabled: false,
                        myLocationButtonEnabled: false,
                        compassEnabled: false,
                        mapToolbarEnabled: false,
                      ),
                    ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: AppColors.mediumGreen,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Service Location',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Outfit-Medium',
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _currentAddress ?? 'Fetching location...',
                        style: const TextStyle(
                          fontSize: 15,
                          fontFamily: 'Outfit-Medium',
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentInfoCard(double screenWidth, double screenHeight) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sitter Info Section
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.lightGreen, AppColors.mediumGreen],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.lightGreen.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appointment #${_appointmentData?['_id'].substring(0, 6).toUpperCase()}',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_appointmentData?['plant_sitter']['first_name']} ${_appointmentData?['plant_sitter']['last_name']}',
                        style: const TextStyle(
                          fontFamily: 'Outfit-Bold',
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Plant Care Specialist',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Outfit',
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            Container(height: 1, color: Colors.grey.shade200),
            const SizedBox(height: 20),

            // Date and Time Info
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    Icons.calendar_today_rounded,
                    'Date',
                    _appointmentData?['appointment_start_date'] != null
                        ? DateFormat('MMM d, yyyy').format(
                          DateTime.parse(
                            _appointmentData?['appointment_start_date'],
                          ),
                        )
                        : 'Not set',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoItem(
                    Icons.access_time_rounded,
                    'Time',
                    _appointmentData?['appointment_start_date'] != null &&
                            _appointmentData?['appointment_end_date'] != null
                        ? "${DateFormat('h:mm a').format(DateTime.parse(_appointmentData?['appointment_start_date']))} - ${DateFormat('h:mm a').format(DateTime.parse(_appointmentData?['appointment_end_date']))}"
                        : 'Not set',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Services Section
            Row(
              children: [
                Icon(Icons.eco_rounded, color: AppColors.mediumGreen, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Services Included',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Bold',
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _buildServicesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.mediumGreen, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.mediumGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-SemiBold',
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesList() {
    final services =
        _appointmentData?['appointment_slot_service_summaries']
            ?.where((service) => service['type'] == 'services')
            .toList() ??
        [];

    if (services.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.grey, size: 20),
            SizedBox(width: 12),
            Text(
              'No services specified',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit',
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          services.map<Widget>((service) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.lightGreen.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.mediumGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      StringUtils.capitalizeWords(service['label'] ?? ''),
                      style: const TextStyle(
                        fontSize: 15,
                        fontFamily: 'Outfit-Medium',
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _buildPaymentSummaryCard(double screenWidth, double screenHeight) {
    final services =
        _appointmentData?['appointment_slot_service_summaries']
            ?.where((service) => service['type'] == 'services')
            .toList() ??
        [];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Service Items
            ...services.map(
              (service) => _buildPaymentItem(
                StringUtils.capitalizeWords(service['label'] ?? ''),
                '${service['value'] * service['quantity']}',
                isService: true,
              ),
            ),

            if (services.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(height: 1, color: Colors.grey.shade200),
              const SizedBox(height: 16),
            ],

            // Subtotal
            _buildPaymentItem(
              'Subtotal',
              '${_appointmentData?['appointment_slot_service_summaries'].firstWhere((service) => service['type'] == 'sub_total')['value']}',
              isBold: true,
            ),

            // Platform Fee
            _buildPaymentItem(
              'Platform Fee',
              '${_appointmentData?['appointment_slot_service_summaries'].firstWhere((service) => service['type'] == 'platform_fee')['value']}',
            ),

            const SizedBox(height: 16),
            Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.lightGreen.withOpacity(0.5),
                    AppColors.mediumGreen.withOpacity(0.5),
                  ],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(height: 16),

            // Total
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.lightGreen.withOpacity(0.1),
                    AppColors.mediumGreen.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.mediumGreen.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: _buildPaymentItem(
                'Total Amount',
                '${_appointmentData?['appointment_slot_service_summaries'].firstWhere((service) => service['type'] == 'total')['value']}',
                isBold: true,
                isTotal: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentItem(
    String title,
    String price, {
    bool isBold = false,
    bool isService = false,
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (isService) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.mediumGreen,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTotal ? 16 : 15,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
                fontFamily: isBold ? 'Outfit-SemiBold' : 'Outfit-Medium',
                color: isTotal ? AppColors.darkGreen : Colors.black87,
              ),
            ),
          ),
          Text(
            "\$${double.parse(price).toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: isTotal ? 18 : 15,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              fontFamily: isBold ? 'Outfit-Bold' : 'Outfit-SemiBold',
              color: isTotal ? AppColors.darkGreen : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSection(
    double screenWidth,
    double screenHeight,
    dynamic total,
  ) {
    if (isaccepted) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryButton, AppColors.mediumGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryButton.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => SelectPaymentMethod(
                        appointmentId: widget.appointmentId,
                        totalAmount: double.parse(total['value'].toString()),
                      ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.payment_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'PROCEED TO PAYMENT',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Bold',
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amber.shade200, width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.schedule_rounded,
                color: Colors.amber.shade700,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Awaiting Confirmation',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Bold',
                      color: Colors.amber.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Waiting for your sitter to accept the appointment request. You'll be able to make payment once they confirm.",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit',
                      color: Colors.amber.shade700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }
}
