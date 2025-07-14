import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/address.dart';
import 'package:leaf_em/models/address_form_data.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/widgets/address/base_address_screen.dart';

class AddAddressScreenRefactored extends StatefulWidget {
  final String? addressId;

  const AddAddressScreenRefactored({super.key, this.addressId});

  @override
  State<AddAddressScreenRefactored> createState() =>
      _AddAddressScreenRefactoredState();
}

class _AddAddressScreenRefactoredState
    extends State<AddAddressScreenRefactored> {
  bool _isLoading = false;
  AddressFormData? _initialData;

  @override
  void initState() {
    super.initState();
    if (widget.addressId != null) {
      _loadExistingAddress();
    }
  }

  Future<void> _loadExistingAddress() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final address = await AddressService().fetchAddressById(
        widget.addressId!,
      );
      setState(() {
        _initialData = AddressFormDataExtension.fromAddress(address);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorMessage('Failed to load address: ${e.toString()}');
    }
  }

  Future<void> _handleSubmit(AddressFormData formData) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final addressData = formData.toJson();

      Address newAddress;
      if (widget.addressId != null) {
        newAddress = await AddressService().updateAddress(
          widget.addressId!,
          addressData,
        );
      } else {
        newAddress = await AddressService().addAddress(addressData);
      }

      _showSuccessMessage(
        widget.addressId != null
            ? 'Address updated successfully!'
            : 'Address added successfully!',
      );

      Navigator.pop(context, {
        'name': newAddress.addressName,
        'address': newAddress.address,
        'entryInstructions': newAddress.specialInstructions,
      });
    } catch (e) {
      _showErrorMessage('Failed to save address: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorMessage(String message) {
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

  void _showSuccessMessage(String message) {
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

  PreferredSizeWidget _buildAppBar() {
    final screenWidth = MediaQuery.of(context).size.width;

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: screenWidth * -0.03,
      elevation: 0,
      backgroundColor: AppColors.darkGreen,
      leading: IconButton(
        icon: Container(
          padding: EdgeInsets.all(8),
          child: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.04,
            color: Colors.white,
          ),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        widget.addressId != null ? 'Edit Address' : 'Add New Address',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontFamily: 'Unbounded-Bold',
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(3),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && widget.addressId != null && _initialData == null) {
      return Scaffold(
        backgroundColor: AppColors.cream,
        appBar: _buildAppBar(),
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _buildAppBar(),
      body: BaseAddressScreen(
        config: AddressFormConfig.regularAddressConfig,
        initialData: _initialData,
        onSubmit: _handleSubmit,
        title: widget.addressId != null ? 'Edit Address' : 'Add New Address',
        subtitle: 'Configure your address details and location',
        submitButtonText:
            widget.addressId != null ? 'SAVE CHANGES' : 'ADD ADDRESS',
        showBackButton: true,
      ),
    );
  }
}

// Extension to convert Address to AddressFormData
extension AddressFormDataExtension on AddressFormData {
  static AddressFormData fromAddress(Address address) {
    return AddressFormData(
      addressName: address.addressName,
      fullAddress: address.address,
      street1: address.streetAddress,
      street2: '', // Not available in Address model
      city: address.city,
      state: address.state,
      zipCode: address.postalCode,
      apartmentNumber: address.appartmentNo,
      entryInstructions: address.specialInstructions,
      coordinates:
          address.lat != null && address.lng != null
              ? LatLng(address.lat!, address.lng!)
              : null,
    );
  }
}
