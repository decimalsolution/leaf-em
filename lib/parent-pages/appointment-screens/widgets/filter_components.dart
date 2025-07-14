import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/address.dart';
import 'package:leaf_em/utils/string_utils.dart';

// FilterBadgeRow widget
class FilterBadgeRow extends StatelessWidget {
  final double screenWidth;
  final String selectedLocation;
  final ValueChanged<String?> onLocationChanged;
  final String selectedRatingFilter;
  final ValueChanged<String?> onRatingFilterChanged;
  final List<dynamic> availableServices;
  final List<String> selectedServices;
  final ValueChanged<List<String>> onServicesChanged;
  final bool isServicesLoading;
  final BuildContext context;
  final List<Address> userAddresses;
  final bool isAddressesLoading;
  final String? addressesError;

  const FilterBadgeRow({
    super.key,
    required this.screenWidth,
    required this.selectedLocation,
    required this.onLocationChanged,
    required this.selectedRatingFilter,
    required this.onRatingFilterChanged,
    required this.availableServices,
    required this.selectedServices,
    required this.onServicesChanged,
    required this.isServicesLoading,
    required this.context,
    required this.userAddresses,
    required this.isAddressesLoading,
    required this.addressesError,
  });

  @override
  Widget build(BuildContext context) {
    // Map selectedLocation (id) to addressName
    String locationLabel = "Location";
    if (selectedLocation != "Location") {
      final address = userAddresses.firstWhere(
        (a) => a.id == selectedLocation,
        orElse:
            () => Address(
              id: '',
              userId: '',
              addressName: '',
              isPrimary: false,
              label: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
      );
      if (address.id.isNotEmpty && address.addressName.isNotEmpty) {
        locationLabel = address.addressName;
      }
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterBadge(
            label: locationLabel,
            icon: Icons.location_on,
            onTap: () async {
              final result = await showModalBottomSheet<String>(
                context: this.context,
                builder:
                    (ctx) => LocationDropdownSheet(
                      selected: selectedLocation,
                      addresses: userAddresses,
                      isLoading: isAddressesLoading,
                      error: addressesError,
                    ),
              );
              if (result != null) onLocationChanged(result);
            },
          ),
          SizedBox(width: 8),
          FilterBadge(
            label:
                selectedServices.isEmpty
                    ? "Services"
                    : "${selectedServices.length} Service${selectedServices.length == 1 ? '' : 's'}",
            icon: Icons.miscellaneous_services,
            onTap: () async {
              final result = await showModalBottomSheet<List<String>>(
                context: this.context,
                isScrollControlled: true,
                builder:
                    (context) => ServicesBottomSheet(
                      availableServices: availableServices,
                      selectedServices: selectedServices,
                    ),
              );
              if (result != null) onServicesChanged(result);
            },
            isLoading: isServicesLoading,
          ),
          SizedBox(width: 8),
          FilterBadge(
            label: selectedRatingFilter,
            icon: Icons.star,
            onTap: () async {
              final result = await showModalBottomSheet<String>(
                context: this.context,
                builder:
                    (ctx) =>
                        RatingDropdownSheet(selected: selectedRatingFilter),
              );
              if (result != null) onRatingFilterChanged(result);
            },
          ),
        ],
      ),
    );
  }
}

class FilterBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isLoading;

  const FilterBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.darkGreen, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.darkGreen, size: 18),
            SizedBox(width: 6),
            isLoading
                ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.darkGreen,
                  ),
                )
                : Text(
                  label,
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Medium',
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            Icon(Icons.arrow_drop_down, color: AppColors.darkGreen, size: 18),
          ],
        ),
      ),
    );
  }
}

// Helper bottom sheets for dropdowns
class LocationDropdownSheet extends StatelessWidget {
  final String selected;
  final List<Address> addresses;
  final bool isLoading;
  final String? error;

