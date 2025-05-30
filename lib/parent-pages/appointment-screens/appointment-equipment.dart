import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-date-time.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class AppointmentEquipment extends StatefulWidget {
  const AppointmentEquipment({super.key});

  @override
  _AppointmentEquipmentState createState() => _AppointmentEquipmentState();
}

class _AppointmentEquipmentState extends State<AppointmentEquipment> {
  final Map<String, bool> _equipmentSelections = {
    'Watering Can': false,
    'Plant Mister': false,
    'Pruning Shears': false,
    'Garden Gloves': false,
    'Trowel': false,
    'Plant Stakes': false,
    'Fertilizer': false,
    'Pesticides': false,
    'Fungicides': false,
    'Potting Soil': false,
  };

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      //   elevation: 0,
      //   automaticallyImplyLeading: false,
      //   titleSpacing: screenWidth * -0.03,
      //   leading: IconButton(
      //     icon: Icon(Icons.arrow_back_ios, color: AppColors.mediumGreen),
      //     onPressed: () => Navigator.pop(context),
      //   ),
      //   title: Text(
      //     "Equipment",
      //     style: TextStyle(
      //       color: AppColors.mediumGreen,
      //       fontSize: 24,
      //       fontFamily: 'Unbounded-Bold',
      //     ),
      //   ),
      // ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Equipment/Chemicals',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.lightGreen,
                      fontFamily: 'Unbounded-Medium',
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              ProgressDivider(currentStep: 4, totalSteps: 6),
              SizedBox(height: screenHeight * 0.02),
              Text(
                "Please select any equipment you have on hand that your sitter can use",
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
              SizedBox(height: screenHeight * 0.015),
              Expanded(
                child: ListView(
                  children:
                      _equipmentSelections.keys.map((equipment) {
                        return CheckboxListTile(
                          title: Text(
                            equipment,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontFamily: 'Outfit-Regular',
                            ),
                          ),
                          value: _equipmentSelections[equipment],
                          onChanged: (bool? value) {
                            setState(() {
                              _equipmentSelections[equipment] = value ?? false;
                            });
                          },
                          activeColor: AppColors.mediumGreen,
                          checkColor: Colors.white,
                          controlAffinity: ListTileControlAffinity.leading,
                        );
                      }).toList(),
                ),
              ),
              CustomButton(
                text: 'CONTINUE',
                onPressed: () {
                  // List<String> selectedEquipment =
                  //       _equipmentSelections.entries
                  //           .where((entry) => entry.value)
                  //           .map((entry) => entry.key)
                  //           .toList();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AppointmentDateTime(),
                    ),
                  );
                },
              ),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}
