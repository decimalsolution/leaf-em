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
  const BedGarden({
    super.key,
    required this.selectedItems,
    required this.onSelectionChanged,
  });

  @override
  State<BedGarden> createState() => _BedGardenState();
}

class _BedGardenState extends State<BedGarden> {
  String? _selectedOption;
  double _wateringCost = 0.0;
  // ignore: unused_field
  final double _additionalServicesCost = 0.0;
  double _totalCost = 0.0;
  double _indoorBedGardenServicesCost = 0.0;
  double _outdoorBedGardenServicesCost = 0.0;

  final Map<String, double> _pricing = {
    '1-100 Sq.ft.': 10.00,
    '101-250 Sq.ft.': 15.00,
    '250+ Sq.ft.': 20.00,
  };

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

  // ignore: unused_field
  final List<String> _selectedAdditionalServices = [];
  // ignore: unused_field
  final int _areaForAdditionalServices = 0;

  @override
  void initState() {
    super.initState();
    _selectedOption = ServiceSelectionState().selectedBedGardenOption;
    _wateringCost = _selectedOption != null ? _pricing[_selectedOption]! : 0.0;
    _indoorBedGardenServicesCost =
        ServiceSelectionState().indoorBedGardenServicesCost;
    _outdoorBedGardenServicesCost =
        ServiceSelectionState().outdoorBedGardenServicesCost;
    _totalCost =
        _wateringCost +
        _indoorBedGardenServicesCost +
        _outdoorBedGardenServicesCost;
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
      _totalCost =
          _wateringCost +
          _indoorBedGardenServicesCost +
          _outdoorBedGardenServicesCost;
      ServiceSelectionState().totalBedGardenCost = _totalCost;
    });
  }

  void _showIndoorBedGardenDialog() {
    showIndoorBedGardenDialog(
      context: context,
      selectedServices: ServiceSelectionState().selectedIndoorBedGardenServices,
      pricing: _additionalServicesPricing,
      initialArea: ServiceSelectionState().indoorBedGardenArea.toInt(),
      onConfirm: (selected, area, cost) {
        setState(() {
          ServiceSelectionState().selectedIndoorBedGardenServices = selected;
          ServiceSelectionState().indoorBedGardenArea = area.toDouble();
          ServiceSelectionState().indoorBedGardenServicesCost = cost;
          _indoorBedGardenServicesCost = cost;
          _updateTotalCost();
        });
      },
    );
  }

  void _showOutdoorBedGardenDialog() {
    showOutdoorBedGardenDialog(
      context: context,
      selectedServices:
          ServiceSelectionState().selectedOutdoorBedGardenServices,
      pricing: _additionalServicesPricing,
      initialArea: ServiceSelectionState().outdoorBedGardenArea.toInt(),
      onConfirm: (selected, area, cost) {
        setState(() {
          ServiceSelectionState().selectedOutdoorBedGardenServices = selected;
          ServiceSelectionState().outdoorBedGardenArea = area.toDouble();
          ServiceSelectionState().outdoorBedGardenServicesCost = cost;
          _outdoorBedGardenServicesCost = cost;
          _updateTotalCost();
        });
      },
    );
  }

  void _saveAndNavigate() async {
    try {
      // Save all state data
      ServiceSelectionState().selectedBedGardenOption = _selectedOption;
      ServiceSelectionState().bedGardenWateringCost = _wateringCost;
      ServiceSelectionState().totalBedGardenCost = _totalCost;

      print('BedGarden navigation data saved successfully');
      print('Selected option: $_selectedOption');
      print('Total cost: $_totalCost');
      print(
        'Indoor services: ${ServiceSelectionState().selectedIndoorBedGardenServices}',
      );
      print(
        'Outdoor services: ${ServiceSelectionState().selectedOutdoorBedGardenServices}',
      );

      // Navigate to SelectPlants screen
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const SelectPlants()));

      print('Navigation completed successfully');
    } catch (e, stackTrace) {
      print('Error during navigation: $e');
      print('Stack trace: $stackTrace');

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
          if (ServiceSelectionState()
              .selectedIndoorBedGardenServices
              .isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                "Selected Indoor Services: ${ServiceSelectionState().selectedIndoorBedGardenServices.join(', ')}",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit',
                  color: AppColors.darkGreen,
                ),
              ),
            ),
          if (ServiceSelectionState()
              .selectedOutdoorBedGardenServices
              .isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                "Selected Outdoor Services: ${ServiceSelectionState().selectedOutdoorBedGardenServices.join(', ')}",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit',
                  color: AppColors.darkGreen,
                ),
              ),
            ),
          SizedBox(height: screenHeight * 0.03),
          Center(
            child: TextButton.icon(
              onPressed: () {
                showAdditionalServicesDialog(
                  context,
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
