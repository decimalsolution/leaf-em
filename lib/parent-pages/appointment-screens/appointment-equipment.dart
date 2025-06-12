import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-date-time.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/services/chemical_equipment_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class AppointmentEquipment extends StatefulWidget {
  const AppointmentEquipment({super.key});

  @override
  _AppointmentEquipmentState createState() => _AppointmentEquipmentState();
}

class _AppointmentEquipmentState extends State<AppointmentEquipment> {
  Map<String, dynamic> _equipmentSelections = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchChemicalEquipments();
  }

  Future<void> _fetchChemicalEquipments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final service = ChemicalEquipmentService();
    final result = await service.fetchChemicalEquipments();
    if (result['success'] == true && result['data'] is List) {
      final List<dynamic> items = result['data'];
      print('items: $items');
      setState(() {
        _equipmentSelections = {
          for (var item in items)
            (item is String ? item : (item['_id'] ?? '').toString()): {
              ...item,
              'selected': ServiceSelectionState().selectedChemicalEquipment
                  .contains(
                    (item is String ? item : (item['_id'] ?? '').toString()),
                  ),
            },
        };
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Failed to load equipment.';
        _isLoading = false;
      });
    }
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
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'EQUIPMENT/CHEMICALS',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.lightGreen,
                      fontFamily: 'Unbounded-Bold',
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
                child:
                    _isLoading
                        ? Center(child: CircularProgressIndicator())
                        : _errorMessage != null
                        ? Center(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red),
                          ),
                        )
                        : ListView(
                          children:
                              _equipmentSelections.keys.map((equipment) {
                                return ListTileTheme(
                                  horizontalTitleGap: 0,
                                  contentPadding: EdgeInsets.zero,
                                  child: CheckboxListTile(
                                    dense: true,
                                    checkboxScaleFactor: 0.8,
                                    title: Text(
                                      _equipmentSelections[equipment]['name'] ??
                                          '',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Regular',
                                      ),
                                    ),
                                    value:
                                        _equipmentSelections[equipment]['selected'] ??
                                        false,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        _equipmentSelections[equipment] = {
                                          ..._equipmentSelections[equipment],
                                          'selected': value ?? false,
                                        };
                                      });
                                    },
                                    activeColor: AppColors.mediumGreen,
                                    checkColor: Colors.white,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                  ),
                                );
                              }).toList(),
                        ),
              ),
              CustomButton(
                text: 'CONTINUE',
                onPressed: () {
                  // Store selected equipment objects
                  final selectedEquipment =
                      _equipmentSelections.entries
                          .where((entry) => entry.value['selected'] == true)
                          .map((entry) => entry.value)
                          .toList();
                  ServiceSelectionState().selectedChemicalEquipment =
                      selectedEquipment;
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
