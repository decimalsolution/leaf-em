import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/utils/string_utils.dart';

class SitterAppointmentOverview extends StatefulWidget {
  final bool showAcceptRejectButtons;
  final String? parentName; // Added for better user experience
  final String? appointmentNumber; // Added for better user experience
  final String appointmentId;

  const SitterAppointmentOverview({
    super.key,
    this.showAcceptRejectButtons = true,
    this.parentName,
    this.appointmentNumber,
    required this.appointmentId,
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
    _getCurrentLocation();
    _rateController.text = _baseRate.toStringAsFixed(2);
    _fetchAppointment();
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
        _currentAddress = 'Error getting location: ${e.toString()}';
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
        print("result: ${result['data']}");
        setState(() {
          _appointmentData = result['data'];
          // Deep copy to avoid mutating backend data
          _localServiceSummaries = List<Map<String, dynamic>>.from(
            (_appointmentData!['appointment_slot_service_summaries'] as List)
                .map((e) => Map<String, dynamic>.from(e)),
          );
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
    final result = await AppointmentService().changeAppointmentApprovalStatus(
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
          MaterialPageRoute(builder: (context) => PendingAppointments()),
        );
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to accept appointment'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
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
    }) {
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
            Text(
              "\$${price}",
              style: TextStyle(
                fontSize: larger ? screenWidth * 0.05 : screenWidth * 0.045,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontFamily: 'Outfit',
                color: color ?? Colors.black,
              ),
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
                                    '${_appointmentData?['plant_parent']?['first_name'] ?? ''} ${_appointmentData?['plant_parent']?['last_name'] ?? ''}',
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
                    if (!_isAccepted && widget.showAcceptRejectButtons)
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
                            final isEditable = _isEditing && !_isAccepted;
                            final rate = service['value'] * service['quantity'];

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
                        ),
                        _buildSummaryItem(
                          'Platform Fees',
                          (summaries.firstWhere(
                                    (s) => s['type'] == 'platform_fee',
                                    orElse: () => {'value': 0},
                                  )['value']
                                  as num)
                              .toStringAsFixed(2),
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
                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
