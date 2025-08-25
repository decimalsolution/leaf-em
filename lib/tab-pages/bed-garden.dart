import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/addtional-services-dialog.dart';
import 'package:leaf_em/dialogue-boxes/outdoor-bed-dialog.dart';
import 'package:leaf_em/dialogue-boxes/outdoor-garden-dialog.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-plants.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/selected_services_components.dart';

class BedGarden extends StatefulWidget {
  final List<String> selectedItems;
  final ValueChanged<List<String>> onSelectionChanged;
  final List<dynamic> services;
  final List<dynamic> allServices;

  const BedGarden({
    super.key,
    required this.selectedItems,
    required this.onSelectionChanged,
    required this.services,
    required this.allServices,
  });

  @override
  State<BedGarden> createState() => _BedGardenState();
}

class _BedGardenState extends State<BedGarden> {
  dynamic _selectedOption;
  double _wateringCost = 0.0;
  double _additionalServicesCost = 0.0;
  double _totalCost = 0.0;
  List<dynamic> outdoorBedServices = [];
  List<dynamic> outdoorGardenServices = [];
  late Map<String, dynamic> _pricing;

  // Separate variables for outdoor garden and outdoor bed services
  List<dynamic> _selectedOutdoorGardenAdditionalServices = [];
  int _areaForOutdoorGardenServices = 0;
  double _outdoorGardenAdditionalServicesCost = 0.0;

  List<dynamic> _selectedOutdoorBedAdditionalServices = [];
  int _areaForOutdoorBedServices = 0;
  double _outdoorBedAdditionalServicesCost = 0.0;

  @override
  void initState() {
    super.initState();
    _pricing = {
      for (var service in widget.services)
        service['service']['_id'] as String: service,
    };

    _selectedOption = ServiceSelectionState().bedGardenOption;

    // Initialize separate outdoor garden and outdoor bed services
    _selectedOutdoorGardenAdditionalServices =
        ServiceSelectionState().outdoorGardenAdditionalServices;
    _areaForOutdoorGardenServices =
        ServiceSelectionState().outdoorGardenAdditionalServicesArea.toInt();
    _outdoorGardenAdditionalServicesCost =
        ServiceSelectionState().outdoorGardenAdditionalServicesCost;

    _selectedOutdoorBedAdditionalServices =
        ServiceSelectionState().outdoorBedAdditionalServices;
    _areaForOutdoorBedServices =
        ServiceSelectionState().outdoorBedAdditionalServicesArea.toInt();
    _outdoorBedAdditionalServicesCost =
        ServiceSelectionState().outdoorBedAdditionalServicesCost;

    _wateringCost =
        _selectedOption != null
            ? (_selectedOption['rate'] as num?)?.toDouble() ?? 0.0
            : 0.0;
    _additionalServicesCost =
        _outdoorGardenAdditionalServicesCost +
        _outdoorBedAdditionalServicesCost;
    _updateTotalCost();

    List<dynamic> outdoorBedServicesList =
        widget.allServices
            .where((service) => service['_id'] == 'outdoor-beds')
            .toList();
    List<dynamic> outdoorGardenServicesList =
        widget.allServices
            .where((service) => service['_id'] == 'outdoor-garden')
            .toList();
    outdoorBedServices =
        outdoorBedServicesList.isNotEmpty
            ? outdoorBedServicesList[0]['locations']
            : [];
    outdoorGardenServices =
        outdoorGardenServicesList.isNotEmpty
            ? outdoorGardenServicesList[0]['locations']
            : [];
  }

  void _updateWateringCost(String? option) {
    setState(() {
      // If the same option is selected again, unselect it

      if (_selectedOption != null &&
          _selectedOption['service']['_id'] == option) {
        _selectedOption = null;
        _wateringCost = 0.0;

        // Clear all additional services when watering service is deselected
        _selectedOutdoorGardenAdditionalServices = [];
        _areaForOutdoorGardenServices = 0;
        _outdoorGardenAdditionalServicesCost = 0.0;

        _selectedOutdoorBedAdditionalServices = [];
        _areaForOutdoorBedServices = 0;
        _outdoorBedAdditionalServicesCost = 0.0;

        // Update ServiceSelectionState
        ServiceSelectionState().outdoorGardenAdditionalServices = [];
        ServiceSelectionState().outdoorGardenAdditionalServicesArea = 0.0;
        ServiceSelectionState().outdoorGardenAdditionalServicesCost = 0.0;

        ServiceSelectionState().outdoorBedAdditionalServices = [];
        ServiceSelectionState().outdoorBedAdditionalServicesArea = 0.0;
        ServiceSelectionState().outdoorBedAdditionalServicesCost = 0.0;

        ServiceSelectionState().updateCombinedBedGardenServices();
      } else {
        _selectedOption = _pricing[option];
        _wateringCost =
            option != null
                ? (_pricing[option]!['rate'] as num?)?.toDouble() ?? 0.0
                : 0.0;
      }
      _updateTotalCost();
      ServiceSelectionState().bedGardenOption = _selectedOption;
      ServiceSelectionState().bedGardenWateringCost = _wateringCost;
    });
  }

