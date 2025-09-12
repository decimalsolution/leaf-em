import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/addtional-services-dialog.dart';
import 'package:leaf_em/dialogue-boxes/indoor-potted-dialog.dart';
import 'package:leaf_em/dialogue-boxes/outdoor-potted-dialog.dart';
// import 'package:leaf_em/parent-pages/appointment-screens/appointment-equipment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-plants.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/selected_services_components.dart';

class PottedPlants extends StatefulWidget {
  final List<String> selectedItems;
  final ValueChanged<List<String>> onSelectionChanged;
  final List<dynamic> services;
  final List<dynamic> allServices;
  const PottedPlants({
    super.key,
    required this.selectedItems,
    required this.onSelectionChanged,
    required this.services,
    required this.allServices,
  });

  @override
  State<PottedPlants> createState() => _PottedPlantsState();
}

class _PottedPlantsState extends State<PottedPlants> {
  dynamic _selectedOption;
  double _wateringCost = 0.0;
  double _additionalServicesCost = 0.0;
  double _totalCost = 0.0;
  List<dynamic> indoorPottedServices = [];
  List<dynamic> outdoorPottedServices = [];

  late Map<String, dynamic> _pricing;

  // Separate variables for indoor and outdoor services
  List<dynamic> _selectedIndoorAdditionalServices = [];
  int _numberOfPlantsForIndoorServices = 0;
  double _indoorAdditionalServicesCost = 0.0;

  List<dynamic> _selectedOutdoorAdditionalServices = [];
  int _numberOfPlantsForOutdoorServices = 0;
  double _outdoorAdditionalServicesCost = 0.0;

  @override
  void initState() {
    super.initState();
    _pricing = {
      for (var service in widget.services)
        service['service']['_id'] as String: service,
    };

    // Restore selected option properly - ensure it matches the pricing structure
    final savedOption = ServiceSelectionState().selectedPottedOption;
    if (savedOption != null && savedOption['service'] != null) {
      final serviceId = savedOption['service']['_id'] as String?;
      _selectedOption = serviceId != null ? _pricing[serviceId] : null;
    } else {
      _selectedOption = null;
    }

    // Initialize separate indoor and outdoor services
    _selectedIndoorAdditionalServices =
        ServiceSelectionState().indoorPottedAdditionalServices;
    _numberOfPlantsForIndoorServices =
        ServiceSelectionState().indoorPottedAdditionalServicesPlantCount;
    _indoorAdditionalServicesCost =
        ServiceSelectionState().indoorPottedAdditionalServicesCost;

    _selectedOutdoorAdditionalServices =
        ServiceSelectionState().outdoorPottedAdditionalServices;
    _numberOfPlantsForOutdoorServices =
        ServiceSelectionState().outdoorPottedAdditionalServicesPlantCount;
    _outdoorAdditionalServicesCost =
        ServiceSelectionState().outdoorPottedAdditionalServicesCost;

    // Restore watering cost - recalculate if needed
    _wateringCost = ServiceSelectionState().pottedWateringCost;

    // If watering cost is 0 but we have a selected option, recalculate it
    if (_wateringCost == 0.0 && _selectedOption != null) {
      _wateringCost = (_selectedOption['rate'] as num?)?.toDouble() ?? 0.0;
      // Update the ServiceSelectionState with the correct cost
      ServiceSelectionState().pottedWateringCost = _wateringCost;
    }

    _additionalServicesCost =
        _indoorAdditionalServicesCost + _outdoorAdditionalServicesCost;
    _updateTotalCost();

    // Ensure combined services are updated
    ServiceSelectionState().updateCombinedPottedServices();

    List<dynamic> indoorPottedServicesList =
        widget.allServices
            .where((service) => service['_id'] == 'indoor-potted')
            .toList();
    List<dynamic> outdoorPottedServicesList =
        widget.allServices
            .where((service) => service['_id'] == 'outdoor-potted')
            .toList();
    indoorPottedServices =
        indoorPottedServicesList.isNotEmpty
            ? indoorPottedServicesList[0]['locations']
            : [];
    outdoorPottedServices =
        outdoorPottedServicesList.isNotEmpty
            ? outdoorPottedServicesList[0]['locations']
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
        _selectedIndoorAdditionalServices = [];
        _numberOfPlantsForIndoorServices = 0;
        _indoorAdditionalServicesCost = 0.0;

        _selectedOutdoorAdditionalServices = [];
        _numberOfPlantsForOutdoorServices = 0;
        _outdoorAdditionalServicesCost = 0.0;

        // Update ServiceSelectionState
        ServiceSelectionState().indoorPottedAdditionalServices = [];
        ServiceSelectionState().indoorPottedAdditionalServicesPlantCount = 0;
        ServiceSelectionState().indoorPottedAdditionalServicesCost = 0.0;

        ServiceSelectionState().outdoorPottedAdditionalServices = [];
        ServiceSelectionState().outdoorPottedAdditionalServicesPlantCount = 0;
        ServiceSelectionState().outdoorPottedAdditionalServicesCost = 0.0;

        ServiceSelectionState().updateCombinedPottedServices();
      } else {
        _selectedOption = _pricing[option];
        _wateringCost =
            option != null
                ? (_pricing[option]!['rate'] as num?)?.toDouble() ?? 0.0
                : 0.0;
      }

