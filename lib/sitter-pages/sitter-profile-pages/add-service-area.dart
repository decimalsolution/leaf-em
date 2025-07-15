import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/widgets/address/base_address_screen.dart';
import 'package:leaf_em/services/service_area_service.dart';
import 'package:leaf_em/models/address_form_data.dart';
import 'package:leaf_em/app-colors.dart';

class AddServiceArea extends StatefulWidget {
  final String? serviceAreaId;

  const AddServiceArea({super.key, this.serviceAreaId});

  @override
  _AddServiceAreaState createState() => _AddServiceAreaState();
}

class _AddServiceAreaState extends State<AddServiceArea> {
  final ServiceAreaService _serviceAreaService = ServiceAreaService();
  bool _isLoading = false;
  AddressFormData? _initialData;
  Map<String, dynamic>? _currentServiceArea;

  @override
  void initState() {
    super.initState();
    if (widget.serviceAreaId != null) {
      _loadServiceArea(widget.serviceAreaId!);
    }
  }

  Future<void> _loadServiceArea(String id) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final area = await _serviceAreaService.getServiceAreaById(id);
      _currentServiceArea = area;

      // Safely extract and validate the data
      final String label = area['label']?.toString().trim() ?? '';
      final String address = area['address']?.toString().trim() ?? '';
      final double lat =
          (area['lat'] is String)
              ? double.tryParse(area['lat']) ?? 0.0
              : area['lat']?.toDouble() ?? 0.0;
      final double lng =
          (area['lng'] is String)
              ? double.tryParse(area['lng']) ?? 0.0
              : area['lng']?.toDouble() ?? 0.0;
      final double radius =
          (area['radius'] is String)
              ? double.tryParse(area['radius']) ?? 1.0
              : area['radius']?.toDouble() ?? 1.0;
      final String state = area['state']?.toString().trim() ?? '';
      final String city = area['city']?.toString().trim() ?? '';
      final String postalCode = area['postal_code']?.toString().trim() ?? '';
      final String streetAddress =
          area['street_address']?.toString().trim() ?? '';
      final String street2 = area['street2']?.toString().trim() ?? '';

      // Validate that required coordinates are valid
      if (lat == 0.0 && lng == 0.0) {
        throw Exception('Invalid location coordinates in service area data');
      }

      // Convert service area data to AddressFormData
      _initialData = AddressFormData(
        addressName: label,
        fullAddress: address,
        street1: streetAddress,
        street2: street2,
        city: city,
        state: state,
        zipCode: postalCode,
        coordinates: LatLng(lat, lng),
        radius: radius,
      );

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to load service area: ${e.toString()}');
    }
  }

  Future<void> _handleSubmit(AddressFormData formData) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Build the service area data for the API
      Map<String, dynamic> serviceAreaData = {
        'label': formData.addressName ?? '',
        'address': formData.fullAddress ?? '',
        'lat': formData.coordinates?.latitude ?? 0.0,
        'lng': formData.coordinates?.longitude ?? 0.0,
        'radius': formData.radius ?? 1.0,
        'state': formData.state ?? '',
        'city': formData.city ?? '',
        'postal_code': formData.zipCode ?? '',
        'street_address': formData.street1 ?? '',
        'street2': formData.street2 ?? '',
      };

      // Remove empty optional fields
      if (formData.street2?.isEmpty == true) {
        serviceAreaData.remove('street2');
      }

      if (widget.serviceAreaId != null && widget.serviceAreaId!.isNotEmpty) {
        await _serviceAreaService.updateServiceArea(
          widget.serviceAreaId!,
          serviceAreaData,
        );
      } else {
        await _serviceAreaService.createServiceArea(serviceAreaData);
      }

      setState(() {
        _isLoading = false;
      });

      _showSuccessSnackBar(
        widget.serviceAreaId != null
            ? 'Service area updated successfully!'
            : 'Service area saved successfully!',
      );

      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to save service area: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.coral,
        content: Text(
          message,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontFamily: 'Outfit-Medium',
          ),
        ),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.lightGreen,
        content: Text(
          message,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontFamily: 'Outfit-Medium',
          ),
        ),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Center(
        child: Container(
          padding: EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.mediumGreen.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.mediumGreen,
                ),
                strokeWidth: 3,
              ),
              SizedBox(height: 20),
              Text(
                'Loading service area...',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show loading state while fetching existing service area data
    if (widget.serviceAreaId != null && _isLoading && _initialData == null) {
      return _buildLoadingState();
    }

    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        elevation: 0,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.04,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Add New Service Area',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(0),
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.lightGreen.withOpacity(0.6),
                  AppColors.mediumGreen.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          BaseAddressScreen(
            config: AddressFormConfig(
              showApartmentField: false,
              showEntryInstructions: false,
              showRadiusSlider: true,
              showFullAddressSearch: false, // Disable full address editing
              addressNameLabel: 'Service Area Name',
              addressNamePlaceholder: 'Enter service area name',
              requiredFields: [
                'addressName',
                'street1',
                'city',
                'state',
                'zipCode',
              ],
            ),
            initialData: _initialData,
            onSubmit: _handleSubmit,
            title:
                widget.serviceAreaId != null
                    ? 'Edit Service Area'
                    : 'Add Service Area',
            subtitle:
                widget.serviceAreaId != null
                    ? 'Update your service location and coverage area'
                    : 'Configure your service location and coverage area',
            submitButtonText:
                widget.serviceAreaId != null
                    ? 'UPDATE SERVICE AREA'
                    : 'ADD SERVICE AREA',
            showBackButton: true,
            startWithLocationSearch:
                widget.serviceAreaId ==
                null, // Start with search for new service areas
            onBackPressed: () => Navigator.pop(context),
          ),
          // Loading overlay during submission
          if (_isLoading && _initialData != null)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mediumGreen.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.mediumGreen,
                        ),
                        strokeWidth: 3,
                      ),
                      SizedBox(height: 20),
                      Text(
                        widget.serviceAreaId != null
                            ? 'Updating service area...'
                            : 'Saving service area...',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
