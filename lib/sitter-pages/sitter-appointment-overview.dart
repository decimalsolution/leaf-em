import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:collection/collection.dart';

class SitterAppointmentOverview extends StatefulWidget {
  final String appointmentId;
  final String userType;

  const SitterAppointmentOverview({
    super.key,
    required this.appointmentId,
    required this.userType,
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
  bool _isAcceptLoading = false;
  bool _isRejectLoading = false;
  GoogleMapController? mapController;
  LatLng? _currentLatLng;
  String? _currentAddress;
  double _baseRate = 15.00;
  final double _serviceFeePercentage = 0.10;
  List<Map<String, dynamic>>? _negotiations;

  // Appointment data state
  Map<String, dynamic>? _appointmentData;
  List<Map<String, dynamic>>? _localServiceSummaries; // Local copy for editing
  bool _isLoadingAppointment = true;
  String? _appointmentError;

  double get _serviceFee => _baseRate * _serviceFeePercentage;
  double get _total => _baseRate + _serviceFee;

  final TextEditingController _rateController = TextEditingController();

  // Add a map to hold controllers for each service
  final Map<String, TextEditingController> _serviceControllers = {};

  List<dynamic> _appointmentPlants = [];

  @override
  void initState() {
    super.initState();
    _fetchAppointment();
    _rateController.text = _baseRate.toStringAsFixed(2);
    _fetchNegotiations();
  }

  @override
  void dispose() {
    _rateController.dispose();
    mapController?.dispose();
    // Dispose all service controllers
    for (final controller in _serviceControllers.values) {
      controller.dispose();
    }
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
        _currentAddress = 'Error getting location: \\${e.toString()}';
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
        userType: 'sitter',
      );
      if (result['success'] == true) {
        final data = result['data'];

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

        print('data: $data');
        // Fetch and store plants linked to this appointment first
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

        setState(() {
          _appointmentData = data;
          // Convert services to local format for editing
          if (data['services'] != null) {
            _localServiceSummaries = List<Map<String, dynamic>>.from(
              (data['services'] as List).map((service) {
                return {
                  '_id': service['id'],
                  'id': service['id'],
                  'type': 'services',
                  'label': service['label'],
                  'value': service['value'], // Using 'value' from API
                  'quantity': service['quantity'],
                  'total': service['total'], // Include total from API
                  'unit': service['unit'],
                };
              }),
            );
            // Add summary items
            final totals = data['totals'];
            final fees = data['fees'];
            if (totals != null) {
              _localServiceSummaries!.add({
                'type': 'sub_total',
                'value': totals['subTotal'],
              });
            }
            if (fees != null) {
              _localServiceSummaries!.add({
                'type': 'platform_fee',
                'value': fees['platformFee'],
              });
            }
            if (totals != null) {
              _localServiceSummaries!.add({
                'type': 'total',
                'value': totals['total'],
              });
            }
          }
          _isLoadingAppointment = false;
          _currentLatLng = latLng;
          _currentAddress = formattedAddress;
          _isLoadingLocation = false;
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

  Future<void> _fetchNegotiations() async {
    final result = await AppointmentService().fetchAppointmentNegotiations(
      widget.appointmentId,
    );
    if (result['success'] == true && result['data'] != null) {
      final negotiationsList = result['data'] as List<dynamic>;
      if (negotiationsList.isNotEmpty) {
        final latestNegotiation = negotiationsList.first;
        final negotiations =
            latestNegotiation['data']['apiData']['negotiate_prices']
                as List<dynamic>;
        setState(() {
          _negotiations =
              negotiations.map((e) => Map<String, dynamic>.from(e)).toList();
        });
      }
    }
  }

  // Helper function to find negotiated price for a service
  Map<String, dynamic>? _findNegotiatedPrice(String serviceId) {
    if (_negotiations == null) return null;

    for (final negotiation in _negotiations!) {
      if (negotiation['id'] == serviceId) {
        return negotiation;
      }
    }
    return null;
  }

  // Helper function to get negotiated total from negotiations data
  double? _getNegotiatedTotal() {
    if (_negotiations == null || _negotiations!.isEmpty) return null;

    // The total should be available in the negotiations response
    // Based on your data structure: negotiate_prices: [...], total: 34.1
    // We need to access the parent structure that contains the total
    return null; // Will be updated when we have access to the full negotiation data
  }

  // Helper function to check if price has changed
  bool _hasPriceChanged(Map<String, dynamic> service) {
    final negotiatedPrice = _findNegotiatedPrice(
      service['_id'] ?? service['id'],
    );
    if (negotiatedPrice == null) return false;

    final currentPrice = (service['value'] as num).toDouble();
    final newPrice = (negotiatedPrice['negotiate_price'] as num).toDouble();

    return currentPrice != newPrice;
  }

  // Helper function to check if summary item (subtotal, platform fee, total) has changed
  bool _hasSummaryItemChanged(String type, double currentValue) {
    if (_negotiations == null) return false;

    // Calculate negotiated values based on service changes
    if (type == 'sub_total') {
      double negotiatedSubTotal = 0.0;
      final services = (_localServiceSummaries ??
              _convertServicesToSummaries(
                _appointmentData?['services'] as List? ?? [],
                _appointmentData?['totals'],
                _appointmentData?['fees'],
              ))
          .where((s) => s['type'] == 'services');

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = _getNegotiatedPrice(serviceId);
        final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
        final serviceValue = (service['value'] as num?)?.toDouble() ?? 0.0;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += serviceValue * quantity;
        }
      }

      return (negotiatedSubTotal - currentValue).abs() > 0.01;
    } else if (type == 'platform_fee') {
      // Platform fee is calculated as percentage of subtotal
      double negotiatedSubTotal = 0.0;
      final services = (_localServiceSummaries ??
              _convertServicesToSummaries(
                _appointmentData?['services'] as List? ?? [],
                _appointmentData?['totals'],
                _appointmentData?['fees'],
              ))
          .where((s) => s['type'] == 'services');

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = _getNegotiatedPrice(serviceId);
        final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
        final serviceValue = (service['value'] as num?)?.toDouble() ?? 0.0;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += serviceValue * quantity;
        }
      }

      final negotiatedPlatformFee = negotiatedSubTotal * _serviceFeePercentage;
      return (negotiatedPlatformFee - currentValue).abs() > 0.01;
    } else if (type == 'total') {
      // Total is subtotal + platform fee
      double negotiatedSubTotal = 0.0;
      final services = (_localServiceSummaries ??
              _convertServicesToSummaries(
                _appointmentData?['services'] as List? ?? [],
                _appointmentData?['totals'],
                _appointmentData?['fees'],
              ))
          .where((s) => s['type'] == 'services');

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = _getNegotiatedPrice(serviceId);
        final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
        final serviceValue = (service['value'] as num?)?.toDouble() ?? 0.0;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += serviceValue * quantity;
        }
      }

      final negotiatedPlatformFee = negotiatedSubTotal * _serviceFeePercentage;
      final negotiatedTotal = negotiatedSubTotal + negotiatedPlatformFee;
      return (negotiatedTotal - currentValue).abs() > 0.01;
    }