  void _updateTotalCost() {
    setState(() {
      _additionalServicesCost =
          _outdoorGardenAdditionalServicesCost +
          _outdoorBedAdditionalServicesCost;
      _totalCost = _wateringCost + _additionalServicesCost;
      ServiceSelectionState().totalBedGardenCost = _totalCost;
    });
  }

  void _showOutdoorBedDialog() {
    showOutdoorBedDialog(
      context: context,
      selectedServices: _selectedOutdoorBedAdditionalServices,
      allServices: outdoorBedServices,
      initialArea: _areaForOutdoorBedServices,
      onConfirm: (selected, area, cost) {
        setState(() {
          _selectedOutdoorBedAdditionalServices = selected;
          _areaForOutdoorBedServices = area;
          _outdoorBedAdditionalServicesCost = cost;
          _updateTotalCost();

          ServiceSelectionState().outdoorBedAdditionalServices = selected;
          ServiceSelectionState().outdoorBedAdditionalServicesArea =
              area.toDouble();
          ServiceSelectionState().outdoorBedAdditionalServicesCost = cost;
          ServiceSelectionState().updateCombinedBedGardenServices();
        });
      },
    );
  }

  void _showOutdoorGardenDialog() {
    showOutdoorGardenDialog(
      context: context,
      allServices: outdoorGardenServices,
      selectedServices: _selectedOutdoorGardenAdditionalServices,
      initialArea: _areaForOutdoorGardenServices,
      onConfirm: (selected, area, cost) {
        setState(() {
          _selectedOutdoorGardenAdditionalServices = selected;
          _areaForOutdoorGardenServices = area;
          _outdoorGardenAdditionalServicesCost = cost;
          _updateTotalCost();

          ServiceSelectionState().outdoorGardenAdditionalServices = selected;
          ServiceSelectionState().outdoorGardenAdditionalServicesArea =
              area.toDouble();
          ServiceSelectionState().outdoorGardenAdditionalServicesCost = cost;
          ServiceSelectionState().updateCombinedBedGardenServices();
        });
      },
    );
  }

