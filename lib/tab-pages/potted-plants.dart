import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/addtional-services-dialog.dart';
import 'package:leaf_em/dialogue-boxes/indoor-potted-dialog.dart';
import 'package:leaf_em/dialogue-boxes/outdoor-potted-dialog.dart';
// import 'package:leaf_em/parent-pages/appointment-screens/appointment-equipment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-plants.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class PottedPlants extends StatefulWidget {
  final List<String> selectedItems;
  final ValueChanged<List<String>> onSelectionChanged;
  const PottedPlants({
    super.key,
    required this.selectedItems,
    required this.onSelectionChanged,
  });

  @override
  State<PottedPlants> createState() => _PottedPlantsState();
}

class _PottedPlantsState extends State<PottedPlants> {
  String? _selectedOption;
  double _wateringCost = 0.0;
  double _indoorPottedServicesCost = 0.0;
  double _outdoorPottedServicesCost = 0.0;
  double _totalCost = 0.0;

  final Map<String, double> _pricing = {
    '1-5 Plants': 10.00,
    '6-10 Plants': 15.00,
    '11-20 Plants': 20.00,
    '21-40 Plants': 30.00,
    '41 And More': 35.00,
    'Boarding At Sitter\'s Home': 15.00,
  };

  final Map<String, double> _additionalServicesPricing = {
    'Trim/Prune': 2.00,
    'Mist': 0.50,
    'Pest Control': 3.00,
    'Repotting': 5.00,
    'Consultation': 10.00,
    'Fertilize': 2.50,
    'Dust Leaves': 1.50,
    'Propagation': 4.00,
  };
  // ignore: unused_field
  final List<String> _selectedAdditionalServices = [];
  // ignore: unused_field
  final int _numberOfPlantsForAdditionalServices = 0;

  @override
  void initState() {
    super.initState();
    _selectedOption = ServiceSelectionState().selectedPottedPlantOption;
    _wateringCost = _selectedOption != null ? _pricing[_selectedOption]! : 0.0;
    _indoorPottedServicesCost =
        ServiceSelectionState().indoorPottedServicesCost;
    _outdoorPottedServicesCost =
        ServiceSelectionState().outdoorPottedServicesCost;
    _totalCost =
        _wateringCost + _indoorPottedServicesCost + _outdoorPottedServicesCost;
  }

  void _updateWateringCost(String? option) {
    setState(() {
      _selectedOption = option;
      _wateringCost = option != null ? _pricing[option]! : 0.0;
      _totalCost =
          _wateringCost +
          _indoorPottedServicesCost +
          _outdoorPottedServicesCost;
      ServiceSelectionState().selectedPottedPlantOption = option;
      ServiceSelectionState().wateringCost = _wateringCost;
    });
  }

  void _updateTotalCost() {
    setState(() {
      _totalCost =
          _wateringCost +
          _indoorPottedServicesCost +
          _outdoorPottedServicesCost;
      ServiceSelectionState().totalPottedCost = _totalCost;
    });
  }

  void _showIndoorPottedDialog() {
    showIndoorPottedDialog(
      context: context,
      selectedServices: ServiceSelectionState().selectedIndoorPottedServices,
      pricing: _additionalServicesPricing,
      initialPlantCount: ServiceSelectionState().numberOfIndoorPlants,
      onConfirm: (selected, count, cost) {
        setState(() {
          ServiceSelectionState().selectedIndoorPottedServices = selected;
          ServiceSelectionState().numberOfIndoorPlants = count;
          ServiceSelectionState().indoorPottedServicesCost = cost;
          _indoorPottedServicesCost = cost;
          _updateTotalCost();
        });
      },
    );
  }

  void _showOutdoorPottedDialog() {
    showOutdoorPottedDialog(
      context: context,
      selectedServices: ServiceSelectionState().selectedOutdoorPottedServices,
      servicePricing: _additionalServicesPricing,
      initialPlantCount: ServiceSelectionState().numberOfOutdoorPlants,
      onConfirm: (selected, count, cost) {
        setState(() {
          ServiceSelectionState().selectedOutdoorPottedServices = selected;
          ServiceSelectionState().numberOfOutdoorPlants = count;
          ServiceSelectionState().outdoorPottedServicesCost = cost;
          _outdoorPottedServicesCost = cost;
          _updateTotalCost();
        });
      },
    );
  }

  void _saveAndNavigate() async {
    try {
      // Save all state data
      ServiceSelectionState().selectedPottedPlantOption = _selectedOption;
      ServiceSelectionState().wateringCost = _wateringCost;
      ServiceSelectionState().totalPottedCost = _totalCost;

      print('Navigation data saved successfully');
      print('Selected option: $_selectedOption');
      print('Total cost: $_totalCost');
      print(
        'Indoor services: ${ServiceSelectionState().selectedIndoorPottedServices}',
      );
      print(
        'Outdoor services: ${ServiceSelectionState().selectedOutdoorPottedServices}',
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
            "Select No. of Plants:",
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
          if (ServiceSelectionState().selectedIndoorPottedServices.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                "Selected Indoor Services: ${ServiceSelectionState().selectedIndoorPottedServices.join(', ')}",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit',
                  color: AppColors.darkGreen,
                ),
              ),
            ),
          if (ServiceSelectionState().selectedOutdoorPottedServices.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                "Selected Outdoor Services: ${ServiceSelectionState().selectedOutdoorPottedServices.join(', ')}",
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
                  onIndoorPressed: _showIndoorPottedDialog,
                  onOutdoorPressed: _showOutdoorPottedDialog,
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
