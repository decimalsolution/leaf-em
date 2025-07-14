import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/address.dart';
import 'filter_components.dart';

class ModernSearchSection extends StatelessWidget {
  final bool isLoadingLocation;
  final String? currentLocation;
  final bool shouldShowLocation;
  final VoidCallback onRefresh;
  final String selectedLocation;
  final ValueChanged<String?> onLocationChanged;
  final String selectedRatingFilter;
  final ValueChanged<String?> onRatingFilterChanged;
  final List<dynamic> availableServices;
  final List<String> selectedServices;
  final bool isServicesLoading;
  final ValueChanged<List<String>> onServicesChanged;
  final ValueChanged<String> onSearchChanged;
  final List<Address> userAddresses;
  final bool isAddressesLoading;
  final String? addressesError;

  const ModernSearchSection({
    super.key,
    required this.isLoadingLocation,
    required this.currentLocation,
    required this.shouldShowLocation,
    required this.onRefresh,
    required this.selectedLocation,
    required this.onLocationChanged,
    required this.selectedRatingFilter,
    required this.onRatingFilterChanged,
    required this.availableServices,
    required this.selectedServices,
    required this.isServicesLoading,
    required this.onServicesChanged,
    required this.onSearchChanged,
    required this.userAddresses,
    required this.isAddressesLoading,
    required this.addressesError,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean Search Field
            TextField(
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
              ),
              decoration: InputDecoration(
                hintText: 'Search for plant sitters...',
                hintStyle: TextStyle(
                  color: AppColors.gray.withOpacity(0.7),
                  fontSize: 16,
                  fontFamily: 'Outfit-Medium',
                ),
                filled: true,
                fillColor: AppColors.neutralBeige.withOpacity(0.3),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.mediumGreen,
                  size: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              onChanged: onSearchChanged,
            ),
            SizedBox(height: screenHeight * 0.015),

            // Enhanced Filter Row
            FilterBadgeRow(
              screenWidth: screenWidth,
              selectedLocation: selectedLocation,
              onLocationChanged: onLocationChanged,
              selectedRatingFilter: selectedRatingFilter,
              onRatingFilterChanged: onRatingFilterChanged,
              availableServices: availableServices,
              selectedServices: selectedServices,
              onServicesChanged: onServicesChanged,
              isServicesLoading: isServicesLoading,
              context: context,
              userAddresses: userAddresses,
              isAddressesLoading: isAddressesLoading,
              addressesError: addressesError,
            ),
          ],
        ),
      ),
    );
  }
}