      _updateTotalCost();
      ServiceSelectionState().selectedPottedOption = _selectedOption;
      ServiceSelectionState().pottedWateringCost = _wateringCost;
    });
  }

  void _updateTotalCost() {
    setState(() {
      _additionalServicesCost =
          _indoorAdditionalServicesCost + _outdoorAdditionalServicesCost;

      _totalCost = _wateringCost + _additionalServicesCost;
      ServiceSelectionState().totalPottedCost = _totalCost;
    });
  }

  void _showIndoorPottedDialog() {
    showIndoorPottedDialog(
      context: context,
      selectedServices: _selectedIndoorAdditionalServices,
      allServices: indoorPottedServices,
      initialPlantCount: _numberOfPlantsForIndoorServices,
      onConfirm: (selected, count, cost) {
        setState(() {
          _selectedIndoorAdditionalServices = selected;
          _numberOfPlantsForIndoorServices = count;
          _indoorAdditionalServicesCost = cost;
          _updateTotalCost();

          ServiceSelectionState().indoorPottedAdditionalServices = selected;
          ServiceSelectionState().indoorPottedAdditionalServicesPlantCount =
              count;
          ServiceSelectionState().indoorPottedAdditionalServicesCost = cost;
          ServiceSelectionState().updateCombinedPottedServices();
        });
      },
    );
  }

  void _showOutdoorPottedDialog() {
    showOutdoorPottedDialog(
      context: context,
      selectedServices: _selectedOutdoorAdditionalServices,
      allServices: outdoorPottedServices,
      initialPlantCount: _numberOfPlantsForOutdoorServices,
      onConfirm: (selected, count, cost) {
        setState(() {
          _selectedOutdoorAdditionalServices = selected;
          _numberOfPlantsForOutdoorServices = count;
          _outdoorAdditionalServicesCost = cost;
          _updateTotalCost();

          ServiceSelectionState().outdoorPottedAdditionalServices = selected;
          ServiceSelectionState().outdoorPottedAdditionalServicesPlantCount =
              count;
          ServiceSelectionState().outdoorPottedAdditionalServicesCost = cost;
          ServiceSelectionState().updateCombinedPottedServices();
        });
      },
    );
  }

  void _saveAndNavigate() async {
    try {
      // Save all state data
      ServiceSelectionState().selectedPottedOption = _selectedOption;
      ServiceSelectionState().pottedWateringCost = _wateringCost;

      // Save separate indoor and outdoor services
      ServiceSelectionState().indoorPottedAdditionalServices =
          _selectedIndoorAdditionalServices;
      ServiceSelectionState().indoorPottedAdditionalServicesPlantCount =
          _numberOfPlantsForIndoorServices;
      ServiceSelectionState().indoorPottedAdditionalServicesCost =
          _indoorAdditionalServicesCost;

      ServiceSelectionState().outdoorPottedAdditionalServices =
          _selectedOutdoorAdditionalServices;
      ServiceSelectionState().outdoorPottedAdditionalServicesPlantCount =
          _numberOfPlantsForOutdoorServices;
      ServiceSelectionState().outdoorPottedAdditionalServicesCost =
          _outdoorAdditionalServicesCost;

      ServiceSelectionState().totalPottedCost = _totalCost;
      ServiceSelectionState().updateCombinedPottedServices();

      // Navigate to SelectPlants screen
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const SelectPlants()));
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

  // Helper method to get combined plant count for display
  int _getTotalPlantCount() {
    return _numberOfPlantsForIndoorServices + _numberOfPlantsForOutdoorServices;
  }

  // Helper method to prepare indoor services with calculated total prices
  List<dynamic> _getIndoorServicesWithPrices() {
    return _selectedIndoorAdditionalServices.map((service) {
      final price = service['rate'] ?? 0.0;
      final totalPrice = price * _numberOfPlantsForIndoorServices;
      return {...service, 'totalPrice': totalPrice};
    }).toList();
  }

  // Helper method to prepare outdoor services with calculated total prices
  List<dynamic> _getOutdoorServicesWithPrices() {
    return _selectedOutdoorAdditionalServices.map((service) {
      final price = service['rate'] ?? 0.0;
      final totalPrice = price * _numberOfPlantsForOutdoorServices;
      return {...service, 'totalPrice': totalPrice};
    }).toList();
  }

  // Helper method to create category data for selected services
  List<ServiceCategoryData> _getCategoryData() {
    return [
      if (_selectedIndoorAdditionalServices.isNotEmpty)
        ServiceCategoryData(
          name: "Indoor Potted",
          icon: Icons.home,
          primaryColor: AppColors.mediumGreen,
          secondaryColor: AppColors.primaryButton,
          countText: "$_numberOfPlantsForIndoorServices plants",
          services: _getIndoorServicesWithPrices(),
          onDeleteService: _deleteIndoorService,
        ),
      if (_selectedOutdoorAdditionalServices.isNotEmpty)
        ServiceCategoryData(
          name: "Outdoor Potted",
          icon: Icons.wb_sunny,
          primaryColor: AppColors.mediumGreen,
          secondaryColor: AppColors.primaryButton,
          countText: "$_numberOfPlantsForOutdoorServices plants",
          services: _getOutdoorServicesWithPrices(),
          onDeleteService: _deleteOutdoorService,
        ),
    ];
  }

  // Delete individual indoor service
  void _deleteIndoorService(dynamic serviceToDelete) {
    setState(() {
      _selectedIndoorAdditionalServices.removeWhere(
        (service) =>
            service['service']['_id'] == serviceToDelete['service']['_id'],
      );

      // Recalculate indoor cost
      _indoorAdditionalServicesCost = _selectedIndoorAdditionalServices.fold(
        0.0,
        (sum, service) {
          return sum +
              ((service['rate'] ?? 0.0) * _numberOfPlantsForIndoorServices);
        },
      );

      _updateTotalCost();

      // Update ServiceSelectionState
      ServiceSelectionState().indoorPottedAdditionalServices =
          _selectedIndoorAdditionalServices;
      ServiceSelectionState().indoorPottedAdditionalServicesCost =
          _indoorAdditionalServicesCost;
      ServiceSelectionState().updateCombinedPottedServices();
    });
  }

  // Delete individual outdoor service
  void _deleteOutdoorService(dynamic serviceToDelete) {
    setState(() {
      _selectedOutdoorAdditionalServices.removeWhere(
        (service) =>
            service['service']['_id'] == serviceToDelete['service']['_id'],
      );

      // Recalculate outdoor cost
      _outdoorAdditionalServicesCost = _selectedOutdoorAdditionalServices.fold(
        0.0,
        (sum, service) {
          return sum +
              ((service['rate'] ?? 0.0) * _numberOfPlantsForOutdoorServices);
        },
      );

      _updateTotalCost();

      // Update ServiceSelectionState
      ServiceSelectionState().outdoorPottedAdditionalServices =
          _selectedOutdoorAdditionalServices;
      ServiceSelectionState().outdoorPottedAdditionalServicesCost =
          _outdoorAdditionalServicesCost;
      ServiceSelectionState().updateCombinedPottedServices();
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
                          "Select No. of Plants:",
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
                                type: 'potted',
                                disableFirstOption:
                                    indoorPottedServices.isEmpty,
                                disableSecondOption:
                                    outdoorPottedServices.isEmpty,
                                onIndoorPressed: _showIndoorPottedDialog,
                                onOutdoorPressed: _showOutdoorPottedDialog,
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
                              '\$${ServiceSelectionState().totalBedGardenCost.toStringAsFixed(2)}',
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
