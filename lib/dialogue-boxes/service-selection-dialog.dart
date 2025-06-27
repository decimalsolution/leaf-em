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
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 8,
            backgroundColor: Colors.transparent,
            child: Container(
              width: screenWidth * 0.9,
              constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.06),
                    decoration: BoxDecoration(
                      color: AppColors.mediumGreen.withOpacity(0.05),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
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
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.eco_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => Navigator.of(context).pop(),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.gray.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: AppColors.gray,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Outfit-Bold',
                            color: AppColors.darkGreen,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit',
                            color: AppColors.gray,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Content Section
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(screenWidth * 0.06),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Services Selection Header
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.checklist_rounded,
                                  color: AppColors.mediumGreen,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Available Services',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-SemiBold',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Services List
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.cream.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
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
                                    bool isSelected = tempSelectedServices
                                        .contains(service);

                                    return Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          setDialogState(() {
                                            if (isSelected) {
                                              tempSelectedServices.remove(
                                                service,
                                              );
                                            } else {
                                              tempSelectedServices.add(service);
                                            }
                                          });
                                        },
                                        borderRadius: BorderRadius.vertical(
                                          top:
                                              idx == 0
                                                  ? const Radius.circular(12)
                                                  : Radius.zero,
                                          bottom:
                                              idx == allServices.length - 1
                                                  ? const Radius.circular(12)
                                                  : Radius.zero,
                                        ),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: screenWidth * 0.04,
                                            vertical: screenHeight * 0.015,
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
                                                        12,
                                                      )
                                                      : Radius.zero,
                                              bottom:
                                                  idx == allServices.length - 1
                                                      ? const Radius.circular(
                                                        12,
                                                      )
                                                      : Radius.zero,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              // Custom Checkbox
                                              AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 200,
                                                ),
                                                width: 20,
                                                height: 20,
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
                                                          size: 12,
                                                          color: Colors.white,
                                                        )
                                                        : null,
                                              ),
                                              const SizedBox(width: 16),

                                              // Service Details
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
                                                        fontSize: 15,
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
                                                        fontSize: 12,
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

                          const SizedBox(height: 24),

                          // Input Section
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.format_list_numbered_rounded,
                                  color: AppColors.mediumGreen,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                inputLabel,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-SemiBold',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Input Field
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: countController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Number of $inputUnit',
                                labelStyle: TextStyle(
                                  fontFamily: 'Outfit',
                                  color: AppColors.gray,
                                  fontSize: 14,
                                ),
                                hintText: 'Enter quantity',
                                hintStyle: TextStyle(
                                  fontFamily: 'Outfit',
                                  color: AppColors.gray.withOpacity(0.6),
                                  fontSize: 14,
                                ),
                                filled: true,
                                fillColor: AppColors.cream.withOpacity(0.3),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.gray.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.mediumGreen,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                              ),
                              onChanged: (value) {
                                setDialogState(() {
                                  tempCount = int.tryParse(value) ?? 0;
                                });
                              },
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Simple Total Display
                          if (tempSelectedServices.isNotEmpty && tempCount > 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 20,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mediumGreen,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.mediumGreen.withOpacity(
                                      0.25,
                                    ),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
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
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    '\$${dialogCost.toStringAsFixed(2)}',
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
                    ),
                  ),

                  // Bottom Action Section
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      screenWidth * 0.06,
                      screenWidth * 0.04,
                      screenWidth * 0.06,
                      screenWidth * 0.06,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cream.withOpacity(0.2),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Cancel Button
                        SizedBox(
                          width: screenWidth * 0.25,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Confirm Button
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
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Confirm',
                              style: TextStyle(
                                fontFamily: 'Outfit-SemiBold',
                                fontSize: 14,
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
