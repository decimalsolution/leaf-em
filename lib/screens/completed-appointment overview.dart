import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/image_gallery_modal.dart';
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
  List<dynamic>? _checkoutImages;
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

      // Fetch checkout images
      final checkoutImagesResult = await AppointmentService()
          .fetchCheckoutImages(widget.appointmentId);
      print('Checkout Images Result: $checkoutImagesResult');

      if (result['success'] == true && result['data'] != null) {
        final data = result['data'];

        final address = data['appointment_address_id'];
        bool hasLatLng =
            address != null && address['lat'] != null && address['lng'] != null;
        LatLng? latLng;
        String? formattedAddress;
        if (hasLatLng) {
          latLng = LatLng(
            (address['lat'] as num).toDouble(),
            (address['lng'] as num).toDouble(),
          );
          formattedAddress =
              (address['street_address'] ?? '') +
              (address['appartment_no'] != null &&
                      address['appartment_no'].toString().isNotEmpty
                  ? ' ' + address['appartment_no'].toString()
                  : '') +
              ', ' +
              (address['city'] ?? '') +
              ', ' +
              (address['state'] ?? '');
        }
        setState(() {
          _appointmentData = data;
          _checkoutImages =
              checkoutImagesResult['success'] == true
                  ? checkoutImagesResult['data']
                  : null;
          _currentLatLng =
              latLng ??
              ((data['location'] != null &&
                      data['location']['latitude'] != null &&
                      data['location']['longitude'] != null)
                  ? LatLng(
                    (data['location']['latitude'] as num).toDouble(),
                    (data['location']['longitude'] as num).toDouble(),
                  )
                  : null);
          _currentAddress =
              formattedAddress ??
              (data['location']?['address'] ?? data['address'] ?? '');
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
                      _currentAddress != null &&
                              _currentAddress!.trim().isNotEmpty
                          ? _currentAddress!
                          : 'No Address',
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
              // Checkout Images Section
              if (_checkoutImages != null && _checkoutImages!.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.photo_library, color: AppColors.mediumGreen),
                    SizedBox(width: screenWidth * 0.02),
                    Text(
                      'Checkout Images',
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
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: screenWidth * 0.02,
                          mainAxisSpacing: screenWidth * 0.02,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: _checkoutImages!.length,
                        itemBuilder: (context, index) {
                          final image = _checkoutImages![index];
                          final imageDetails = image['image_details'];
                          final baseUrlWithoutApi = apiBaseUrl.replaceAll(
                            '/api',
                            '',
                          );
                          final imageUrl =
                              '$baseUrlWithoutApi${imageDetails['link']}';

                          return GestureDetector(
                            onTap: () {
                              showImageGallery(
                                context: context,
                                images:
                                    _checkoutImages!
                                        .cast<Map<String, dynamic>>(),
                                baseUrl: apiBaseUrl.replaceAll('/api', ''),
                                initialIndex: index,
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.02,
                                ),
                                border: Border.all(
                                  color: Colors.grey.withOpacity(0.3),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.02,
                                ),
                                child: Stack(
                                  children: [
                                    Hero(
                                      tag: 'image_$index',
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        loadingBuilder: (
                                          context,
                                          child,
                                          loadingProgress,
                                        ) {
                                          if (loadingProgress == null)
                                            return child;
                                          return Container(
                                            color: Colors.grey[100],
                                            child: Center(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    width: 30,
                                                    height: 30,
                                                    child: CircularProgressIndicator(
                                                      value:
                                                          loadingProgress
                                                                      .expectedTotalBytes !=
                                                                  null
                                                              ? loadingProgress
                                                                      .cumulativeBytesLoaded /
                                                                  loadingProgress
                                                                      .expectedTotalBytes!
                                                              : null,
                                                      strokeWidth: 2,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  const Text(
                                                    'Loading...',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return Container(
                                            color: Colors.grey[200],
                                            child: const Center(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.error_outline,
                                                    color: Colors.grey,
                                                    size: 30,
                                                  ),
                                                  SizedBox(height: 8),
                                                  Text(
                                                    'Error',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    // Overlay with zoom icon
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.6),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.zoom_in,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
