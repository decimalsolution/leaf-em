import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/addtional-services-dialog.dart';
import 'package:leaf_em/dialogue-boxes/indoor-bedgarden.dart';
import 'package:leaf_em/dialogue-boxes/outdoor-bedgarden.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-plants.dart';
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
  String? _selectedOption;
  double _wateringCost = 0.0;
  double _additionalServicesCost = 0.0;
  double _totalCost = 0.0;
  List<dynamic> outdoorBedServices = [];
  List<dynamic> outdoorGardenServices = [];
  late Map<String, double> _pricing;

  final Map<String, double> _additionalServicesPricing = {
    'Weeding': 0.10,
    'Mulching': 0.15,
    'Pruning': 0.20,
    'Fertilizing': 0.12,
    'Pest Control': 0.18,
    'Soil Testing': 0.25,
    'Edging': 0.08,
    'Planting': 0.30,
  };

  List<dynamic> _selectedAdditionalServices = [];
  int _areaForAdditionalServices = 0;

  @override
  void initState() {
    super.initState();
    _selectedOption = ServiceSelectionState().selectedBedGardenOption;
    _selectedAdditionalServices =
        ServiceSelectionState().selectedBedGardenAdditionalServices;
    _areaForAdditionalServices =
        ServiceSelectionState().areaForAdditionalServices.toInt();
    _wateringCost = _selectedOption != null ? _pricing[_selectedOption]! : 0.0;
    _additionalServicesCost =
        ServiceSelectionState().bedGardenAdditionalServicesCost;
    _updateTotalCost();
    _pricing = {
      for (var service in widget.services)
        service['service']['name'] as String:
            (service['rate'] as num?)?.toDouble() ?? 0.0,
    };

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

    print("outdoorBedServices ${outdoorBedServices}");
    print("outdoorGardenServices ${outdoorGardenServices}");
  }

  void _updateWateringCost(String? option) {
    setState(() {
      _selectedOption = option;
      _wateringCost = option != null ? _pricing[option]! : 0.0;
      _updateTotalCost();
      ServiceSelectionState().selectedBedGardenOption = option;
      ServiceSelectionState().bedGardenWateringCost = _wateringCost;
    });
  }

  void _updateTotalCost() {
    setState(() {
      _totalCost = _wateringCost + _additionalServicesCost;
      ServiceSelectionState().totalBedGardenCost = _totalCost;
    });
  }

  void _showIndoorBedGardenDialog() {
    List<dynamic> indoorSelectedServices = [];

    showIndoorBedGardenDialog(
      context: context,
      selectedServices: indoorSelectedServices,
      allServices: outdoorBedServices,
      pricing: _additionalServicesPricing,
      initialArea: _areaForAdditionalServices,
      onConfirm: (selected, area, cost) {
        setState(() {
          _selectedAdditionalServices = selected;
          _areaForAdditionalServices = area;
          _additionalServicesCost = cost;
          _updateTotalCost();
          ServiceSelectionState().selectedBedGardenAdditionalServices =
              selected;
          ServiceSelectionState().areaForAdditionalServices = area.toDouble();
          ServiceSelectionState().bedGardenAdditionalServicesCost = cost;
        });
      },
    );
  }

  void _showOutdoorBedGardenDialog() {
    List<dynamic> outdoorSelectedServices = List.from(
      _selectedAdditionalServices,
    );

    showOutdoorBedGardenDialog(
      context: context,
      allServices: outdoorGardenServices,
      selectedServices: outdoorSelectedServices,
      pricing: _additionalServicesPricing,
      initialArea: _areaForAdditionalServices,
      onConfirm: (selected, area, cost) {
        setState(() {
          _selectedAdditionalServices = selected;
          _areaForAdditionalServices = area;
          _additionalServicesCost = cost;
          _updateTotalCost();
          ServiceSelectionState().selectedBedGardenAdditionalServices =
              selected;
          ServiceSelectionState().areaForAdditionalServices = area.toDouble();
          ServiceSelectionState().bedGardenAdditionalServicesCost = cost;
        });
      },
    );
  }

  void _saveAndNavigate() async {
    try {
      // Save all state data
      ServiceSelectionState().selectedBedGardenOption = _selectedOption;
      ServiceSelectionState().bedGardenWateringCost = _wateringCost;
      ServiceSelectionState().selectedBedGardenAdditionalServices =
          _selectedAdditionalServices;
      ServiceSelectionState().areaForAdditionalServices =
          _areaForAdditionalServices.toDouble();
      ServiceSelectionState().bedGardenAdditionalServicesCost =
          _additionalServicesCost;
      ServiceSelectionState().totalBedGardenCost = _totalCost;

      print('BedGarden navigation data saved successfully');
      print('Selected option: $_selectedOption');
      print('Total cost: $_totalCost');
      print('Additional services: $_selectedAdditionalServices');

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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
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
          ..._pricing.keys.map((option) {
            return RadioListTile<String>(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option,
                    style: TextStyle(fontFamily: 'Outfit-Light', fontSize: 14),
                  ),
                  Text(
                    '\$${(_pricing[option]!).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'Outfit-Light',
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              value: option,
              groupValue: _selectedOption,
              onChanged: (value) => _updateWateringCost(value),
              activeColor: AppColors.primaryButton,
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
          if (_selectedAdditionalServices.isNotEmpty)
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
                  ..._selectedAdditionalServices.map<Widget>((service) {
                    final name = service['service']['name'];
                    final price = _additionalServicesPricing[name] ?? 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 15,
                              fontFamily: 'Outfit',
                              color: AppColors.gray,
                            ),
                          ),
                          Text(
                            '\$${price.toStringAsFixed(2)}',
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
              ),
            ),
          Center(
            child: TextButton.icon(
              onPressed: () {
                showAdditionalServicesDialog(
                  context,
                  type: 'bed-garden',
                  disableFirstOption: outdoorBedServices.isEmpty,
                  disableSecondOption: outdoorGardenServices.isEmpty,
                  onIndoorPressed: _showIndoorBedGardenDialog,
                  onOutdoorPressed: _showOutdoorBedGardenDialog,
                );
              },
              icon: Icon(
                Icons.add,
                color: AppColors.darkGreen,
                size: screenWidth * 0.05,
              ),
              label: Text(
                "ADD ADDITIONAL SERVICES",
                style: TextStyle(
                  color: AppColors.darkGreen,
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
    );
  }
}
