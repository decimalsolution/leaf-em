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
    _selectedOption = ServiceSelectionState().selectedPottedOption;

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

    _wateringCost =
        _selectedOption != null
            ? (_pricing[_selectedOption]!['rate'] as num?)?.toDouble() ?? 0.0
            : 0.0;
    _additionalServicesCost =
        _indoorAdditionalServicesCost + _outdoorAdditionalServicesCost;
    _updateTotalCost();

    List<dynamic> indoorPottedServicesList =
        widget.allServices
            .where((service) => service['_id'] == 'indoor potted')
            .toList();
    List<dynamic> outdoorPottedServicesList =
        widget.allServices
            .where((service) => service['_id'] == 'outdoor potted')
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
      _selectedOption = _pricing[option];
      _wateringCost =
          option != null
              ? (_pricing[option]!['rate'] as num?)?.toDouble() ?? 0.0
              : 0.0;
      _updateTotalCost();
      ServiceSelectionState().selectedPottedOption = _pricing[option];
      ServiceSelectionState().pottedWateringCost = _wateringCost;
    });
  }

  void _updateTotalCost() {
    setState(() {
      _additionalServicesCost =
          _indoorAdditionalServicesCost + _outdoorAdditionalServicesCost;
      print('indoor additional services cost: $_indoorAdditionalServicesCost');
      print(
        'outdoor additional services cost: $_outdoorAdditionalServicesCost',
      );
      print('total additional services cost: $_additionalServicesCost');
      print('watering cost: $_wateringCost');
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

      print('Navigation data saved successfully');
      print('Selected option: $_selectedOption');
      print('Total cost: $_totalCost');

      // Navigate to SelectPlants screen
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const SelectPlants()));

      print('Navigation completed successfully');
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

  // Helper method to get all selected additional services for display
  List<dynamic> _getAllSelectedAdditionalServices() {
    return [
      ..._selectedIndoorAdditionalServices,
      ..._selectedOutdoorAdditionalServices,
    ];
  }

  // Helper method to get combined plant count for display
  int _getTotalPlantCount() {
    return _numberOfPlantsForIndoorServices + _numberOfPlantsForOutdoorServices;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final allSelectedServices = _getAllSelectedAdditionalServices();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Watering Service",
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              "Select No. of Plants:",
              style: TextStyle(
                fontSize: 16,
                color: AppColors.gray,
                fontFamily: 'Outfit',
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            ..._pricing.entries.map((entry) {
              return Theme(
                data: ThemeData.light().copyWith(
                  listTileTheme: ListTileThemeData(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    horizontalTitleGap: 0,
                  ),
                ),
                child: RadioListTile<String>(
                  dense: true,
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        StringUtils.capitalizeWords(
                          entry.value['service']['name'],
                        ),
                        style: TextStyle(
                          fontFamily: 'Outfit-Light',
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '\$${(entry.value['rate'] as num?)?.toDouble() ?? 0.0}',
                        style: const TextStyle(
                          fontFamily: 'Outfit-Light',
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  value: entry.key,
                  groupValue:
                      _selectedOption != null
                          ? _selectedOption['service']['_id']
                          : null,
                  onChanged: (value) => _updateWateringCost(value),
                  activeColor: AppColors.primaryButton,
                ),
              );
            }),
            SizedBox(height: screenHeight * 0.02),
            Container(
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.015,
                horizontal: screenWidth * 0.03,
              ),
              decoration: BoxDecoration(
                color: AppColors.neutralBeige,
                border: Border.all(
                  color: AppColors.darkGreen,
                  width: screenWidth * 0.003,
                ),
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Cost:",
                    style: TextStyle(
                      fontFamily: 'Outfit-Light',
                      fontSize: 18,
                      color: AppColors.gray,
                    ),
                  ),
                  Text(
                    '\$${_totalCost.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.primaryButton,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            if (allSelectedServices.isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Selected Additional Services:",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 8),
                    // Indoor potted services
                    if (_selectedIndoorAdditionalServices.isNotEmpty) ...[
                      Text(
                        "Indoor Potted ($_numberOfPlantsForIndoorServices plants):",
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                      ..._selectedIndoorAdditionalServices.map<Widget>((
                        service,
                      ) {
                        final name = service['service']['name'];
                        final price = service['rate'] ?? 0.0;
                        final totalPrice =
                            price * _numberOfPlantsForIndoorServices;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 2.0,
                            horizontal: 16.0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                StringUtils.capitalizeWords(name),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontFamily: 'Outfit',
                                  color: AppColors.gray,
                                ),
                              ),
                              Text(
                                '\$${totalPrice.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontFamily: 'Outfit-Bold',
                                  color: AppColors.primaryButton,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                    // Outdoor potted services
                    if (_selectedOutdoorAdditionalServices.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Text(
                        "Outdoor Potted ($_numberOfPlantsForOutdoorServices plants):",
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                      ..._selectedOutdoorAdditionalServices.map<Widget>((
                        service,
                      ) {
                        final name = service['service']['name'];
                        final price = service['rate'] ?? 0.0;
                        final totalPrice =
                            price * _numberOfPlantsForOutdoorServices;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 2.0,
                            horizontal: 16.0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                StringUtils.capitalizeWords(name),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontFamily: 'Outfit',
                                  color: AppColors.gray,
                                ),
                              ),
                              Text(
                                '\$${totalPrice.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontFamily: 'Outfit-Bold',
                                  color: AppColors.primaryButton,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ],
                ),
              ),
            SizedBox(height: screenHeight * 0.03),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  if (_selectedOption == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Please select an option first')),
                    );
                    return;
                  }
                  showAdditionalServicesDialog(
                    context,
                    type: 'potted',
                    disableFirstOption: indoorPottedServices.isEmpty,
                    disableSecondOption: outdoorPottedServices.isEmpty,
                    onIndoorPressed: _showIndoorPottedDialog,
                    onOutdoorPressed: _showOutdoorPottedDialog,
                  );
                },
                icon: Icon(
                  Icons.add,
                  color:
                      _selectedOption == null
                          ? AppColors.gray.withOpacity(0.5)
                          : AppColors.darkGreen,
                  size: screenWidth * 0.05,
                ),
                label: Text(
                  "ADD ADDITIONAL SERVICES",
                  style: TextStyle(
                    color:
                        _selectedOption == null
                            ? AppColors.gray.withOpacity(0.5)
                            : AppColors.darkGreen,
                    fontFamily: 'Outfit-Bold',
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            ButtonAble(
              text: 'CONTINUE',
              onPressed: _selectedOption == null ? null : _saveAndNavigate,
            ),
            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }
}
