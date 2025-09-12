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
    barrierDismissible: false,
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
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 6,
            backgroundColor: Colors.transparent,
            child: Container(
              width: screenWidth * 0.9,
              constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Compact Header Section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.045),
                    decoration: BoxDecoration(
                      color: AppColors.mediumGreen.withOpacity(0.05),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.mediumGreen,
                                    AppColors.lightGreen,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.mediumGreen.withOpacity(
                                      0.3,
                                    ),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.eco_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => Navigator.of(context).pop(),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.gray.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: AppColors.gray,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Outfit-Bold',
                            color: AppColors.darkGreen,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: 'Outfit',
                            color: AppColors.gray,
                            height: 1.3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Compact Content Section
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(screenWidth * 0.045),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Compact Services Selection Header
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Icon(
                                  Icons.checklist_rounded,
                                  color: AppColors.mediumGreen,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Available Services',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-SemiBold',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Compact Services List
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.cream.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              children:
                                  allServices.asMap().entries.map((entry) {
                                    int idx = entry.key;
                                    var service = entry.value;
                                    bool isSelected = tempSelectedServices.any(
                                      (selectedService) =>
                                          selectedService['service']['_id'] ==
                                          service['service']['_id'],
                                    );

                                    return Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          setDialogState(() {
                                            if (isSelected) {
                                              // Remove by ID instead of object reference
                                              tempSelectedServices.removeWhere(
                                                (selectedService) =>
                                                    selectedService['service']['_id'] ==
                                                    service['service']['_id'],
                                              );
                                            } else {
                                              tempSelectedServices.add(service);
                                            }
                                          });
                                        },
                                        borderRadius: BorderRadius.vertical(
                                          top:
                                              idx == 0
                                                  ? const Radius.circular(10)
                                                  : Radius.zero,
                                          bottom:
                                              idx == allServices.length - 1
                                                  ? const Radius.circular(10)
                                                  : Radius.zero,
                                        ),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: screenWidth * 0.035,
                                            vertical: screenHeight * 0.012,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                isSelected
                                                    ? AppColors.lightGreen
                                                        .withOpacity(0.1)
                                                    : Colors.transparent,
                                            borderRadius: BorderRadius.vertical(
                                              top:
                                                  idx == 0
                                                      ? const Radius.circular(
                                                        10,
                                                      )
                                                      : Radius.zero,
                                              bottom:
                                                  idx == allServices.length - 1
                                                      ? const Radius.circular(
                                                        10,
                                                      )
                                                      : Radius.zero,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              // Compact Custom Checkbox
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 200,
                                                ),
                                                width: 18,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  color:
                                                      isSelected
                                                          ? AppColors
                                                              .mediumGreen
                                                          : Colors.transparent,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color:
                                                        isSelected
                                                            ? AppColors
                                                                .mediumGreen
                                                            : AppColors.gray
                                                                .withOpacity(
                                                                  0.5,
                                                                ),
                                                    width: 2,
                                                  ),
                                                ),
                                                child:
                                                    isSelected
                                                        ? Icon(
                                                          Icons.check,
                                                          size: 10,
                                                          color: Colors.white,
                                                        )
                                                        : null,
                                              ),
                                              const SizedBox(width: 12),

                                              // Compact Service Details
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      StringUtils.capitalizeWords(
                                                        service['service']['name'],
                                                      ),
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'Outfit-Medium',
                                                        fontSize: 14,
                                                        color:
                                                            isSelected
                                                                ? AppColors
                                                                    .darkGreen
                                                                : Colors
                                                                    .black87,
                                                      ),
                                                    ),
                                                    Text(
                                                      '\$${(service['rate'] ?? 0.0).toStringAsFixed(2)} per $inputUnit',
                                                      style: TextStyle(
                                                        fontFamily: 'Outfit',
                                                        fontSize: 11,
                                                        color: AppColors.gray,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Compact Number Input
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Icon(
                                  Icons.numbers,
                                  color: AppColors.mediumGreen,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                inputLabel,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-SemiBold',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 3,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: countController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Number of $inputUnit',
                                labelStyle: TextStyle(
                                  fontFamily: 'Outfit',
                                  color: AppColors.gray,
                                  fontSize: 12,
                                ),
                                hintText: 'Enter quantity',
                                hintStyle: TextStyle(
                                  fontFamily: 'Outfit',
                                  color: AppColors.gray.withOpacity(0.6),
                                  fontSize: 12,
                                ),
                                filled: true,
                                fillColor: AppColors.cream.withOpacity(0.3),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppColors.gray.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppColors.mediumGreen,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                              ),
                              onChanged: (value) {
                                setDialogState(() {
                                  tempCount = int.tryParse(value) ?? 0;
                                });
                              },
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Compact Total Display
                          if (tempSelectedServices.isNotEmpty && tempCount > 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mediumGreen,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.mediumGreen.withOpacity(
                                      0.25,
                                    ),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total Cost',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontFamily: 'Outfit-Medium',
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '\$${dialogCost.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontFamily: 'Outfit-Bold',
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Compact Bottom Action Section
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      screenWidth * 0.045,
                      screenWidth * 0.03,
                      screenWidth * 0.045,
                      screenWidth * 0.045,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cream.withOpacity(0.2),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Compact Cancel Button
                        SizedBox(
                          width: screenWidth * 0.25,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Compact Confirm Button
                        SizedBox(
                          width: screenWidth * 0.35,
                          child: ElevatedButton(
                            onPressed:
                                tempCount == 0 || tempSelectedServices.isEmpty
                                    ? null
                                    : () {
                                      double finalCost = tempSelectedServices
                                          .fold(
                                            0.0,
                                            (sum, service) =>
                                                sum +
                                                ((service['rate'] ?? 0.0) *
                                                    tempCount),
                                          );
                                      onConfirm(
                                        tempSelectedServices,
                                        tempCount,
                                        finalCost,
                                      );
                                      Navigator.of(context).pop();
                                    },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  tempCount == 0 || tempSelectedServices.isEmpty
                                      ? AppColors.gray.withOpacity(0.3)
                                      : AppColors.mediumGreen,
                              foregroundColor: Colors.white,
                              elevation:
                                  tempCount == 0 || tempSelectedServices.isEmpty
                                      ? 0
                                      : 2,
                              shadowColor: AppColors.mediumGreen.withOpacity(
                                0.2,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Text(
                              'Confirm',
                              style: TextStyle(
                                fontFamily: 'Outfit-SemiBold',
                                fontSize: 13,
                                color:
                                    tempCount == 0 ||
                                            tempSelectedServices.isEmpty
                                        ? AppColors.gray
                                        : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
