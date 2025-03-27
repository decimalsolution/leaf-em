import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-equipment.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';

class PottedPlants extends StatefulWidget {
  const PottedPlants({super.key});

  @override
  State<PottedPlants> createState() => _PottedPlantsState();
}

class _PottedPlantsState extends State<PottedPlants> {
  String? _selectedOption;
  double _wateringCost = 0.0;
  double _additionalServicesCost = 0.0;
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
  List<String> _selectedAdditionalServices = [];
  int _numberOfPlantsForAdditionalServices = 0;
  void _updateWateringCost(String? option) {
    setState(() {
      _selectedOption = option;
      _wateringCost = option != null ? _pricing[option]! : 0.0;
      _updateTotalCost();
    });
  }

  void _updateTotalCost() {
    setState(() {
      _totalCost = _wateringCost + _additionalServicesCost;
    });
  }

  void _showAdditionalServicesDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.01),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: Icon(Icons.close, size: screenWidth * 0.05),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _showIndoorPottedDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mediumGreen,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "INDOOR POTTED",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _showOutdoorPottedDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mediumGreen,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "OUTDOOR POTTED",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showIndoorPottedDialog() {
    List<String> tempSelectedServices = List.from(_selectedAdditionalServices);
    int tempNumberOfPlants = _numberOfPlantsForAdditionalServices;
    TextEditingController plantsController = TextEditingController(
      text: tempNumberOfPlants.toString(),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            double dialogCost = tempSelectedServices.fold(
              0.0,
              (sum, service) =>
                  sum +
                  (_additionalServicesPricing[service]! * tempNumberOfPlants),
            );
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Indoor Potted",
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: 'Outfit-Bold',
                              color: Colors.black,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
                      ),
                      Text(
                        "Please select services that your plants need",
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Light',
                          color: AppColors.gray,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      ..._additionalServicesPricing.keys.map((service) {
                        return CheckboxListTile(
                          title: Text(
                            service,
                            style: const TextStyle(
                              fontFamily: 'Outfit-Light',
                              fontSize: 16,
                            ),
                          ),
                          value: tempSelectedServices.contains(service),
                          onChanged: (bool? value) {
                            setDialogState(() {
                              if (value == true) {
                                tempSelectedServices.add(service);
                              } else {
                                tempSelectedServices.remove(service);
                              }
                              dialogCost = tempSelectedServices.fold(
                                0.0,
                                (sum, service) =>
                                    sum +
                                    (_additionalServicesPricing[service]! *
                                        tempNumberOfPlants),
                              );
                            });
                          },
                          activeColor: AppColors.mediumGreen,
                        );
                      }).toList(),
                      SizedBox(height: screenHeight * 0.02),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: plantsController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "Enter no. of plants",
                                labelStyle: const TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                setDialogState(() {
                                  tempNumberOfPlants = int.tryParse(value) ?? 0;
                                  dialogCost = tempSelectedServices.fold(
                                    0.0,
                                    (sum, service) =>
                                        sum +
                                        (_additionalServicesPricing[service]! *
                                            tempNumberOfPlants),
                                  );
                                });
                              },
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Container(
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.015,
                              horizontal: screenWidth * 0.03,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.darkGreen,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '\$${dialogCost.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      ButtonAble(
                        text: 'CONFIRM',
                        onPressed: () {
                          setState(() {
                            _selectedAdditionalServices = tempSelectedServices;
                            _numberOfPlantsForAdditionalServices =
                                tempNumberOfPlants;
                            _additionalServicesCost = dialogCost;
                            _updateTotalCost();
                          });
                          Navigator.of(context).pop();
                        },
                      ),
                      SizedBox(height: screenHeight * 0.02),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showOutdoorPottedDialog() {
    List<String> tempSelectedServices = List.from(_selectedAdditionalServices);
    int tempNumberOfPlants = _numberOfPlantsForAdditionalServices;
    TextEditingController plantsController = TextEditingController(
      text: tempNumberOfPlants.toString(),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            double dialogCost = tempSelectedServices.fold(
              0.0,
              (sum, service) =>
                  sum +
                  (_additionalServicesPricing[service]! * tempNumberOfPlants),
            );

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Outdoor Potted",
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: 'Outfit-Bold',
                              color: Colors.black,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
                      ),
                      Text(
                        "Please select services that your plants need",
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Light',
                          color: AppColors.gray,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      ..._additionalServicesPricing.keys.map((service) {
                        return CheckboxListTile(
                          title: Text(
                            service,
                            style: const TextStyle(
                              fontFamily: 'Outfit-Light',
                              fontSize: 16,
                            ),
                          ),
                          value: tempSelectedServices.contains(service),
                          onChanged: (bool? value) {
                            setDialogState(() {
                              if (value == true) {
                                tempSelectedServices.add(service);
                              } else {
                                tempSelectedServices.remove(service);
                              }
                              dialogCost = tempSelectedServices.fold(
                                0.0,
                                (sum, service) =>
                                    sum +
                                    (_additionalServicesPricing[service]! *
                                        tempNumberOfPlants),
                              );
                            });
                          },
                          activeColor: AppColors.mediumGreen,
                        );
                      }).toList(),
                      SizedBox(height: screenHeight * 0.02),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              style: const TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                              ),
                              controller: plantsController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "Enter no. of plants",
                                labelStyle: const TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                setDialogState(() {
                                  tempNumberOfPlants = int.tryParse(value) ?? 0;
                                  dialogCost = tempSelectedServices.fold(
                                    0.0,
                                    (sum, service) =>
                                        sum +
                                        (_additionalServicesPricing[service]! *
                                            tempNumberOfPlants),
                                  );
                                });
                              },
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Container(
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.015,
                              horizontal: screenWidth * 0.03,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.darkGreen,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '\$${dialogCost.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      ButtonAble(
                        text: 'CONFIRM',
                        onPressed: () {
                          setState(() {
                            _selectedAdditionalServices = tempSelectedServices;
                            _numberOfPlantsForAdditionalServices =
                                tempNumberOfPlants;
                            _additionalServicesCost = dialogCost;
                            _updateTotalCost();
                          });
                          Navigator.of(context).pop();
                        },
                      ),
                      SizedBox(height: screenHeight * 0.02),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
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
          }).toList(),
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
          SizedBox(height: screenHeight * 0.03),
          Center(
            child: TextButton.icon(
              onPressed: _showAdditionalServicesDialog,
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
            onPressed:
                _selectedOption == null
                    ? null
                    : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AppointmentEquipment(),
                        ),
                      );
                    },
          ),
          SizedBox(height: screenHeight * 0.02),
        ],
      ),
    );
  }
}
