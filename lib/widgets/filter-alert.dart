import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class FilterDialog extends StatefulWidget {
  final List<String> availableServices;
  final List<String> selectedServices;
  final Function(List<String>) onSave;

  const FilterDialog({
    super.key,
    required this.availableServices,
    required this.selectedServices,
    required this.onSave,
  });

  @override
  _FilterDialogState createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late List<String> tempSelectedServices;

  @override
  void initState() {
    super.initState();
    tempSelectedServices = List.from(widget.selectedServices);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return AlertDialog(
      title: Text(
        "Select Services",
        style: TextStyle(
          fontSize: 16,
          fontFamily: 'Outfit-Medium',
          color: AppColors.darkGreen,
        ),
      ),
      content: Container(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.availableServices.length,
          itemBuilder: (context, index) {
            final service = widget.availableServices[index];
            return CheckboxListTile(
              title: Text(
                service,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Light',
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
                });
              },
              activeColor: AppColors.primaryButton,
              checkColor: Colors.white,
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            "CANCEL",
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSave(tempSelectedServices);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryButton,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
            ),
          ),
          child: Text(
            "SAVE CHANGES",
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
