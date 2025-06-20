import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/addtional-services-dialog.dart';
import 'package:leaf_em/dialogue-boxes/outdoor-bed-dialog.dart';
import 'package:leaf_em/dialogue-boxes/outdoor-garden-dialog.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-plants.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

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
            .where((service) => service['_id'] == 'outdoor beds')
            .toList();
    List<dynamic> outdoorGardenServicesList =
        widget.allServices
            .where((service) => service['_id'] == 'outdoor garden')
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
      _selectedOption = _pricing[option];
      _wateringCost =
          option != null
              ? (_pricing[option]!['rate'] as num?)?.toDouble() ?? 0.0
              : 0.0;
      _updateTotalCost();
      ServiceSelectionState().bedGardenOption = _pricing[option];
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

      print('BedGarden navigation data saved successfully');
      print('Selected option: $_selectedOption');
      print('Total cost: $_totalCost');
      print(
        'Outdoor garden services: $_selectedOutdoorGardenAdditionalServices',
      );
      print('Outdoor bed services: $_selectedOutdoorBedAdditionalServices');

      // Navigate to SelectPlants screen
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => SelectPlants()));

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
      ..._selectedOutdoorGardenAdditionalServices,
      ..._selectedOutdoorBedAdditionalServices,
    ];
  }

  // Helper method to get combined area for display
  int _getTotalArea() {
    return _areaForOutdoorGardenServices + _areaForOutdoorBedServices;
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
              "Select Area:",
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
                    // Outdoor garden services
                    if (_selectedOutdoorGardenAdditionalServices
                        .isNotEmpty) ...[
                      Text(
                        "Outdoor Garden ($_areaForOutdoorGardenServices sq ft):",
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                      ..._selectedOutdoorGardenAdditionalServices.map<Widget>((
                        service,
                      ) {
                        final name = service['service']['name'];
                        final price = service['rate'] ?? 0.0;
                        final totalPrice =
                            price * _areaForOutdoorGardenServices;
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
                    // Outdoor bed services
                    if (_selectedOutdoorBedAdditionalServices.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Text(
                        "Outdoor Bed ($_areaForOutdoorBedServices sq ft):",
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                      ..._selectedOutdoorBedAdditionalServices.map<Widget>((
                        service,
                      ) {
                        final name = service['service']['name'];
                        final price = service['rate'] ?? 0.0;
                        final totalPrice = price * _areaForOutdoorBedServices;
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
                    type: 'bed-garden',
                    disableFirstOption: outdoorBedServices.isEmpty,
                    disableSecondOption: outdoorGardenServices.isEmpty,
                    onIndoorPressed: _showOutdoorBedDialog,
                    onOutdoorPressed: _showOutdoorGardenDialog,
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
