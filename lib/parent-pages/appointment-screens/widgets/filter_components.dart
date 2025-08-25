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
            icon: Icons.location_on_outlined,
            onTap: () async {
              final result = await showModalBottomSheet<String>(
                context: this.context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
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
            icon: Icons.miscellaneous_services_outlined,
            onTap: () async {
              final result = await showModalBottomSheet<List<String>>(
                context: this.context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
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
            icon: Icons.star_border_rounded,
            onTap: () async {
              final result = await showModalBottomSheet<String>(
                context: this.context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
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
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.darkGreen.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGreen.withOpacity(0.06),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.darkGreen, size: 16),
            SizedBox(width: 6),
            isLoading
                ? SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: AppColors.darkGreen,
                  ),
                )
                : Text(
                  label,
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-SemiBold',
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            SizedBox(width: 3),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.darkGreen.withOpacity(0.7),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Location Dropdown Sheet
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
    return Container(
      margin: EdgeInsets.only(top: 120),
      child: DraggableScrollableSheet(
        expand: false,
        maxChildSize: 0.75,
        minChildSize: 0.3,
        initialChildSize: 0.5,
        builder: (context, scrollController) {
          if (isLoading) {
            return _buildSheetContainer(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: AppColors.darkGreen,
                      strokeWidth: 3,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loading locations...',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-Medium',
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (this.error != null) {
            return _buildSheetContainer(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.coral,
                      size: 48,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Error loading locations',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-SemiBold',
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      this.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Medium',
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (this.addresses.isEmpty) {
            return _buildSheetContainer(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_off_outlined,
                      color: AppColors.gray,
                      size: 48,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No saved addresses',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-SemiBold',
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Add an address to continue',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Medium',
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return _buildSheetContainer(
            child: Column(
              children: [
                // Header
                _buildSheetHeader('Select Location'),
                SizedBox(height: 16),

                // Addresses List
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    itemCount: this.addresses.length,
                    separatorBuilder: (context, index) => SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final address = this.addresses[index];
                      final isSelected = selected == address.id;

                      return AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AppColors.lightGreen.withOpacity(0.1)
                                  : AppColors.cream,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                isSelected
                                    ? AppColors.lightGreen
                                    : AppColors.darkGreen.withOpacity(0.1),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          leading: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? AppColors.lightGreen.withOpacity(0.2)
                                      : AppColors.darkGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.location_on_rounded,
                              color:
                                  isSelected
                                      ? AppColors.darkGreen
                                      : AppColors.gray,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            address.addressName,
                            style: TextStyle(
                              fontWeight:
                                  isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                              color: AppColors.darkGreen,
                              fontSize: 14,
                              fontFamily: 'Outfit-SemiBold',
                            ),
                          ),
                          subtitle:
                              address.address != null
                                  ? Text(
                                    address.address!,
                                    style: TextStyle(
                                      color: AppColors.gray,
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  )
                                  : null,
                          trailing:
                              isSelected
                                  ? Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGreen,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  )
                                  : null,
                          onTap: () => Navigator.of(context).pop(address.id),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSheetContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSheetHeader(String title) {
    return Column(
      children: [
        // Drag handle
        Container(
          width: 50,
          height: 5,
          margin: EdgeInsets.only(top: 16, bottom: 24),
          decoration: BoxDecoration(
            color: AppColors.gray.withOpacity(0.3),
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        // Title
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
              fontFamily: 'Outfit-Bold',
            ),
          ),
        ),
      ],
    );
  }
}

// Enhanced Rating Dropdown Sheet
class RatingDropdownSheet extends StatelessWidget {
  final String selected;

  const RatingDropdownSheet({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final ratings = [
      {'value': 'All Ratings', 'icon': Icons.star_border_rounded},
      {'value': '1 +', 'icon': Icons.star_rounded},
      {'value': '2 +', 'icon': Icons.star_rounded},
      {'value': '3 +', 'icon': Icons.star_rounded},
      {'value': '4 +', 'icon': Icons.star_rounded},
      {'value': '5', 'icon': Icons.star_rounded},
    ];

    return Container(
      margin: EdgeInsets.only(top: 140),
      child: DraggableScrollableSheet(
        expand: false,
        maxChildSize: 0.6,
        minChildSize: 0.25,
        initialChildSize: 0.45,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  offset: Offset(0, -8),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header
                _buildSheetHeader('Select Rating'),
                SizedBox(height: 12),

                // Ratings List
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    itemCount: ratings.length,
                    separatorBuilder: (context, index) => SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final rating = ratings[index];
                      final isSelected = selected == rating['value'];
                      final ratingValue = rating['value'] as String;

                      return AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AppColors.lightGreen.withOpacity(0.1)
                                  : AppColors.cream,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                isSelected
                                    ? AppColors.lightGreen
                                    : AppColors.darkGreen.withOpacity(0.1),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          leading: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? AppColors.lightGreen.withOpacity(0.2)
                                      : AppColors.darkGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              rating['icon'] as IconData,
                              color:
                                  ratingValue == 'All Ratings'
                                      ? AppColors.gray
                                      : Colors.amber[700],
                              size: 18,
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                ratingValue,
                                style: TextStyle(
                                  fontWeight:
                                      isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w600,
                                  color: AppColors.darkGreen,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-SemiBold',
                                ),
                              ),
                              if (ratingValue != 'All Ratings' &&
                                  ratingValue != '5') ...[
                                SizedBox(width: 8),
                                Row(
                                  children: List.generate(5, (starIndex) {
                                    return Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color:
                                          starIndex <
                                                  int.parse(
                                                    ratingValue.split(' ')[0],
                                                  )
                                              ? Colors.amber[700]
                                              : AppColors.gray.withOpacity(0.3),
                                    );
                                  }),
                                ),
                              ],
                              if (ratingValue == '5') ...[
                                SizedBox(width: 8),
                                Row(
                                  children: List.generate(5, (starIndex) {
                                    return Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: Colors.amber[700],
                                    );
                                  }),
                                ),
                              ],
                            ],
                          ),
                          trailing:
                              isSelected
                                  ? Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGreen,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  )
                                  : null,
                          onTap: () => Navigator.of(context).pop(ratingValue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSheetHeader(String title) {
    return Column(
      children: [
        // Drag handle
        Container(
          width: 50,
          height: 5,
          margin: EdgeInsets.only(top: 12, bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.gray.withOpacity(0.3),
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        // Title
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
              fontFamily: 'Outfit-Bold',
            ),
          ),
        ),
      ],
    );
  }
}

// Enhanced Services Bottom Sheet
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
    return Container(
      margin: EdgeInsets.only(top: 100),
      child: DraggableScrollableSheet(
        expand: false,
        maxChildSize: 0.8,
        minChildSize: 0.3,
        initialChildSize: 0.65,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  offset: Offset(0, -8),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header with drag handle and title
                _buildSheetHeader(),

                // Services list
                Expanded(child: _buildServicesList(scrollController)),

                // Action buttons
                _buildActionButtons(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSheetHeader() {
    return Column(
      children: [
        // Drag handle
        Container(
          width: 50,
          height: 5,
          margin: EdgeInsets.only(top: 12, bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.gray.withOpacity(0.3),
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        // Title and count
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Services',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
              if (_selected.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_selected.length} selected',
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontFamily: 'Outfit-SemiBold',
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 12),

        // Select All button
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.lightGreen.withOpacity(0.1),
                  AppColors.mediumGreen.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.lightGreen.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  setState(() {
                    if (_selected.length == widget.availableServices.length) {
                      // If all are selected, clear selection
                      _selected.clear();
                    } else {
                      // Select all available services
                      _selected =
                          widget.availableServices
                              .map((service) => service["_id"] as String)
                              .toList();
                    }
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color:
                              _selected.length ==
                                      widget.availableServices.length
                                  ? AppColors.mediumGreen.withOpacity(0.2)
                                  : AppColors.lightGreen.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _selected.length == widget.availableServices.length
                              ? Icons.clear_all_rounded
                              : Icons.select_all_rounded,
                          size: 18,
                          color:
                              _selected.length ==
                                      widget.availableServices.length
                                  ? AppColors.darkGreen
                                  : AppColors.mediumGreen,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        _selected.length == widget.availableServices.length
                            ? 'Clear All'
                            : 'Select All',
                        style: TextStyle(
                          fontFamily: 'Outfit-SemiBold',
                          fontSize: 14,
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 12),
      ],
    );
  }

  Widget _buildServicesList(ScrollController scrollController) {
    return ListView.separated(
      controller: scrollController,
      padding: EdgeInsets.symmetric(horizontal: 24),
      itemCount: widget.availableServices.length,
      separatorBuilder: (context, index) => SizedBox(height: 6),
      itemBuilder: (context, index) {
        final service = widget.availableServices[index];
        final isSelected = _selected.contains(service["_id"]);

        return AnimatedContainer(
          duration: Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.lightGreen.withOpacity(0.1)
                    : AppColors.cream,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isSelected
                      ? AppColors.lightGreen
                      : AppColors.darkGreen.withOpacity(0.1),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    isSelected
                        ? AppColors.lightGreen.withOpacity(0.2)
                        : AppColors.darkGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.eco_outlined,
                color: isSelected ? AppColors.darkGreen : AppColors.gray,
                size: 18,
              ),
            ),
            title: Text(
              StringUtils.capitalizeWords(service['name'] ?? ''),
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: AppColors.darkGreen,
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
              ),
            ),
            trailing: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.lightGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isSelected
                          ? AppColors.lightGreen
                          : AppColors.gray.withOpacity(0.5),
                  width: 2,
                ),
              ),
              child:
                  isSelected
                      ? Icon(Icons.check_rounded, color: Colors.white, size: 16)
                      : null,
            ),
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selected.remove(service["_id"]);
                } else {
                  _selected.add(service["_id"]);
                }
              });
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.darkGreen.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.darkGreen,
                side: BorderSide(
                  color: AppColors.darkGreen.withOpacity(0.3),
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(fontFamily: 'Outfit-SemiBold', fontSize: 14),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_selected),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                'Apply Filters${_selected.isNotEmpty ? ' (${_selected.length})' : ''}',
                style: TextStyle(fontFamily: 'Outfit-SemiBold', fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
