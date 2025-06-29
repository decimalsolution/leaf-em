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
  bool shouldShowText = false;
  bool shouldShowMakePayment = false;
  late GoogleMapController mapController;
  LatLng? _currentLatLng;
  String? _currentAddress;

  Map<String, dynamic>? _appointmentData;
  bool _isLoadingAppointment = true;
  String? _appointmentError;

  List<dynamic> _appointmentPlants = [];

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
        final data = result['data'];

        // Fetch and print plants linked to this appointment
        try {
          final plantsResult = await AppointmentService()
              .fetchAppointmentPlants(widget.appointmentId);
          if (plantsResult['success'] == true) {
            _appointmentPlants = plantsResult['data'];
          } else {
            print(
              'Failed to fetch appointment plants: '
              '${plantsResult['message']}',
            );
          }
        } catch (e) {
          print('Error fetching appointment plants: $e');
        }

        final address = data['address'];
        bool hasLatLng =
            address != null &&
            address['coordinates'] != null &&
            address['coordinates']['lat'] != null &&
            address['coordinates']['lng'] != null;
        LatLng? latLng;
        String? formattedAddress;
        if (hasLatLng) {
          latLng = LatLng(
            address['coordinates']['lat'],
            address['coordinates']['lng'],
          );
          formattedAddress =
              (address['streetAddress'] ?? '') +
              (address['apartmentNo'] != null
                  ? ' ' + address['apartmentNo'].toString()
                  : '') +
              ', ' +
              (address['city'] ?? '') +
              ', ' +
              (address['state'] ?? '');
        }
        setState(() {
          _appointmentData = data;
          shouldShowText =
              data['summary']['approvalStatus'] == 'pending' &&
              data['summary']['status'] == 'requested';
          shouldShowMakePayment =
              data['summary']['approvalStatus'] == 'accepted' &&
              data['summary']['status'] == 'requested';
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

    final List<dynamic> services = _appointmentData?['services'] ?? [];
    final List<dynamic> equipments = _appointmentData?['equipments'] ?? [];
    final List<dynamic> customEquipments =
        (_appointmentData?['customChemicalEquipment'] ??
                _appointmentData?['appointmentSlot']?['customChemicalEquipment'] ??
                [])
            as List<dynamic>;
    final totals = _appointmentData?['totals'];
    final fees = _appointmentData?['fees'];

    final address = _appointmentData?['address'];

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        titleSpacing: 0,
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: AppColors.darkGreen,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Text(
          'Appointment Overview',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black12,
      ),
      body:
          _isLoadingAppointment
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Location Section
                      _buildLocationSection(screenWidth, screenHeight),

                      SizedBox(height: screenHeight * 0.024),

                      // Appointment Information Section
                      _buildAppointmentInfoSection(screenWidth, screenHeight),

                      SizedBox(height: screenHeight * 0.024),

                      // Payment Summary Section
                      _buildPaymentSummarySection(
                        services,
                        totals,
                        fees,
                        screenWidth,
                        screenHeight,
                      ),

                      SizedBox(height: screenHeight * 0.024),

                      // Action Button Section
                      if (widget.showButtonsAndText)
                        _buildActionSection(totals, screenWidth, screenHeight),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildLocationSection(double screenWidth, double screenHeight) {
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
                  child:
                      _currentLatLng == null
                          ? Container(
                            color: Colors.grey[100],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                          : GoogleMap(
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

  Widget _buildAppointmentInfoSection(double screenWidth, double screenHeight) {
    final List<dynamic> services = _appointmentData?['services'] ?? [];
    final List<dynamic> equipments = _appointmentData?['equipments'] ?? [];
    final List<dynamic> customEquipments =
        (_appointmentData?['customChemicalEquipment'] ??
                _appointmentData?['appointmentSlot']?['customChemicalEquipment'] ??
                [])
            as List<dynamic>;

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
                Icons.calendar_month_outlined,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Appointment Details',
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
          width: double.infinity,
          padding: const EdgeInsets.all(20),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sitter Info
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.mediumGreen, AppColors.lightGreen],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_appointmentData?['plantSitter']['firstName']} ${_appointmentData?['plantSitter']['lastName']}',
                          style: const TextStyle(
                            fontFamily: 'Outfit-SemiBold',
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ID: ${_appointmentData?['id'].substring(0, 8)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Outfit',
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Date and Time
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      Icons.calendar_today_outlined,
                      'Date',
                      _appointmentData?['schedule']['startDate'] != null
                          ? DateFormat('MMM d, yyyy').format(
                            DateTime.parse(
                              _appointmentData?['schedule']['startDate'],
                            ).toLocal(),
                          )
                          : '',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInfoItem(
                      Icons.access_time_outlined,
                      'Time',
                      _appointmentData?['schedule']['startDate'] != null &&
                              _appointmentData?['schedule']['endDate'] != null
                          ? "${DateFormat('h:mm a').format(DateTime.parse(_appointmentData?['schedule']['startDate']).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(_appointmentData?['schedule']['endDate']).toLocal())}"
                          : '',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              if (_appointmentPlants.isNotEmpty) ...[
                // Selected Plants Section
                Row(
                  children: [
                    Icon(
                      Icons.eco_rounded,
                      size: 18,
                      color: AppColors.mediumGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Selected Plants',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mediumGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_appointmentPlants.length} Plant${_appointmentPlants.length != 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Outfit-SemiBold',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildPlantsSection(
                  _appointmentPlants,
                  screenWidth,
                  screenHeight,
                ),
              ],

              const SizedBox(height: 24),

              if (equipments.isNotEmpty || customEquipments.isNotEmpty) ...[
                // Equipment & Chemicals Section
                Row(
                  children: [
                    Icon(
                      Icons.build_rounded,
                      size: 18,
                      color: AppColors.mediumGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Equipment & Chemicals',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildEquipmentSection(equipments, customEquipments),
                const SizedBox(height: 24),
              ],

              // Services
              Row(
                children: [
                  Icon(
                    Icons.eco_outlined,
                    size: 18,
                    color: AppColors.mediumGreen,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Services',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-SemiBold',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildGroupedServices(services, screenWidth, screenHeight),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Outfit',
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Medium',
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSummarySection(
    List<dynamic> services,
    totals,
    fees,
    double screenWidth,
    double screenHeight,
  ) {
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
                Icons.receipt_outlined,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Payment Summary',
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
          width: double.infinity,
          padding: const EdgeInsets.all(20),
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
          child: Column(
            children: [
              _buildGroupedPaymentItems(services),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                height: 1,
                color: Colors.grey[200],
              ),
              _buildPaymentItem(
                'Subtotal',
                '${totals?['subTotal'] ?? 0}',
                isBold: true,
              ),
              const SizedBox(height: 8),
              _buildPaymentItem('Platform Fee', '${fees?['platformFee'] ?? 0}'),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                height: 1,
                color: Colors.grey[300],
              ),
              _buildPaymentItem(
                'Total',
                '${totals?['total'] ?? 0}',
                isBold: true,
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionSection(totals, double screenWidth, double screenHeight) {
    if (shouldShowMakePayment) {
      return CustomButton(
        text: 'MAKE PAYMENT',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (context) => SelectPaymentMethod(
                    appointmentId: widget.appointmentId,
                    totalAmount: double.parse(
                      (totals?['total'] ?? 0).toString(),
                    ),
                  ),
            ),
          );
        },
      );
    } else if (shouldShowText) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue[100]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.info_outline,
                color: Colors.blue[700],
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Waiting for sitter to accept your appointment request. You'll be able to make payment once they confirm.",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 14,
                  color: Colors.blue[800],
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildGroupedServices(
    List<dynamic> services,
    double screenWidth,
    double screenHeight,
  ) {
    // Group services by constantDetail
    Map<String, List<dynamic>> groupedServices = {};

    for (var service in services) {
      String groupKey = service['constantDetail']?['value'] ?? 'Other';
      if (!groupedServices.containsKey(groupKey)) {
        groupedServices[groupKey] = [];
      }
      groupedServices[groupKey]!.add(service);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          groupedServices.entries.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.key != 'Other')
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        StringUtils.capitalizeWords(entry.key),
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Outfit-SemiBold',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ),
                  ...entry.value.map((service) {
                    String getServiceDisplayText(Map<String, dynamic> service) {
                      String serviceType =
                          service['constantDetail']?['name']?.toLowerCase() ??
                          '';
                      String serviceName = StringUtils.capitalizeWords(
                        service['label'] ?? '',
                      );
                      String? unit = service['unit'];

                      // For plant and square-feet types, don't show quantity
                      if (serviceType.contains('plant') ||
                          serviceType.contains('square-feet')) {
                        if (unit != null && unit.isNotEmpty) {
                          return '$serviceName ($unit)';
                        }
                        return serviceName;
                      } else {
                        int quantity = service['quantity'] ?? 0;
                        if (unit != null && unit.isNotEmpty) {
                          return '$serviceName (Qty: $quantity $unit)';
                        }
                        return '$serviceName (Qty: $quantity)';
                      }
                    }

                    return Container(
                      padding: EdgeInsets.only(
                        left: entry.key != 'Other' ? 16 : 0,
                        bottom: 4,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              getServiceDisplayText(service),
                              style: const TextStyle(
                                fontSize: 13,
                                fontFamily: 'Outfit',
                                color: Colors.black87,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _buildGroupedPaymentItems(List<dynamic> services) {
    // Group services by constantDetail for payment
    Map<String, List<dynamic>> groupedServices = {};

    for (var service in services) {
      String groupKey = service['constantDetail']?['value'] ?? 'Other';
      if (!groupedServices.containsKey(groupKey)) {
        groupedServices[groupKey] = [];
      }
      groupedServices[groupKey]!.add(service);
    }

    List<Widget> paymentItems = [];

    String getPaymentDisplayText(
      Map<String, dynamic> service,
      bool isIndented,
    ) {
      String serviceType =
          service['constantDetail']?['name']?.toLowerCase() ?? '';
      String serviceName = StringUtils.capitalizeWords(service['label'] ?? '');
      String prefix = isIndented ? '  ' : '';
      String? unit = service['unit'];

      // For plant and square-feet types, don't show quantity
      if (serviceType.contains('plant') ||
          serviceType.contains('square-feet')) {
        if (unit != null && unit.isNotEmpty) {
          return '$prefix$serviceName ($unit)';
        }
        return '$prefix$serviceName';
      } else {
        int quantity = service['quantity'] ?? 0;
        if (unit != null && unit.isNotEmpty) {
          return '$prefix$serviceName (${quantity} $unit)';
        }
        return '$prefix$serviceName (${quantity})';
      }
    }

    groupedServices.forEach((groupKey, groupServices) {
      if (groupKey != 'Other') {
        // Show group header for all services (except Other)
        paymentItems.add(
          _buildPaymentItem(
            StringUtils.capitalizeWords(groupKey),
            '',
            isBold: true,
            isGroupHeader: true,
          ),
        );

        // Show individual services in group
        for (var service in groupServices) {
          paymentItems.add(
            _buildPaymentItem(
              getPaymentDisplayText(service, true),
              '${service['total']}',
              isIndented: true,
            ),
          );
        }
      } else {
        // Show individual services for 'Other' category
        for (var service in groupServices) {
          paymentItems.add(
            _buildPaymentItem(
              getPaymentDisplayText(service, false),
              '${service['total']}',
            ),
          );
        }
      }
    });

    return Column(children: paymentItems);
  }

  Widget _buildPaymentItem(
    String title,
    String price, {
    bool isBold = false,
    bool isGroupHeader = false,
    bool isIndented = false,
    bool isTotal = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                color:
                    isGroupHeader
                        ? AppColors.mediumGreen
                        : isTotal
                        ? AppColors.darkGreen
                        : Colors.black87,
              ),
            ),
          ),
          if (price.isNotEmpty)
            Text(
              "\$${double.parse(price).toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                color: isTotal ? AppColors.darkGreen : Colors.black87,
              ),
            ),
        ],
      ),
    );
  }

  // ------------------- Plants Section -------------------
  Widget _buildPlantsSection(
    List<dynamic> plants,
    double screenWidth,
    double screenHeight,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: plants.map((p) => _buildPlantItemRow(p)).toList(),
    );
  }

  Widget _buildPlantItemRow(dynamic appointmentPlant) {
    final plant = (appointmentPlant ?? {})['plant'] ?? {};
    final String name = plant['name'] ?? 'Unnamed Plant';
    final String location = plant['summary']?['locationLabel'] ?? '';
    final String category = plant['summary']?['categoryLabel'] ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mediumGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.black87,
                  ),
                ),
                if (location.isNotEmpty)
                  Text(
                    location,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Outfit',
                      color: AppColors.gray,
                    ),
                  ),
                if (category.isNotEmpty)
                  Text(
                    category,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Outfit',
                      color: AppColors.mediumGreen,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentSection(
    List<dynamic> equipments,
    List<dynamic> customEquipments,
  ) {
    List<Widget> items = [];

    // Standard equipment items
    for (var eq in equipments) {
      String label;
      if (eq is Map && eq.containsKey('label')) {
        label = eq['label'].toString();
      } else {
        label = eq.toString();
      }
      items.add(_buildEquipmentItemRow(label, isCustom: false));
    }

    // Custom equipment items
    if (customEquipments.isNotEmpty) {
      if (items.isNotEmpty) {
        items.add(const SizedBox(height: 4));
      }
      for (var ce in customEquipments) {
        items.add(_buildEquipmentItemRow(ce.toString(), isCustom: true));
      }
    }

    if (items.isEmpty) {
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            'No equipment/chemicals selected',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: AppColors.gray,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    return Column(children: items);
  }

  Widget _buildEquipmentItemRow(String name, {bool isCustom = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mediumGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit',
                color: Colors.black87,
              ),
            ),
          ),
          if (isCustom)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: AppColors.coral.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Custom',
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.coral,
                ),
              ),
            ),
          Text(
            'Included',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }
}