  const LocationDropdownSheet({
    super.key,
    required this.selected,
    required this.addresses,
    this.isLoading = false,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      initialChildSize: 0.9,
      builder: (context, scrollController) {
        if (isLoading) {
          return Center(child: CircularProgressIndicator());
        }
        if (error != null) {
          return Center(child: Text(error!));
        }
        if (addresses.isEmpty) {
          return Center(child: Text('No saved addresses found.'));
        }
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
            shrinkWrap: true,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                'Select Location',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
              SizedBox(height: 8),
              Divider(),
              SizedBox(height: 8),
              ...addresses.map(
                (address) => Container(
                  decoration: BoxDecoration(
                    color:
                        selected == address.id
                            ? AppColors.lightGreen.withOpacity(0.15)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      address.addressName,
                      style: TextStyle(
                        fontWeight:
                            selected == address.id
                                ? FontWeight.bold
                                : FontWeight.normal,
                        color: AppColors.darkGreen,
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    subtitle:
                        address.address != null
                            ? Text(
                              address.address!,
                              style: TextStyle(
                                color: AppColors.darkGreen.withOpacity(0.7),
                                fontSize: 14,
                                fontFamily: 'Outfit',
                              ),
                            )
                            : null,
                    trailing:
                        selected == address.id
                            ? Icon(Icons.check, color: AppColors.darkGreen)
                            : null,
                    onTap: () => Navigator.of(context).pop(address.id),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class RatingDropdownSheet extends StatelessWidget {
  final String selected;

  const RatingDropdownSheet({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final ratings = ['All Ratings', '1 +', '2 +', '3 +', '4 +', '5'];
    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      initialChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
            shrinkWrap: true,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                'Select Rating',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
              SizedBox(height: 8),
              Divider(),
              SizedBox(height: 8),
              ...ratings.map(
                (r) => Container(
                  decoration: BoxDecoration(
                    color:
                        selected == r
                            ? AppColors.lightGreen.withOpacity(0.15)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      r,
                      style: TextStyle(
                        fontWeight:
                            selected == r ? FontWeight.bold : FontWeight.normal,
                        color: AppColors.darkGreen,
                        fontSize: 14,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    trailing:
                        selected == r
                            ? Icon(Icons.check, color: AppColors.darkGreen)
                            : null,
                    onTap: () => Navigator.of(context).pop(r),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Services bottom sheet for services selection
class ServicesBottomSheet extends StatefulWidget {
  final List<dynamic> availableServices;
  final List<String> selectedServices;

  const ServicesBottomSheet({
    super.key,
    required this.availableServices,
    required this.selectedServices,
  });

  @override
  State<ServicesBottomSheet> createState() => _ServicesBottomSheetState();
}

class _ServicesBottomSheetState extends State<ServicesBottomSheet> {
  late List<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List<String>.from(widget.selectedServices);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.8,
      minChildSize: 0.3,
      initialChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: EdgeInsets.only(top: 12, bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Heading
                    Text(
                      'Select Services',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: 8),
                    Divider(),
                    // Selected chips
                    if (_selected.isNotEmpty) ...[
                      SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children:
                              _selected.map((service) {
                                final serviceName =
                                    widget.availableServices.firstWhere(
                                      (s) => s["_id"] == service,
                                      orElse: () => {"name": "Unknown"},
                                    )["name"];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: Chip(
                                    label: Text(
                                      StringUtils.capitalizeWords(
                                        serviceName ?? '',
                                      ),
                                    ),
                                    backgroundColor: AppColors.lightGreen
                                        .withOpacity(0.2),
                                    labelStyle: TextStyle(
                                      color: AppColors.darkGreen,
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                    deleteIcon: Icon(Icons.close, size: 18),
                                    onDeleted: () {
                                      setState(() {
                                        _selected.remove(service);
                                      });
                                    },
                                  ),
                                );
                              }).toList(),
                        ),
                      ),
                      SizedBox(height: 8),
                      Divider(),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 8),
              // Scrollable area for checkboxes
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView(
                    controller: scrollController,
                    children: [
                      ...widget.availableServices.map(
                        (service) => Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color:
                                    _selected.contains(service["_id"])
                                        ? AppColors.lightGreen.withOpacity(0.15)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: CheckboxListTile(
                                value: _selected.contains(service["_id"]),
                                title: Text(
                                  StringUtils.capitalizeWords(
                                    service['name'] ?? '',
                                  ),
                                  style: TextStyle(
                                    fontWeight:
                                        _selected.contains(service["_id"])
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                    color: AppColors.darkGreen,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                                activeColor: AppColors.darkGreen,
                                onChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _selected.add(service["_id"]);
                                    } else {
                                      _selected.remove(service["_id"]);
                                    }
                                  });
                                },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                            ),
                            SizedBox(height: 3),
                          ],
                        ),
                      ),
                      SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              // Sticky action buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('Cancel'),
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(_selected),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.darkGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text('Save'),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
