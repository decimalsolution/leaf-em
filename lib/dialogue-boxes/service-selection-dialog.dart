import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';

void showServiceSelectionDialog({
  required BuildContext context,
  required String title,
  required String description,
  required String inputLabel,
  required String inputUnit,
  required List<dynamic> selectedServices,
  required List<dynamic> allServices,
  required int initialCount,
  required void Function(List<dynamic> selectedServices, int count, double cost)
  onConfirm,
}) {
  List<dynamic> tempSelectedServices = List.from(selectedServices);
  int tempCount = initialCount;
  TextEditingController countController = TextEditingController(
    text: tempCount.toString(),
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
            (sum, service) => sum + ((service['rate'] ?? 0.0) * tempCount),
          );
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.04),
            ),
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.07),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 22,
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
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.025),
                    ...allServices.map((service) {
                      int idx = allServices.indexOf(service);
                      return Column(
                        children: [
                          CheckboxListTile(
                            title: Text(
                              StringUtils.capitalizeWords(
                                service['service']['name'],
                              ),
                              style: const TextStyle(
                                fontFamily: 'Outfit-Medium',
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
                            contentPadding: EdgeInsets.zero,
                          ),
                          if (idx != allServices.length - 1)
                            Divider(
                              height: 1,
                              color: AppColors.gray.withOpacity(0.2),
                            ),
                        ],
                      );
                    }),
                    SizedBox(height: screenHeight * 0.025),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: countController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontFamily: 'Outfit-Medium'),
                            decoration: InputDecoration(
                              labelText: inputLabel,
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
                                tempCount = int.tryParse(value) ?? 0;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.03),
                        Container(
                          padding: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.02,
                            horizontal: screenWidth * 0.045,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkGreen,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.darkGreen.withOpacity(0.15),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Total',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontFamily: 'Outfit-Light',
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '\$${tempSelectedServices.fold(0.0, (sum, service) => sum + ((service['rate'] ?? 0.0) * tempCount)).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.04),
                    ButtonAble(
                      backgroundColor:
                          tempCount == 0 || tempSelectedServices.isEmpty
                              ? Colors.grey[400]
                              : AppColors.darkGreen,
                      textColor:
                          tempCount == 0 || tempSelectedServices.isEmpty
                              ? Colors.grey[600]
                              : Colors.white,
                      text: 'CONFIRM',
                      borderRadius: 12,
                      onPressed: () {
                        if (tempSelectedServices.isEmpty || tempCount == 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Please select a service and enter a $inputUnit',
                              ),
                            ),
                          );
                          return;
                        }
                        double finalCost = tempSelectedServices.fold(
                          0.0,
                          (sum, service) =>
                              sum + ((service['rate'] ?? 0.0) * tempCount),
                        );
                        onConfirm(tempSelectedServices, tempCount, finalCost);
                        Navigator.of(context).pop();
                      },
                    ),
                    SizedBox(height: screenHeight * 0.01),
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
