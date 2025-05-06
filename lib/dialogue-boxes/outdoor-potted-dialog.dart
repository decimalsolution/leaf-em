import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';

class OutdoorPottedDialogScreen extends StatefulWidget {
  final List<String> initialSelectedServices;
  final int initialNumberOfPlants;
  final Map<String, double> servicePricing;

  const OutdoorPottedDialogScreen({
    super.key,
    required this.initialSelectedServices,
    required this.initialNumberOfPlants,
    required this.servicePricing,
  });

  @override
  State<OutdoorPottedDialogScreen> createState() =>
      _OutdoorPottedDialogScreenState();
}

class _OutdoorPottedDialogScreenState extends State<OutdoorPottedDialogScreen> {
  late List<String> tempSelectedServices;
  late int tempNumberOfPlants;
  late TextEditingController plantsController;
  late double dialogCost;

  @override
  void initState() {
    super.initState();
    tempSelectedServices = List.from(widget.initialSelectedServices);
    tempNumberOfPlants = widget.initialNumberOfPlants;
    plantsController = TextEditingController(
      text: tempNumberOfPlants.toString(),
    );
    dialogCost = _calculateCost();
  }

  double _calculateCost() {
    return tempSelectedServices.fold(
      0.0,
      (sum, service) =>
          sum + (widget.servicePricing[service]! * tempNumberOfPlants),
    );
  }

  void _onConfirm() {
    Navigator.pop(context, {
      'selectedServices': tempSelectedServices,
      'numberOfPlants': tempNumberOfPlants,
      'cost': dialogCost,
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Center(
        child: Dialog(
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
                  // Title and close button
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
                        onPressed: () => Navigator.pop(context),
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

                  ...widget.servicePricing.keys.map((service) {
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
                        setState(() {
                          if (value == true) {
                            tempSelectedServices.add(service);
                          } else {
                            tempSelectedServices.remove(service);
                          }
                          dialogCost = _calculateCost();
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
                            setState(() {
                              tempNumberOfPlants = int.tryParse(value) ?? 0;
                              dialogCost = _calculateCost();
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

                  ButtonAble(text: 'CONFIRM', onPressed: _onConfirm),

                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
