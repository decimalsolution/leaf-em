import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-date-time.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class AppointmentEquipment extends StatefulWidget {
  const AppointmentEquipment({super.key});

  @override
  _AppointmentEquipmentState createState() => _AppointmentEquipmentState();
}

class _AppointmentEquipmentState extends State<AppointmentEquipment> {
  final ServiceSelectionState _state = ServiceSelectionState();
  bool _isOtherSelected = false;
  final TextEditingController _otherController = TextEditingController();

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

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
                  children: [
                    ..._state.equipmentSelections.keys.map((equipment) {
                      return CheckboxListTile(
                        title: Text(
                          equipment,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontFamily: 'Outfit-Regular',
                          ),
                        ),
                        value: _state.equipmentSelections[equipment],
                        onChanged: (bool? value) {
                          setState(() {
                            _state.equipmentSelections[equipment] =
                                value ?? false;
                          });
                        },
                        activeColor: AppColors.mediumGreen,
                        checkColor: Colors.white,
                        controlAffinity: ListTileControlAffinity.leading,
                      );
                    }).toList(),
                    CheckboxListTile(
                      title: Text(
                        'Other',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontFamily: 'Outfit-Regular',
                        ),
                      ),
                      value: _isOtherSelected,
                      onChanged: (bool? value) {
                        setState(() {
                          _isOtherSelected = value ?? false;
                          if (!_isOtherSelected) {
                            _otherController.clear();
                          }
                        });
                      },
                      activeColor: AppColors.mediumGreen,
                      checkColor: Colors.white,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    if (_isOtherSelected)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.05,
                          vertical: screenHeight * 0.01,
                        ),
                        child: TextField(
                          controller: _otherController,
                          decoration: InputDecoration(
                            hintText: 'Enter equipment or chemical name',
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                              fontFamily: 'Outfit-Regular',
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.mediumGreen,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.mediumGreen,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Outfit-Regular',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              CustomButton(
                text: 'CONTINUE',
                onPressed: () {
                  if (_isOtherSelected && _otherController.text.isNotEmpty) {
                    _state.equipmentSelections[_otherController.text] = true;
                  }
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
