import 'package:flutter/material.dart';
import 'package:leaf_em/dialogue-boxes/service-selection-dialog.dart';

void showOutdoorPottedDialog({
  required BuildContext context,
  required List<dynamic> selectedServices,
  required List<dynamic> allServices,
  required int initialPlantCount,
  required void Function(
    List<dynamic> selectedServices,
    int plantCount,
    double cost,
  )
  onConfirm,
}) {
  showServiceSelectionDialog(
    context: context,
    title: 'Outdoor Potted',
    description: 'Please select services that your plants need',
    inputLabel: 'Enter no. of plants',
    inputUnit: 'number of plants',
    selectedServices: selectedServices,
    allServices: allServices,
    initialCount: initialPlantCount,
    onConfirm: onConfirm,
  );
}
