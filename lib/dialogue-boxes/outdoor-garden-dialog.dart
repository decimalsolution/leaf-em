import 'package:flutter/material.dart';
import 'package:leaf_em/dialogue-boxes/service-selection-dialog.dart';

void showOutdoorGardenDialog({
  required BuildContext context,
  required List<dynamic> selectedServices,
  required List<dynamic> allServices,
  required int initialArea,
  required void Function(List<dynamic> selectedServices, int area, double cost)
  onConfirm,
}) {
  showServiceSelectionDialog(
    context: context,
    title: 'Outdoor Garden',
    description: 'Please select services that your bed garden needs',
    inputLabel: 'Enter area in sq. ft.',
    inputUnit: 'area',
    selectedServices: selectedServices,
    allServices: allServices,
    initialCount: initialArea,
    onConfirm: onConfirm,
  );
}
