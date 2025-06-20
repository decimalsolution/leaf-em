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
  final bool showAcceptRejectButtons;
  final String? parentName; // Added for better user experience
  final String? appointmentNumber; // Added for better user experience
  final String appointmentId;
  final String userType;

  const SitterAppointmentOverview({
    super.key,
    this.showAcceptRejectButtons = true,
    this.parentName,
    this.appointmentNumber,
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
  final String _serviceDescription = '1-5 Plants';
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
        final address = data['appointment_address_id'];
        bool hasLatLng =
            address != null && address['lat'] != null && address['lng'] != null;
        LatLng? latLng;
        String? formattedAddress;
        if (hasLatLng) {
          latLng = LatLng(address['lat'], address['lng']);
          formattedAddress =
              (address['street_address']?.toString() ?? '') +
              (address['appartment_no']?.toString() != null
                  ? ' ' + address['appartment_no'].toString()
                  : '') +
              ', ' +
              (address['city']?.toString() ?? '') +
              ', ' +
              (address['state']?.toString() ?? '');
        }
        setState(() {
          _appointmentData = data;
          _localServiceSummaries = List<Map<String, dynamic>>.from(
            (data['appointment_slot_service_summaries'] as List).map(
              (e) => Map<String, dynamic>.from(e),
            ),
          );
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
        print('Parsed negotiations: $_negotiations');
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
              _appointmentData?['appointment_slot_service_summaries']
                  as List? ??
              [])
          .where((s) => s['type'] == 'services');

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = _getNegotiatedPrice(serviceId);
        final quantity = service['quantity'] ?? 1;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += (service['value'] as num).toDouble() * quantity;
        }
      }

      return (negotiatedSubTotal - currentValue).abs() > 0.01;
    } else if (type == 'platform_fee') {
      // Platform fee is calculated as percentage of subtotal
      double negotiatedSubTotal = 0.0;
      final services = (_localServiceSummaries ??
              _appointmentData?['appointment_slot_service_summaries']
                  as List? ??
              [])
          .where((s) => s['type'] == 'services');

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = _getNegotiatedPrice(serviceId);
        final quantity = service['quantity'] ?? 1;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += (service['value'] as num).toDouble() * quantity;
        }
      }

      final negotiatedPlatformFee = negotiatedSubTotal * _serviceFeePercentage;
      return (negotiatedPlatformFee - currentValue).abs() > 0.01;
    } else if (type == 'total') {
      // Total is subtotal + platform fee
      double negotiatedSubTotal = 0.0;
      final services = (_localServiceSummaries ??
              _appointmentData?['appointment_slot_service_summaries']
                  as List? ??
              [])
          .where((s) => s['type'] == 'services');

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = _getNegotiatedPrice(serviceId);
        final quantity = service['quantity'] ?? 1;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += (service['value'] as num).toDouble() * quantity;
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
              _appointmentData?['appointment_slot_service_summaries']
                  as List? ??
              [])
          .where((s) => s['type'] == 'services');

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = _getNegotiatedPrice(serviceId);
        final quantity = service['quantity'] ?? 1;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += (service['value'] as num).toDouble() * quantity;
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
    double subtotal = _localServiceSummaries!
        .where((s) => s['type'] == 'services')
        .fold(0.0, (sum, s) => sum + (s['value'] as num).toDouble());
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
    _serviceControllers[serviceId]!.text = (service['value'] as num)
        .toStringAsFixed(2);
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            String? errorText;
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.04),
              ),
              backgroundColor: AppColors.cream,
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.07),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Icon(
                        Icons.edit,
                        color: AppColors.primaryButton,
                        size: screenWidth * 0.12,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Center(
                      child: Text(
                        'Edit ${StringUtils.capitalizeWords(service['label'] ?? service['type'])} Rate',
                        style: TextStyle(
                          fontFamily: 'Unbounded-Bold',
                          fontSize: screenWidth * 0.05,
                          color: AppColors.mediumGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Center(
                      child: Text(
                        'Set a new rate for this service',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: screenWidth * 0.035,
                          color: AppColors.gray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.025),
                    TextField(
                      controller: _serviceControllers[serviceId],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontFamily: 'Outfit',
                        color: AppColors.darkGreen,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Rate',
                        labelStyle: TextStyle(
                          color: AppColors.mediumGreen,
                          fontFamily: 'Outfit',
                        ),
                        hintText: 'Enter rate',
                        hintStyle: TextStyle(
                          color: AppColors.gray,
                          fontFamily: 'Outfit',
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.darkGreen,
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.primaryButton,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: AppColors.cream,
                        prefixIcon: const Icon(
                          Icons.attach_money,
                          color: Colors.grey,
                        ),
                        suffixText: 'USD',
                        errorText: errorText,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),
                      ),
                      onChanged: (_) {
                        setDialogState(() {
                          errorText = null;
                        });
                      },
                    ),
                    SizedBox(
                      height: errorText == null ? screenHeight * 0.025 : 0,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.darkGreen),
                              padding: EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'CANCEL',
                              style: TextStyle(
                                color: AppColors.darkGreen,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.03),
                        Expanded(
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
                                              (s['label'] ?? s['type']) ==
                                                  serviceId,
                                        );
                                    if (idx >= 0) {
                                      _localServiceSummaries![idx]['value'] =
                                          newRate;
                                    }
                                    _recalculateSummary();
                                  }
                                  _saveChanges = true;
                                  // _isEditing = false;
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
                              padding: EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'SAVE',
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
                  ],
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
      if (widget.userType == 'plant_parent') {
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
        final originalSummaries =
            _appointmentData?['appointment_slot_service_summaries'] as List?;
        final localSummaries = _localServiceSummaries;
        final eq = const DeepCollectionEquality().equals;
        bool changed = false;
        if (originalSummaries != null && localSummaries != null) {
          changed = !eq(originalSummaries, localSummaries);
        }

        if (changed) {
          // Send negotiate price call
          print("Local Summaries: $localSummaries");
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
    if (_appointmentData != null &&
        _appointmentData!['appointment_slot_service_summaries'] != null) {
      final services =
          (_appointmentData!['appointment_slot_service_summaries'] as List)
              .where((service) => service['type'] == 'services')
              .toList();
      if (services.isNotEmpty) {
        setState(() {
          _baseRate = (services[0]['value'] as num).toDouble();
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    if (_isLoadingAppointment) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_appointmentError != null) {
      return Scaffold(
        body: Center(child: Text('Error: \\${_appointmentError}')),
      );
    }

    // Use local summaries if available and in edit mode or after save
    final summaries =
        (_localServiceSummaries != null && (_isEditing || _saveChanges))
            ? _localServiceSummaries!
            : (_appointmentData?['appointment_slot_service_summaries']
                    as List? ??
                []);

    Widget _buildSummaryItem(
      String title,
      String price, {
      bool isBold = false,
      bool larger = false,
      Color? color,
      String? summaryType,
    }) {
      final currentValue = double.tryParse(price) ?? 0.0;
      final hasChanged =
          summaryType != null
              ? _hasSummaryItemChanged(summaryType, currentValue)
              : false;
      final negotiatedValue =
          summaryType != null ? _getNegotiatedSummaryValue(summaryType) : null;

      return Padding(
        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: larger ? screenWidth * 0.05 : screenWidth * 0.045,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  fontFamily: 'Outfit',
                  color: color ?? Colors.black,
                ),
                maxLines: 1,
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
                      fontSize:
                          larger ? screenWidth * 0.04 : screenWidth * 0.035,
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                      fontFamily: 'Outfit',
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
                      fontSize:
                          larger ? screenWidth * 0.05 : screenWidth * 0.045,
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                      fontFamily: 'Outfit',
                      color: Colors.green,
                    ),
                  ),
                ] else
                  // Show regular price if no negotiation
                  Text(
                    "\$${price}",
                    style: TextStyle(
                      fontSize:
                          larger ? screenWidth * 0.05 : screenWidth * 0.045,
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                      fontFamily: 'Outfit',
                      color: color ?? Colors.black,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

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
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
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

                // Location section (now in a Card)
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
                        Container(
                          height: screenHeight * 0.2,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                          ),
                          child:
                              _isLoadingLocation
                                  ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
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
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Appointment No: ${_appointmentData?['_id']?.substring(0, 6) ?? ''}',
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.035,
                                      fontFamily: 'Outfit',
                                      color: Colors.grey,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    widget.userType == 'plant_parent'
                                        ? '${_appointmentData?['plant_sitter']?['first_name'] ?? ''} ${_appointmentData?['plant_sitter']?['last_name'] ?? ''}'
                                        : '${_appointmentData?['plant_parent']?['first_name'] ?? ''} ${_appointmentData?['plant_parent']?['last_name'] ?? ''}',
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
                        Row(
                          children: [
                            Icon(Icons.calendar_today, color: Colors.grey),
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
                            Icon(Icons.access_time, color: Colors.grey),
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
                        // --- Services Section ---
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
                              summaries
                                  .where(
                                    (service) => service['type'] == 'services',
                                  )
                                  .length,
                          itemBuilder: (context, index) {
                            final services =
                                summaries
                                    .where(
                                      (service) =>
                                          service['type'] == 'services',
                                    )
                                    .toList();
                            final service = services[index];
                            return Padding(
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

                // Appointment summary section
                Row(
                  children: [
                    Icon(
                      Icons.payment_outlined,
                      color: AppColors.mediumGreen,
                      size: screenWidth * 0.06,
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
                    if (!_isAccepted &&
                        widget.showAcceptRejectButtons &&
                        widget.userType == 'plant_sitter')
                      IconButton(
                        icon:
                            _isEditing
                                ? Icon(
                                  Icons.check_circle,
                                  color: AppColors.primaryButton,
                                )
                                : Image.asset(
                                  'assets/images/edit.png',
                                  width: screenWidth * 0.04,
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
                              summaries
                                  .where(
                                    (service) => service['type'] == 'services',
                                  )
                                  .length,
                          itemBuilder: (context, index) {
                            final services =
                                summaries
                                    .where(
                                      (service) =>
                                          service['type'] == 'services',
                                    )
                                    .toList();
                            final service = services[index];
                            final isEditable =
                                _isEditing &&
                                !_isAccepted &&
                                widget.userType == 'plant_sitter';
                            final rate = service['value'] * service['quantity'];
                            final serviceId = service['_id'] ?? service['id'];
                            final hasPriceChanged = _hasPriceChanged(service);
                            final negotiatedPrice = _getNegotiatedPrice(
                              serviceId,
                            );

                            print("service: $service");

                            final quantity = service['quantity'];
                            return InkWell(
                              onTap:
                                  isEditable
                                      ? () => _showEditServiceDialog(service)
                                      : null,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: screenHeight * 0.003,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        if (isEditable)
                                          Icon(
                                            Icons.edit,
                                            color: AppColors.primaryButton,
                                            size: screenWidth * 0.045,
                                          ),
                                        SizedBox(
                                          width:
                                              isEditable
                                                  ? screenWidth * 0.015
                                                  : 0,
                                        ),
                                        Text(
                                          quantity > 1
                                              ? "${StringUtils.capitalizeWords(service['label'] ?? '')} ($quantity)"
                                              : StringUtils.capitalizeWords(
                                                service['label'] ?? '',
                                              ),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'Outfit',
                                            color:
                                                isEditable
                                                    ? AppColors.primaryButton
                                                    : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        if (hasPriceChanged &&
                                            negotiatedPrice != null) ...[
                                          // Show old price crossed out
                                          Text(
                                            "\$${(rate is num ? rate.toStringAsFixed(2) : rate.toString())}",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontFamily: 'Outfit',
                                              color: Colors.grey,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              decorationColor: Colors.red,
                                              decorationThickness: 2,
                                            ),
                                          ),
                                          // Show new negotiated price
                                          Text(
                                            "\$${(negotiatedPrice * quantity).toStringAsFixed(2)}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontFamily: 'Outfit',
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ] else
                                          // Show regular price if no negotiation
                                          Text(
                                            "\$${(rate is num ? rate.toStringAsFixed(2) : rate.toString())}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontFamily: 'Outfit',
                                              color:
                                                  isEditable
                                                      ? AppColors.primaryButton
                                                      : Colors.black,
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
                        const Divider(),
                        _buildSummaryItem(
                          'SUB TOTAL',
                          (summaries.firstWhere(
                                    (s) => s['type'] == 'sub_total',
                                    orElse: () => {'value': 0},
                                  )['value']
                                  as num)
                              .toStringAsFixed(2),
                          isBold: true,
                          summaryType: 'sub_total',
                        ),
                        _buildSummaryItem(
                          'Platform Fees',
                          (summaries.firstWhere(
                                    (s) => s['type'] == 'platform_fee',
                                    orElse: () => {'value': 0},
                                  )['value']
                                  as num)
                              .toStringAsFixed(2),
                          summaryType: 'platform_fee',
                        ),
                        const Divider(),
                        _buildSummaryItem(
                          'TOTAL',
                          (summaries.firstWhere(
                                    (s) => s['type'] == 'total',
                                    orElse: () => {'value': 0},
                                  )['value']
                                  as num)
                              .toStringAsFixed(2),
                          isBold: true,
                          larger: true,
                          color: AppColors.mediumGreen,
                          summaryType: 'total',
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                if (widget.showAcceptRejectButtons && !_isAccepted)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isAcceptLoading ? null : _handleAccept,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryButton,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child:
                              _isAcceptLoading
                                  ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                  : const Text(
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
                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
