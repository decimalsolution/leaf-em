import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/widgets/address/base_address_screen.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/models/address.dart';
import 'package:leaf_em/models/address_form_data.dart';
import 'package:leaf_em/app-colors.dart';

class AddAddressScreen extends StatefulWidget {
  final String? addressId;

  const AddAddressScreen({super.key, this.addressId});

  @override
  _AddAddressScreenState createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  bool _isLoading = false;
  AddressFormData? _initialData;
  Address? _currentAddress;

  @override
  void initState() {
    super.initState();
    if (widget.addressId != null) {
      _fetchAddressById(widget.addressId!);
    }
  }

  Future<void> _fetchAddressById(String addressId) async {
    try {
      setState(() {
        _isLoading = true;
      });

      final address = await AddressService().fetchAddressById(addressId);
      _currentAddress = address;

      // Convert Address to AddressFormData
      _initialData = AddressFormData(
        addressName: address.addressName,
        apartmentNumber: address.appartmentNo,
        street1: address.streetAddress,
        street2: '', // Not available in Address model
        city: address.city,
        state: address.state,
        zipCode: address.postalCode,
        entryInstructions: address.specialInstructions,
        fullAddress: address.address,
        coordinates:
            address.lat != null && address.lng != null
                ? LatLng(address.lat!, address.lng!)
                : null,
      );

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to load address: ${e.toString()}');
    }
  }

  Future<void> _handleSubmit(AddressFormData formData) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Build the address data for the API
      final addressData = {
        'address_name': formData.addressName ?? '',
        'label': formData.addressName ?? '',
        'street_address': formData.street1 ?? '',
        'street2': formData.street2 ?? '',
        'city': formData.city ?? '',
        'state': formData.state ?? '',
        'postal_code': formData.zipCode ?? '',
        'appartment_no': formData.apartmentNumber ?? '',
        'special_instructions': formData.entryInstructions ?? '',
        'address': formData.fullAddress ?? '',
        'lat': formData.coordinates?.latitude,
        'lng': formData.coordinates?.longitude,
        'is_primary': false,
        'country': 'US',
      };

      // Remove empty optional fields
      if (formData.entryInstructions == null ||
          formData.entryInstructions!.trim().isEmpty) {
        addressData.remove('special_instructions');
      }
      if (formData.apartmentNumber == null ||
          formData.apartmentNumber!.trim().isEmpty) {
        addressData.remove('appartment_no');
      }
      if (formData.street2 == null || formData.street2!.trim().isEmpty) {
        addressData.remove('street2');
      }

      Address newAddress;
      if (widget.addressId != null) {
        // Update existing address
        newAddress = await AddressService().updateAddress(
          widget.addressId!,
          addressData,
        );
      } else {
        // Add new address
        newAddress = await AddressService().addAddress(addressData);
      }

      setState(() {
        _isLoading = false;
      });

      _showSuccessSnackBar(
        widget.addressId != null
            ? 'Address updated successfully!'
            : 'Address added successfully!',
      );

      // Return to previous screen with address data
      Navigator.pop(context, {
        'name': newAddress.addressName,
        'address': newAddress.address,
        'entryInstructions': newAddress.specialInstructions,
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Failed to save address: ${e.toString()}');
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
                'Loading address...',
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
    // Show loading state while fetching existing address data
    if (widget.addressId != null && _isLoading && _initialData == null) {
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
          'Add New Address',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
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
              showApartmentField: true,
              showEntryInstructions: true,
              showRadiusSlider: false,
              showFullAddressSearch: false, // Disable full address editing
              addressNameLabel: 'Address Name',
              addressNamePlaceholder: 'Address Name (e.g. Home, Work)',
              requiredFields: [
                'addressName',
                'street1',
                'city',
                'state',
                'zipCode',
                'apartmentNumber',
              ],
            ),
            initialData: _initialData,
            onSubmit: _handleSubmit,
            title:
                widget.addressId != null ? 'Edit Address' : 'Add New Address',
            subtitle:
                widget.addressId != null
                    ? 'Update your address details and location'
                    : 'Configure your address details and location',
            submitButtonText:
                widget.addressId != null ? 'SAVE CHANGES' : 'ADD ADDRESS',
            showBackButton:
                false, // Disable BaseAddressScreen's back button since we have AppBar
            startWithLocationSearch:
                widget.addressId == null, // Start with search for new addresses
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
                        widget.addressId != null
                            ? 'Updating address...'
                            : 'Saving address...',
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