  void _saveAndNavigate() async {
    try {
      // Save all state data
      ServiceSelectionState().bedGardenOption = _selectedOption;
      ServiceSelectionState().bedGardenWateringCost = _wateringCost;

      // Save separate outdoor garden and outdoor bed services
      ServiceSelectionState().outdoorGardenAdditionalServices =
          _selectedOutdoorGardenAdditionalServices;
      ServiceSelectionState().outdoorGardenAdditionalServicesArea =
          _areaForOutdoorGardenServices.toDouble();
      ServiceSelectionState().outdoorGardenAdditionalServicesCost =
          _outdoorGardenAdditionalServicesCost;

      ServiceSelectionState().outdoorBedAdditionalServices =
          _selectedOutdoorBedAdditionalServices;
      ServiceSelectionState().outdoorBedAdditionalServicesArea =
          _areaForOutdoorBedServices.toDouble();
      ServiceSelectionState().outdoorBedAdditionalServicesCost =
          _outdoorBedAdditionalServicesCost;

      ServiceSelectionState().totalBedGardenCost = _totalCost;
      ServiceSelectionState().updateCombinedBedGardenServices();

      // Navigate to SelectPlants screen
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => SelectPlants()));
    } catch (e, stackTrace) {
      print('Error during navigation: $e');
      print('Stack trace: $stackTrace');

      // Show error snackbar to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Navigation Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Dismiss',
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    }
  }

  // Helper method to get combined area for display
  int _getTotalArea() {
    return _areaForOutdoorGardenServices + _areaForOutdoorBedServices;
  }

  // Helper method to prepare outdoor garden services with calculated total prices
  List<dynamic> _getOutdoorGardenServicesWithPrices() {
    return _selectedOutdoorGardenAdditionalServices.map((service) {
      final price = service['rate'] ?? 0.0;
      final totalPrice = price * _areaForOutdoorGardenServices;
      return {...service, 'totalPrice': totalPrice};
    }).toList();
  }

  // Helper method to prepare outdoor bed services with calculated total prices
  List<dynamic> _getOutdoorBedServicesWithPrices() {
    return _selectedOutdoorBedAdditionalServices.map((service) {
      final price = service['rate'] ?? 0.0;
      final totalPrice = price * _areaForOutdoorBedServices;
      return {...service, 'totalPrice': totalPrice};
    }).toList();
  }

  // Helper method to create category data for selected services
  List<ServiceCategoryData> _getCategoryData() {
    return [
      if (_selectedOutdoorGardenAdditionalServices.isNotEmpty)
        ServiceCategoryData(
          name: "Outdoor Garden",
          icon: Icons.park,
          primaryColor: AppColors.mediumGreen,
          secondaryColor: AppColors.primaryButton,
          countText: "$_areaForOutdoorGardenServices sq ft",
          services: _getOutdoorGardenServicesWithPrices(),
          onDeleteService: _deleteOutdoorGardenService,
        ),
      if (_selectedOutdoorBedAdditionalServices.isNotEmpty)
        ServiceCategoryData(
          name: "Outdoor Bed",
          icon: Icons.grass,
          primaryColor: AppColors.mediumGreen,
          secondaryColor: AppColors.primaryButton,
          countText: "$_areaForOutdoorBedServices sq ft",
          services: _getOutdoorBedServicesWithPrices(),
          onDeleteService: _deleteOutdoorBedService,
        ),
    ];
  }

  // Delete individual outdoor garden service
  void _deleteOutdoorGardenService(dynamic serviceToDelete) {
    setState(() {
      _selectedOutdoorGardenAdditionalServices.removeWhere(
        (service) =>
            service['service']['_id'] == serviceToDelete['service']['_id'],
      );

      // Recalculate outdoor garden cost
      _outdoorGardenAdditionalServicesCost =
          _selectedOutdoorGardenAdditionalServices.fold(0.0, (sum, service) {
            return sum +
                ((service['rate'] ?? 0.0) * _areaForOutdoorGardenServices);
          });

      _updateTotalCost();

      // Update ServiceSelectionState
      ServiceSelectionState().outdoorGardenAdditionalServices =
          _selectedOutdoorGardenAdditionalServices;
      ServiceSelectionState().outdoorGardenAdditionalServicesCost =
          _outdoorGardenAdditionalServicesCost;
      ServiceSelectionState().updateCombinedBedGardenServices();
    });
  }

  // Delete individual outdoor bed service
  void _deleteOutdoorBedService(dynamic serviceToDelete) {
    setState(() {
      _selectedOutdoorBedAdditionalServices.removeWhere(
        (service) =>
            service['service']['_id'] == serviceToDelete['service']['_id'],
      );

      // Recalculate outdoor bed cost
      _outdoorBedAdditionalServicesCost = _selectedOutdoorBedAdditionalServices
          .fold(0.0, (sum, service) {
            return sum +
                ((service['rate'] ?? 0.0) * _areaForOutdoorBedServices);
          });

      _updateTotalCost();

      // Update ServiceSelectionState
      ServiceSelectionState().outdoorBedAdditionalServices =
          _selectedOutdoorBedAdditionalServices;
      ServiceSelectionState().outdoorBedAdditionalServicesCost =
          _outdoorBedAdditionalServicesCost;
      ServiceSelectionState().updateCombinedBedGardenServices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: screenHeight * 0.015),
            // Compact Watering Service Header
            Container(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.lightGreen.withOpacity(0.08),
                    AppColors.mediumGreen.withOpacity(0.04),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.lightGreen.withOpacity(0.2),
                  width: 0.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.water_drop,
                      color: AppColors.lightGreen,
                      size: 18,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Watering Service",
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Outfit-Bold',
                            color: AppColors.darkGreen,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          "Select Area:",
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.gray.withOpacity(0.8),
                            fontFamily: 'Outfit-Medium',
                            letterSpacing: -0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.012),
            // Compact Selection Options
            Column(
              children:
                  _pricing.entries.map((entry) {
                    final isSelected =
                        _selectedOption != null &&
                        _selectedOption['service']['_id'] == entry.key;

                    return Container(
                      margin: EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? AppColors.lightGreen.withOpacity(0.08)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              isSelected
                                  ? AppColors.lightGreen.withOpacity(0.4)
                                  : AppColors.neutralBeige.withOpacity(0.6),
                          width: isSelected ? 1.5 : 0.8,
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: AppColors.lightGreen.withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _updateWateringCost(entry.key),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              children: [
                                // Compact Radio Button
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          isSelected
                                              ? AppColors.lightGreen
                                              : AppColors.gray.withOpacity(0.4),
                                      width: 2,
                                    ),
                                    color:
                                        isSelected
                                            ? AppColors.lightGreen.withOpacity(
                                              0.1,
                                            )
                                            : Colors.transparent,
                                  ),
                                  child:
                                      isSelected
                                          ? Center(
                                            child: Container(
                                              width: 6,
                                              height: 6,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: AppColors.lightGreen,
                                              ),
                                            ),
                                          )
                                          : null,
                                ),
                                SizedBox(width: 10),
                                // Service Name
                                Expanded(
                                  child: Text(
                                    StringUtils.capitalizeWords(
                                      entry.value['service']['name'],
                                    ),
                                    style: TextStyle(
                                      fontFamily: 'Outfit-Medium',
                                      fontSize: 14,
                                      color:
                                          isSelected
                                              ? AppColors.darkGreen
                                              : AppColors.gray,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                ),
                                // Compact Price
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? AppColors.lightGreen.withOpacity(
                                              0.15,
                                            )
                                            : AppColors.neutralBeige
                                                .withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '\$${(entry.value['rate'] as num?)?.toDouble() ?? 0.0}',
                                    style: TextStyle(
                                      fontFamily: 'Outfit-Bold',
                                      fontSize: 13,
                                      color:
                                          isSelected
                                              ? AppColors.darkGreen
                                              : AppColors.gray,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
            SizedBox(height: screenHeight * 0.015),

            // Selected Services Section
            SelectedServicesSection(
              screenHeight: screenHeight,
              categories: _getCategoryData(),
            ),

            // Compact Additional Services Button
            Padding(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color:
                        _selectedOption == null
                            ? AppColors.gray.withOpacity(0.3)
                            : AppColors.lightGreen.withOpacity(0.6),
                    width: 1.5,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap:
                        _selectedOption == null
                            ? null
                            : () {
                              showAdditionalServicesDialog(
                                context,
                                type: 'bed-garden',
                                disableFirstOption:
                                    outdoorGardenServices.isEmpty,
                                disableSecondOption: outdoorBedServices.isEmpty,
                                onIndoorPressed: _showOutdoorBedDialog,
                                onOutdoorPressed: _showOutdoorGardenDialog,
                              );
                            },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color:
                                  _selectedOption == null
                                      ? AppColors.gray.withOpacity(0.1)
                                      : AppColors.lightGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.add,
                              color:
                                  _selectedOption == null
                                      ? AppColors.gray.withOpacity(0.5)
                                      : AppColors.lightGreen,
                              size: 16,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Add Additional Services",
                            style: TextStyle(
                              color:
                                  _selectedOption == null
                                      ? AppColors.gray.withOpacity(0.5)
                                      : AppColors.darkGreen,
                              fontFamily: 'Outfit-SemiBold',
                              fontSize: 14,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: screenHeight * 0.015),

            // Overall Cost Summary with Breakdown
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),

              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.mediumGreen.withOpacity(0.1),
                    AppColors.darkGreen.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.mediumGreen.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.mediumGreen.withOpacity(0.1),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.mediumGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet,
                          color: AppColors.mediumGreen,
                          size: 18,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        "Overall Total Cost",
                        style: TextStyle(
                          fontFamily: 'Outfit-Bold',
                          fontSize: 16,
                          color: AppColors.darkGreen,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  // Cost Breakdown
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        // Potted Plants Cost
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.eco,
                                  size: 16,
                                  color: AppColors.mediumGreen,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Potted Plants",
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 14,
                                    color: AppColors.gray,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '\$${ServiceSelectionState().totalPottedCost.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontFamily: 'Outfit-Bold',
                                fontSize: 14,
                                color: AppColors.darkGreen,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        // Bed Garden Cost
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.grass,
                                  size: 16,
                                  color: AppColors.mediumGreen,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Bed & Garden",
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 14,
                                    color: AppColors.gray,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '\$${_totalCost.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontFamily: 'Outfit-Bold',
                                fontSize: 14,
                                color: AppColors.darkGreen,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        // Divider
                        Divider(
                          color: AppColors.mediumGreen.withOpacity(0.3),
                          height: 1,
                        ),
                        SizedBox(height: 8),
                        // Total
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Total",
                              style: TextStyle(
                                fontFamily: 'Outfit-Bold',
                                fontSize: 16,
                                color: AppColors.darkGreen,
                                letterSpacing: -0.2,
                              ),
                            ),
                            Text(
                              '\$${ServiceSelectionState().overallCost.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontFamily: 'Outfit-Bold',
                                fontSize: 18,
                                color: AppColors.mediumGreen,
                                letterSpacing: -0.2,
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

            SizedBox(height: screenHeight * 0.02),
            ButtonAble(
              text: 'CONTINUE',
              onPressed: _selectedOption == null ? null : _saveAndNavigate,
            ),
            SizedBox(height: screenHeight * 0.015),
          ],
        ),
      ),
    );
  }
}
