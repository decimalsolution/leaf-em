import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';

void showIndoorBedGardenDialog({
  required BuildContext context,
  required List<String> selectedServices,
  required Map<String, double> pricing,
  required int initialArea,
  required void Function(List<String> selectedServices, int area, double cost)
  onConfirm,
}) {
  List<String> tempSelectedServices = List.from(selectedServices);
  int tempArea = initialArea;
  TextEditingController areaController = TextEditingController(
    text: tempArea.toString(),
  );
  String? areaError;

  // Example icons for services (customize as needed)
  final Map<String, IconData> serviceIcons = {
    for (var s in pricing.keys) s: Icons.local_florist,
  };

  showDialog(
    context: context,
    builder: (BuildContext context) {
      final screenWidth = MediaQuery.of(context).size.width;
      final screenHeight = MediaQuery.of(context).size.height;
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) {
          double dialogCost = tempSelectedServices.fold(
            0.0,
            (sum, service) => sum + (pricing[service]! * tempArea),
          );
          bool isAreaValid = tempArea > 0;
          bool isServiceSelected = tempSelectedServices.isNotEmpty;
          bool canConfirm = isAreaValid && isServiceSelected;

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
                          "Indoor Bed Garden",
                          style: TextStyle(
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
                    const SizedBox(height: 4),
                    Text(
                      "Please select services that your bed garden needs",
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Outfit-Light',
                        color: AppColors.gray,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      "Services",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          pricing.keys.map((service) {
                            return ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    serviceIcons[service],
                                    size: 18,
                                    color: AppColors.mediumGreen,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    service,
                                    style: const TextStyle(
                                      fontFamily: 'Outfit-Light',
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                              selected: tempSelectedServices.contains(service),
                              onSelected: (bool selected) {
                                setDialogState(() {
                                  if (selected) {
                                    tempSelectedServices.add(service);
                                  } else {
                                    tempSelectedServices.remove(service);
                                  }
                                });
                              },
                              selectedColor: AppColors.mediumGreen.withOpacity(
                                0.2,
                              ),
                              backgroundColor: Colors.grey[100],
                              labelStyle: TextStyle(
                                color:
                                    tempSelectedServices.contains(service)
                                        ? AppColors.darkGreen
                                        : Colors.black,
                              ),
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Divider(),
                    const SizedBox(height: 10),
                    Text(
                      "Area",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: areaController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: "Enter area",
                              labelStyle: const TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                              suffixText: "sq. ft.",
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
                              errorText: areaError,
                            ),
                            onChanged: (value) {
                              setDialogState(() {
                                int? parsed = int.tryParse(value);
                                if (parsed == null || parsed <= 0) {
                                  areaError = "Please enter a valid area";
                                  tempArea = 0;
                                } else {
                                  areaError = null;
                                  tempArea = parsed;
                                }
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Divider(),
                    const SizedBox(height: 10),
                    Text(
                      "Summary",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      color: AppColors.mediumGreen.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...tempSelectedServices.map(
                              (service) => Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    service,
                                    style: const TextStyle(
                                      fontFamily: 'Outfit-Light',
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    '	x $tempArea = '
                                    '	${(pricing[service]! * tempArea).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontFamily: 'Outfit-Light',
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (tempSelectedServices.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Divider(),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Total",
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 17,
                                  ),
                                ),
                                Text(
                                  ' 24${dialogCost.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ButtonAble(
                        text: 'CONFIRM',
                        onPressed:
                            canConfirm
                                ? () {
                                  double finalCost = tempSelectedServices.fold(
                                    0.0,
                                    (sum, service) =>
                                        sum + (pricing[service]! * tempArea),
                                  );
                                  onConfirm(
                                    tempSelectedServices,
                                    tempArea,
                                    finalCost,
                                  );
                                  Navigator.of(context).pop();
                                }
                                : null,
                      ),
                    ),
                    const SizedBox(height: 10),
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
