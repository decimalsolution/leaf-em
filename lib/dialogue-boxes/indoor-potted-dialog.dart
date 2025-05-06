import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';

void showIndoorPottedDialog({
  required BuildContext context,
  required List<String> selectedServices,
  required Map<String, double> pricing,
  required int initialPlantCount,
  required void Function(
    List<String> selectedServices,
    int plantCount,
    double cost,
  )
  onConfirm,
}) {
  List<String> tempSelectedServices = List.from(selectedServices);
  int tempNumberOfPlants = initialPlantCount;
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
          // ignore: unused_local_variable
          double dialogCost = tempSelectedServices.fold(
            0.0,
            (sum, service) => sum + (pricing[service]! * tempNumberOfPlants),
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
                          onPressed: () => Navigator.of(context).pop(),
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
                    ...pricing.keys.map((service) {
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
                            '\$${tempSelectedServices.fold(0.0, (sum, service) => sum + (pricing[service]! * tempNumberOfPlants)).toStringAsFixed(2)}',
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
                        double finalCost = tempSelectedServices.fold(
                          0.0,
                          (sum, service) =>
                              sum + (pricing[service]! * tempNumberOfPlants),
                        );
                        onConfirm(
                          tempSelectedServices,
                          tempNumberOfPlants,
                          finalCost,
                        );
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