    return false;
  }

  // Helper function to get negotiated value for summary items
  double? _getNegotiatedSummaryValue(String type) {
    if (_negotiations == null) return null;

    if (type == 'sub_total') {
      double negotiatedSubTotal = 0.0;
      final services = (_localServiceSummaries ??
              _convertServicesToSummaries(
                _appointmentData?['services'] as List? ?? [],
                _appointmentData?['totals'],
                _appointmentData?['fees'],
              ))
          .where((s) => s['type'] == 'services');

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = _getNegotiatedPrice(serviceId);
        final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
        final serviceValue = (service['value'] as num?)?.toDouble() ?? 0.0;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += serviceValue * quantity;
        }
      }

      return negotiatedSubTotal;
    } else if (type == 'platform_fee') {
      final negotiatedSubTotal = _getNegotiatedSummaryValue('sub_total');
      if (negotiatedSubTotal != null) {
        return negotiatedSubTotal * _serviceFeePercentage;
      }
    } else if (type == 'total') {
      final negotiatedSubTotal = _getNegotiatedSummaryValue('sub_total');
      final negotiatedPlatformFee = _getNegotiatedSummaryValue('platform_fee');
      if (negotiatedSubTotal != null && negotiatedPlatformFee != null) {
        return negotiatedSubTotal + negotiatedPlatformFee;
      }
    }

    return null;
  }

  // Helper function to get the negotiated price
  double? _getNegotiatedPrice(String serviceId) {
    final negotiatedPrice = _findNegotiatedPrice(serviceId);
    return negotiatedPrice != null
        ? (negotiatedPrice['negotiate_price'] as num).toDouble()
        : null;
  }

  void _recalculateSummary() {
    if (_localServiceSummaries == null) return;

    // First, update individual service totals
    for (var service in _localServiceSummaries!.where(
      (s) => s['type'] == 'services',
    )) {
      final value = (service['value'] as num?)?.toDouble() ?? 0.0;
      final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
      service['total'] = value * quantity;
    }

    // Then calculate overall totals
    double subtotal = _localServiceSummaries!
        .where((s) => s['type'] == 'services')
        .fold(0.0, (sum, s) {
          final value = (s['value'] as num?)?.toDouble() ?? 0.0;
          final quantity = (s['quantity'] as num?)?.toInt() ?? 1;
          return sum + (value * quantity);
        });
    double platformFee = subtotal * _serviceFeePercentage;
    double total = subtotal + platformFee;

    void upsert(String type, double value) {
      final idx = _localServiceSummaries!.indexWhere((s) => s['type'] == type);
      if (idx >= 0) {
        _localServiceSummaries![idx]['value'] = value;
      } else {
        _localServiceSummaries!.add({'type': type, 'value': value});
      }
    }

    upsert('sub_total', subtotal);
    upsert('platform_fee', platformFee);
    upsert('total', total);
  }

  void _showEditServiceDialog(Map<String, dynamic> service) {
    final String serviceId = service['label'] ?? service['type'];
    if (!_serviceControllers.containsKey(serviceId)) {
      _serviceControllers[serviceId] = TextEditingController();
    }
    _serviceControllers[serviceId]!.text =
        ((service['value'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2);

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
        final availableHeight =
            screenHeight - keyboardHeight - 40; // 40 for padding

        return StatefulBuilder(
          builder: (context, setDialogState) {
            String? errorText;
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.all(20),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: screenWidth * 0.9,
                  maxHeight: availableHeight,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header with gradient background
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primaryButton,
                              AppColors.primaryButton.withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                        padding: EdgeInsets.all(24),
                        child: Column(
                          children: [
                            // Animated edit icon
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.edit_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            SizedBox(height: 16),
                            // Title
                            Text(
                              'Edit Service Rate',
                              style: TextStyle(
                                fontFamily: 'Unbounded-Bold',
                                fontSize: 20,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 6),
                            // Service name
                            Text(
                              StringUtils.capitalizeWords(
                                service['label'] ?? service['type'],
                              ),
                              style: TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                                color: Colors.white.withOpacity(0.9),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      // Content section
                      Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Original rate display
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.lightGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.lightGreen.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.mediumGreen,
                                    size: 20,
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Builder(
                                      builder: (context) {
                                        // Find the original service data
                                        final originalServices =
                                            _appointmentData?['services']
                                                as List? ??
                                            [];
                                        final serviceId =
                                            service['_id'] ?? service['id'];
                                        final originalService = originalServices
                                            .firstWhere(
                                              (s) => s['id'] == serviceId,
                                              orElse: () => null,
                                            );
                                        final originalRate =
                                            originalService != null
                                                ? (originalService['value']
                                                            as num?)
                                                        ?.toDouble() ??
                                                    0.0
                                                : (service['value'] as num?)
                                                        ?.toDouble() ??
                                                    0.0;
                                        final quantity =
                                            (service['quantity'] as num?)
                                                ?.toInt() ??
                                            1;

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Original booking rate: \$${originalRate.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontFamily: 'Outfit-Medium',
                                                fontSize: 14,
                                                color: AppColors.mediumGreen,
                                              ),
                                            ),
                                            if (quantity > 1) ...[
                                              SizedBox(height: 4),
                                              Text(
                                                'Quantity: $quantity × \$${originalRate.toStringAsFixed(2)} = \$${(originalRate * quantity).toStringAsFixed(2)}',
                                                style: TextStyle(
                                                  fontFamily: 'Outfit',
                                                  fontSize: 12,
                                                  color: AppColors.mediumGreen
                                                      .withOpacity(0.8),
                                                ),
                                              ),
                                            ],
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 20),

                            // Input field
                            Text(
                              'New Rate',
                              style: TextStyle(
                                fontFamily: 'Outfit-SemiBold',
                                fontSize: 16,
                                color: AppColors.darkGreen,
                              ),
                            ),
                            SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: _serviceControllers[serviceId],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: InputDecoration(
                                  hintText: '0.00',
                                  hintStyle: TextStyle(
                                    color: Colors.grey[400],
                                    fontFamily: 'Outfit',
                                    fontSize: 18,
                                  ),
                                  prefixIcon: Container(
                                    margin: EdgeInsets.all(12),
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryButton,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.attach_money_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  suffixText: 'USD',
                                  suffixStyle: TextStyle(
                                    color: AppColors.mediumGreen,
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: Colors.grey[200]!,
                                      width: 1.5,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: Colors.grey[200]!,
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: AppColors.primaryButton,
                                      width: 2,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: Colors.red,
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: Colors.red,
                                      width: 2,
                                    ),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  errorText: errorText,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 20,
                                  ),
                                ),
                                onChanged: (value) {
                                  setDialogState(() {
                                    errorText = null;
                                  });
                                },
                              ),
                            ),

                            // Live calculation preview
                            if (((service['quantity'] as num?)?.toInt() ?? 1) >
                                1) ...[
                              SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryButton.withOpacity(
                                    0.05,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.primaryButton.withOpacity(
                                      0.2,
                                    ),
                                    width: 1,
                                  ),
                                ),
                                child: Builder(
                                  builder: (context) {
                                    final newRate =
                                        double.tryParse(
                                          _serviceControllers[serviceId]!.text,
                                        ) ??
                                        0.0;
                                    final quantity =
                                        (service['quantity'] as num?)
                                            ?.toInt() ??
                                        1;
                                    final newTotal = newRate * quantity;

                                    return Row(
                                      children: [
                                        Icon(
                                          Icons.calculate_outlined,
                                          color: AppColors.primaryButton,
                                          size: 16,
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'New total: $quantity × \$${newRate.toStringAsFixed(2)} = \$${newTotal.toStringAsFixed(2)}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Outfit-Medium',
                                              color: AppColors.primaryButton,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],

                            SizedBox(height: errorText == null ? 32 : 24),

                            // Action buttons
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      side: BorderSide(
                                        color: Colors.grey[300]!,
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: Text(
                                      'Cancel',
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Medium',
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      double? newRate = double.tryParse(
                                        _serviceControllers[serviceId]!.text,
                                      );
                                      if (newRate != null && newRate > 0) {
                                        setState(() {
                                          // Update the correct service in local state
                                          if (_localServiceSummaries != null) {
                                            final idx = _localServiceSummaries!
                                                .indexWhere(
                                                  (s) =>
                                                      s['type'] == 'services' &&
                                                      (s['label'] ??
                                                              s['type']) ==
                                                          serviceId,
                                                );
                                            if (idx >= 0) {
                                              _localServiceSummaries![idx]['value'] =
                                                  newRate;
                                            }
                                            _recalculateSummary();
                                          }
                                          _saveChanges = true;
                                        });
                                        Navigator.of(context).pop();
                                      } else {
                                        setDialogState(() {
                                          errorText =
                                              'Please enter a valid rate greater than 0';
                                        });
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryButton,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      elevation: 2,
                                      shadowColor: AppColors.primaryButton
                                          .withOpacity(0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.check_rounded, size: 20),
                                        SizedBox(width: 8),
                                        Text(
                                          'Update Rate',
                                          style: TextStyle(
                                            fontFamily: 'Outfit-Bold',
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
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
            );
          },
        );
      },
    );
  }

  Future<void> _handleAccept() async {
    setState(() {
      _isAcceptLoading = true;
    });
    try {
      if (widget.userType == 'plant_parent' &&
          _appointmentData?['summary']['status'] == 'negotiated') {
        // Plant parent accepting negotiation
        final result = await AppointmentService().acceptAppointmentNegotiation(
          widget.appointmentId,
        );
        if (result['success'] == true) {
          setState(() {
            _isAccepted = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Negotiation accepted successfully!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          Future.delayed(const Duration(milliseconds: 500), () {
            Navigator.of(context).pop(); // Go back to previous screen
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Failed to accept negotiation',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        // Plant sitter logic
        // Compare the original and local service summaries for changes
        final originalSummaries = _convertServicesToSummaries(
          _appointmentData?['services'] as List? ?? [],
          _appointmentData?['totals'],
          _appointmentData?['fees'],
        );
        final localSummaries = _localServiceSummaries;
        final eq = const DeepCollectionEquality().equals;
        bool changed = false;
        if (originalSummaries.isNotEmpty && localSummaries != null) {
          changed = !eq(originalSummaries, localSummaries);
        }

        if (changed && _appointmentData?['summary']['status'] == 'requested') {
          // Send negotiate price call
          final result = await AppointmentService().negotiateAppointmentPrice(
            widget.appointmentId,
            userType: 'sitter',
            updatedServiceSummaries: localSummaries!,
          );
          if (result['success'] == true) {
            setState(() {
              _saveChanges = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Price negotiation sent to parent!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
            Future.delayed(const Duration(milliseconds: 500), () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder:
                      (context) =>
                          PendingAppointments(userType: 'plant_sitter'),
                ),
              );
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'Failed to negotiate price'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 2),
              ),
            );
          }
          return;
        }
        // If not changed, proceed with normal accept
        final result = await AppointmentService()
            .changeAppointmentApprovalStatus(
              widget.appointmentId,
              newApprovalStatus: 'accepted',
              userType: 'sitter',
            );
        if (result['success'] == true) {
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
              MaterialPageRoute(
                builder:
                    (context) => PendingAppointments(userType: 'plant_sitter'),
              ),
            );
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Failed to accept appointment',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } finally {
      setState(() {
        _isAcceptLoading = false;
      });
    }
  }

  void _handleReject() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient background
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Main icon with animated background
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.red, Colors.red.withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.cancel_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      SizedBox(height: 16),
                      // Title
                      Text(
                        'Reject Appointment?',
                        style: TextStyle(
                          fontFamily: 'Unbounded-Bold',
                          fontSize: 24,
                          color: AppColors.darkGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      // Subtitle
                      Text(
                        'This action cannot be undone',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 16,
                          color: AppColors.mediumGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Content section
                Padding(
                  padding: EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 0,
                    bottom: 24,
                  ),
                  child: Column(
                    children: [
                      // Important notice
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.red,
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Rejecting will immediately cancel this appointment',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 14,
                                  color: Colors.red[700],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 32),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                side: BorderSide(
                                  color: AppColors.gray,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'No, Keep',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 16,
                                  color: AppColors.gray,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            flex: 1,
                            child: StatefulBuilder(
                              builder: (context, setDialogState) {
                                return ElevatedButton(
                                  onPressed:
                                      _isRejectLoading
                                          ? null
                                          : () async {
                                            setDialogState(() {
                                              _isRejectLoading = true;
                                            });
                                            try {
                                              Navigator.of(context).pop();
                                              final result =
                                                  await AppointmentService()
                                                      .cancelAppointment(
                                                        widget.appointmentId,
                                                        userType: 'sitter',
                                                      );
                                              if (result['success'] == true) {
                                                if (mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Appointment rejected',
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                      duration: Duration(
                                                        seconds: 2,
                                                      ),
                                                    ),
                                                  );
                                                  Future.delayed(
                                                    const Duration(
                                                      milliseconds: 500,
                                                    ),
                                                    () {
                                                      Navigator.of(
                                                        context,
                                                      ).pushReplacement(
                                                        MaterialPageRoute(
                                                          builder:
                                                              (
                                                                context,
                                                              ) => PendingAppointments(
                                                                userType:
                                                                    'plant_sitter',
                                                              ),
                                                        ),
                                                      );
                                                    },
                                                  );
                                                }
                                              } else {
                                                if (mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        result['message'] ??
                                                            'Failed to reject appointment',
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                      duration: const Duration(
                                                        seconds: 2,
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }
                                            } finally {
                                              setDialogState(() {
                                                _isRejectLoading = false;
                                              });
                                            }
                                          },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    elevation: 4,
                                    shadowColor: Colors.red.withOpacity(0.3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child:
                                      _isRejectLoading
                                          ? SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Colors.white,
                                                  ),
                                            ),
                                          )
                                          : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.cancel_outlined,
                                                size: 20,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'Yes, Reject',
                                                style: TextStyle(
                                                  fontFamily: 'Outfit-Bold',
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                );
                              },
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
        );
      },
    );
  }

  void _enterEditMode() {
    if (_appointmentData != null && _appointmentData!['services'] != null) {
      final services = (_appointmentData!['services'] as List);
      if (services.isNotEmpty) {
        setState(() {
          _baseRate =
              (services[0]['value'] as num)
                  .toDouble(); // Using 'value' instead of 'rate'
          _rateController.text = _baseRate.toStringAsFixed(2);
          _isEditing = true;
        });
        return;
      }
    }
    setState(() {
      _isEditing = true;
    });
  }

  List<Map<String, dynamic>> _convertServicesToSummaries(
    List<dynamic> services,
    dynamic totals,
    dynamic fees,
  ) {
    List<Map<String, dynamic>> summaries = [];

    // Add services
    for (var service in services) {
      summaries.add({
        '_id': service['id'],
        'id': service['id'],
        'type': 'services',
        'label': service['label'],
        'value': service['value'], // Using 'value' instead of 'rate'
        'quantity': service['quantity'],
        'total': service['total'], // Include total from API
        'unit': service['unit'],
      });
    }

    // Add summary items
    if (totals != null) {
      summaries.add({'type': 'sub_total', 'value': totals['subTotal']});
    }
    if (fees != null) {
      summaries.add({'type': 'platform_fee', 'value': fees['platformFee']});
    }
    if (totals != null) {
      summaries.add({'type': 'total', 'value': totals['total']});
    }

    return summaries;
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

  // Add a new helper method for building location section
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
                      _isLoadingLocation
                          ? Container(
                            color: Colors.grey[100],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                          : _currentLatLng == null
                          ? Container(
                            color: Colors.grey[100],
                            child: const Center(
                              child: Text(
                                'Location not available',
                                style: TextStyle(color: Colors.grey),
                              ),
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

  // Add a new helper method for building appointment info section
  Widget _buildAppointmentInfoSection(double screenWidth, double screenHeight) {
    final List<dynamic> services = _appointmentData?['services'] ?? [];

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
              // Notification banner when changes are saved
              if (_saveChanges)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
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
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.mediumGreen,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Please await parent's decision on the updated pricing. Thank you for your patience!",
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.mediumGreen,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Parent/Plant Parent Info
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
                          widget.userType == 'plant_parent'
                              ? '${_appointmentData?['plantSitter']['firstName']} ${_appointmentData?['plantSitter']['lastName']}'
                              : '${_appointmentData?['plantParent']['firstName']} ${_appointmentData?['plantParent']['lastName']}',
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
                    child: _buildDateInfoItem(
                      Icons.calendar_today_outlined,
                      'Date',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTimeInfoItem(
                      Icons.access_time_outlined,
                      'Time',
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
                _buildPlantsSection(_appointmentPlants),
                const SizedBox(height: 24),
              ],

              if (_shouldShowEquipment()) ...[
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
                _buildEquipmentSection(),
                const SizedBox(height: 24),
              ],

              const SizedBox(height: 24),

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
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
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
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildDateInfoItem(IconData icon, String label) {
    // Check if rescheduled schedule exists
    final hasRescheduledSchedule =
        _appointmentData?['appointmentSlot']?['rescheduledSchedule']?['startDate'] !=
            null &&
        _appointmentData?['appointmentSlot']?['rescheduledSchedule']?['endDate'] !=
            null;

    final originalStartDate = _appointmentData?['schedule']['startDate'];
    final rescheduledStartDate =
        _appointmentData?['appointmentSlot']?['rescheduledSchedule']?['startDate'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (hasRescheduledSchedule) ...[
          // Show original date crossed out
          Text(
            originalStartDate != null
                ? DateFormat(
                  'MMM d, yyyy',
                ).format(DateTime.parse(originalStartDate).toLocal())
                : '',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.red,
              decorationThickness: 2,
            ),
          ),
          const SizedBox(height: 2),
          // Show rescheduled date
          Text(
            rescheduledStartDate != null
                ? DateFormat(
                  'MMM d, yyyy',
                ).format(DateTime.parse(rescheduledStartDate).toLocal())
                : '',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.green[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ] else
          // Show original date if no reschedule
          Text(
            originalStartDate != null
                ? DateFormat(
                  'MMM d, yyyy',
                ).format(DateTime.parse(originalStartDate).toLocal())
                : '',
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.black87,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
      ],
    );
  }

  Widget _buildTimeInfoItem(IconData icon, String label) {
    // Check if rescheduled schedule exists
    final hasRescheduledSchedule =
        _appointmentData?['appointmentSlot']?['rescheduledSchedule']?['startDate'] !=
            null &&
        _appointmentData?['appointmentSlot']?['rescheduledSchedule']?['endDate'] !=
            null;

    final originalStartDate = _appointmentData?['schedule']['startDate'];
    final originalEndDate = _appointmentData?['schedule']['endDate'];
    final rescheduledStartDate =
        _appointmentData?['appointmentSlot']?['rescheduledSchedule']?['startDate'];
    final rescheduledEndDate =
        _appointmentData?['appointmentSlot']?['rescheduledSchedule']?['endDate'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (hasRescheduledSchedule) ...[
          // Show original time crossed out
          Text(
            originalStartDate != null && originalEndDate != null
                ? "${DateFormat('h:mm a').format(DateTime.parse(originalStartDate).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(originalEndDate).toLocal())}"
                : '',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.red,
              decorationThickness: 2,
            ),
          ),
          const SizedBox(height: 2),
          // Show rescheduled time
          Text(
            rescheduledStartDate != null && rescheduledEndDate != null
                ? "${DateFormat('h:mm a').format(DateTime.parse(rescheduledStartDate).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(rescheduledEndDate).toLocal())}"
                : '',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.green[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ] else
          // Show original time if no reschedule
          Text(
            originalStartDate != null && originalEndDate != null
                ? "${DateFormat('h:mm a').format(DateTime.parse(originalStartDate).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(originalEndDate).toLocal())}"
                : '',
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.black87,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
      ],
    );
  }

  // Add new payment summary section with editing capability
  Widget _buildPaymentSummarySection(
    List<Map<String, dynamic>> summaries,
    double screenWidth,
    double screenHeight,
  ) {
    final showEditIcon =
        _appointmentData?['summary'] != null &&
        _appointmentData?['summary']['status'] == 'requested' &&
        _appointmentData?['summary']['approvalStatus'] == 'pending' &&
        widget.userType == 'plant_sitter';

    // Helper text for plant_parent if price has been changed by sitter
    final showParentNegotiationHelper =
        widget.userType == 'plant_parent' &&
        _appointmentData?['summary'] != null &&
        _appointmentData?['summary']['status'] == 'negotiated' &&
        _appointmentData?['summary']['approvalStatus'] == 'pending' &&
        _negotiations != null &&
        _negotiations!.isNotEmpty;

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
            const Spacer(),
            if (showEditIcon)
              IconButton(
                icon: Icon(
                  _isEditing ? Icons.check_circle : Icons.edit,
                  color: AppColors.primaryButton,
                ),
                onPressed: () {
                  setState(() {
                    _isEditing = !_isEditing;
                  });
                  if (_isEditing) {
                    _enterEditMode();
                  }
                },
              ),
          ],
        ),

        // Helper text for plant_parent if price changed
        if (showParentNegotiationHelper) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Color(0xFFFFF3E0), // light orange
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Color(0xFFFFB300).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFFFFB300), // amber
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'The sitter has requested a price change. The updated prices are shown below. Please review and accept or decline the new pricing.',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Outfit-Medium',
                      color: Color(0xFF8D6E63),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Helpful message for editing when no changes have been made
        if (showEditIcon && !_saveChanges) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.lightGreen.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.mediumGreen,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tap the edit icon above to modify service pricing before accepting',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Outfit',
                      color: AppColors.mediumGreen,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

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
              // Services list with editing capability
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount:
                    summaries
                        .where((service) => service['type'] == 'services')
                        .length,
                itemBuilder: (context, index) {
                  final services =
                      summaries
                          .where((service) => service['type'] == 'services')
                          .toList();
                  final service = services[index];
                  final isEditable =
                      _isEditing &&
                      !_isAccepted &&
                      widget.userType == 'plant_sitter';
                  final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
                  final unit = service['unit'] ?? '';
                  final total =
                      (service['total'] as num?)?.toDouble() ??
                      ((service['value'] as num?)?.toDouble() ?? 0.0) *
                          quantity;
                  final serviceId = service['_id'] ?? service['id'];
                  final hasPriceChanged = _hasPriceChanged(service);
                  final negotiatedPrice = _getNegotiatedPrice(serviceId);

                  return InkWell(
                    onTap:
                        isEditable
                            ? () => _showEditServiceDialog(service)
                            : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                if (isEditable)
                                  Icon(
                                    Icons.edit,
                                    color: AppColors.primaryButton,
                                    size: 16,
                                  ),
                                if (isEditable) const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    quantity > 1
                                        ? "${StringUtils.capitalizeWords(service['label'] ?? '')} ($quantity${unit.isNotEmpty ? ' $unit' : ''})"
                                        : unit.isNotEmpty
                                        ? "${StringUtils.capitalizeWords(service['label'] ?? '')} ($unit)"
                                        : StringUtils.capitalizeWords(
                                          service['label'] ?? '',
                                        ),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit',
                                      color:
                                          isEditable
                                              ? AppColors.primaryButton
                                              : Colors.black87,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (hasPriceChanged &&
                                  negotiatedPrice != null) ...[
                                // Show old price crossed out
                                Text(
                                  "\$${total.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit',
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: Colors.red,
                                    decorationThickness: 2,
                                  ),
                                ),
                                // Show new negotiated price
                                Text(
                                  "\$${((negotiatedPrice) * quantity).toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Outfit',
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ] else
                                // Show regular price if no negotiation
                                Text(
                                  "\$${total.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Outfit',
                                    color:
                                        isEditable
                                            ? AppColors.primaryButton
                                            : Colors.black87,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                height: 1,
                color: Colors.grey[200],
              ),

              _buildSummaryItem(
                'Subtotal',
                (summaries.firstWhere(
                          (s) => s['type'] == 'sub_total',
                          orElse: () => {'value': 0},
                        )['value']
                        as num)
                    .toStringAsFixed(2),
                isBold: true,
                summaryType: 'sub_total',
              ),
              const SizedBox(height: 8),
              _buildSummaryItem(
                'Platform Fee',
                (summaries.firstWhere(
                          (s) => s['type'] == 'platform_fee',
                          orElse: () => {'value': 0},
                        )['value']
                        as num)
                    .toStringAsFixed(2),
                summaryType: 'platform_fee',
              ),

              Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                height: 1,
                color: Colors.grey[300],
              ),

              _buildSummaryItem(
                'Total',
                (summaries.firstWhere(
                          (s) => s['type'] == 'total',
                          orElse: () => {'value': 0},
                        )['value']
                        as num)
                    .toStringAsFixed(2),
                isBold: true,
                isTotal: true,
                summaryType: 'total',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentItem(
    String title,
    String price, {
    bool isBold = false,
    bool isTotal = false,
    String? summaryType,
  }) {
    final currentValue = double.tryParse(price) ?? 0.0;
    final hasChanged =
        summaryType != null
            ? _hasSummaryItemChanged(summaryType, currentValue)
            : false;
    final negotiatedValue =
        summaryType != null ? _getNegotiatedSummaryValue(summaryType) : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                color: isTotal ? AppColors.darkGreen : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (hasChanged && negotiatedValue != null) ...[
                // Show old price crossed out
                Text(
                  "\$${price}",
                  style: TextStyle(
                    fontSize: isTotal ? 14 : 12,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.red,
                    decorationThickness: 2,
                  ),
                ),
                // Show new negotiated price
                Text(
                  "\$${negotiatedValue.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color: Colors.green,
                  ),
                ),
              ] else
                // Show regular price if no negotiation
                Text(
                  "\$${price}",
                  style: TextStyle(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color: isTotal ? AppColors.darkGreen : Colors.black87,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Add new action section for sitter
  Widget _buildActionSection(double screenWidth, double screenHeight) {
    final isRequestedAppointment =
        _appointmentData?['summary'] != null &&
        _appointmentData?['summary']['status'] == 'requested' &&
        _appointmentData?['summary']['approvalStatus'] == 'pending' &&
        widget.userType == 'plant_sitter';

    final isRescheduledAppointment =
        _appointmentData?['summary'] != null &&
        _appointmentData?['summary']['status'] == 'rescheduled' &&
        _appointmentData?['summary']['approvalStatus'] == 'pending';

    final isRescheduledByMe =
        isRescheduledAppointment &&
        _appointmentData?['appointmentSlot']['rescheduledBy'] ==
            widget.userType;

    final isRenegotiated =
        _appointmentData?['summary'] != null &&
        _appointmentData?['summary']['status'] == 'negotiated' &&
        _appointmentData?['summary']['approvalStatus'] == 'pending' &&
        widget.userType == 'plant_parent';

    final showButtons =
        isRequestedAppointment ||
        isRescheduledAppointment ||
        isRescheduledByMe ||
        isRenegotiated;

    if (_isAccepted) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green[100]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.check_circle_outline,
                color: Colors.green[700],
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Appointment accepted! Please wait for the parent to make payment.",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 14,
                  color: Colors.green[800],
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (showButtons) {
      if (!isRescheduledByMe) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header text
              Text(
                isRenegotiated
                    ? 'Review this renegotiation request'
                    : 'Review this appointment request',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                isRenegotiated
                    ? 'Sitter has requested a price change. Please review the request and accept or reject.'
                    : 'You can accept as is or negotiate the pricing',
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Add that if rejected, the appointment will be cancelled
              if (isRenegotiated && !_isAccepted) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red[100]!),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.warning_rounded,
                          color: Colors.red[700],
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'If you reject this renegotiation request, the appointment will be cancelled.',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 14,
                            color: Colors.red[800],
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Action buttons
              Row(
                children: [
                  // Reject button
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _handleReject,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red[600],
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          side: BorderSide(color: Colors.red[300]!, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: Colors.red[600],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Reject',
                              style: TextStyle(
                                fontFamily: 'Outfit-SemiBold',
                                fontSize: 16,
                                color: Colors.red[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Accept button
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryButton,
                            AppColors.primaryButton.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryButton.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isAcceptLoading ? null : _handleAccept,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child:
                            _isAcceptLoading
                                ? SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _saveChanges
                                          ? 'Send Negotiation'
                                          : 'Accept',
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Bold',
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                      ),
                    ),
                  ),
                ],
              ),

              // Info text - only show when changes are made
              if (_saveChanges) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.lightGreen.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.mediumGreen,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Your pricing changes will be sent to the parent for approval',
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Outfit',
                            color: AppColors.mediumGreen,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      } else {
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
                  "Waiting for ${widget.userType == 'plant_sitter' ? 'parent' : 'sitter'} to accept your appointment request. You'll be able to make payment once they confirm.",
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
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget _buildSummaryItem(
    String title,
    String price, {
    bool isBold = false,
    bool larger = false,
    Color? color,
    String? summaryType,
    bool isTotal = false,
  }) {
    final currentValue = double.tryParse(price) ?? 0.0;
    final hasChanged =
        summaryType != null
            ? _hasSummaryItemChanged(summaryType, currentValue)
            : false;
    final negotiatedValue =
        summaryType != null ? _getNegotiatedSummaryValue(summaryType) : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                color: isTotal ? AppColors.darkGreen : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (hasChanged && negotiatedValue != null) ...[
                // Show old price crossed out
                Text(
                  "\$${price}",
                  style: TextStyle(
                    fontSize: isTotal ? 14 : 12,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.red,
                    decorationThickness: 2,
                  ),
                ),
                // Show new negotiated price
                Text(
                  "\$${negotiatedValue.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color: Colors.green,
                  ),
                ),
              ] else
                // Show regular price if no negotiation
                Text(
                  "\$${price}",
                  style: TextStyle(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color: isTotal ? AppColors.darkGreen : Colors.black87,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    if (_isLoadingAppointment) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_appointmentError != null) {
      return Scaffold(body: Center(child: Text('Error: $_appointmentError')));
    }

    // Use local summaries if available and in edit mode or after save
    final summaries =
        (_localServiceSummaries != null && (_isEditing || _saveChanges))
            ? _localServiceSummaries!
            : _convertServicesToSummaries(
              _appointmentData?['services'] as List? ?? [],
              _appointmentData?['totals'],
              _appointmentData?['fees'],
            );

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
      body: SafeArea(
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
              _buildPaymentSummarySection(summaries, screenWidth, screenHeight),

              SizedBox(height: screenHeight * 0.024),

              // Action Button Section
              _buildActionSection(screenWidth, screenHeight),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------- Plants Section -------------------
  Widget _buildPlantsSection(List<dynamic> plants) {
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

  // ------------------- Equipment Section -------------------
  bool _shouldShowEquipment() {
    final equipments = _appointmentData?['equipments'] ?? [];
    final customEquipments =
        (_appointmentData?['customChemicalEquipment'] ??
                _appointmentData?['appointmentSlot']?['customChemicalEquipment'] ??
                [])
            as List<dynamic>;
    return equipments.isNotEmpty || customEquipments.isNotEmpty;
  }

  Widget _buildEquipmentSection() {
    final equipments = _appointmentData?['equipments'] ?? [];
    final customEquipments =
        (_appointmentData?['customChemicalEquipment'] ??
                _appointmentData?['appointmentSlot']?['customChemicalEquipment'] ??
                [])
            as List<dynamic>;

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
