import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/filter-alert.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  bool hasValue = true;
  double _currentRangeStart = 0;
  double _currentRangeEnd = 5;
  List<String> selectedServices = [];
  String selectedLocation = "Location";
  final List<String> availableServices = [
    "Propagation",
    "Frost Prep - Beds",
    "Frost Prep - Gardens",
    "Frost Prep - Potted",
    "Consultation",
    "Pest Control",
    "Harvesting",
    "Chemical Treatment",
  ];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: screenHeight * 0.7,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(screenWidth * 0.05),
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: 10,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Filter",
                  style: TextStyle(
                    color: AppColors.mediumGreen,
                    fontSize: 24,
                    fontFamily: 'Unbounded-Bold',
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: screenWidth * 0.06),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(screenWidth * 0.03),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Location",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Light',
                      color: AppColors.neutralGray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  DropdownButtonHideUnderline(
                    child: DropdownButtonFormField<String>(
                      icon: const Icon(Icons.keyboard_arrow_down_sharp),
                      iconSize: screenWidth * 0.06,
                      padding: EdgeInsets.all(screenWidth * 0.001),
                      menuMaxHeight: screenHeight * 0.2,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      decoration: InputDecoration(
                        disabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.green.shade900),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.green.shade900),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.green.shade900),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.green.shade900),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.03,
                          vertical: screenHeight * 0.01,
                        ),
                      ),
                      hint: Text(
                        selectedLocation,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Light',
                          color: AppColors.gray,
                        ),
                      ),
                      items:
                          hasValue
                              ? [
                                DropdownMenuItem(
                                  value: "Location 1",
                                  child: Text(
                                    "Location 1",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Light',
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: "Location 2",
                                  child: Text(
                                    "Location 2",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Light',
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: "Location 3",
                                  child: Text(
                                    "Location 3",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Light',
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ]
                              : [
                                DropdownMenuItem(
                                  value: "There's Nothing to show!",
                                  child: Text(
                                    "There's Nothing to show!",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Light',
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                      onChanged: (value) {
                        setState(() {
                          selectedLocation = value ?? "Location";
                        });
                      },
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    "Rating",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Light',
                      color: AppColors.neutralGray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  RangeSlider(
                    activeColor: Colors.green.shade900,
                    inactiveColor: Colors.grey.shade300,
                    values: RangeValues(_currentRangeStart, _currentRangeEnd),
                    min: 0,
                    max: 5,
                    divisions: 5,
                    labels: RangeLabels(
                      _currentRangeStart.toString(),
                      _currentRangeEnd.toString(),
                    ),
                    onChanged: (values) {
                      setState(() {
                        _currentRangeStart = values.start;
                        _currentRangeEnd = values.end;
                      });
                    },
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            disabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.green.shade900,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.green.shade900,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.green.shade900,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.green.shade900,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            hintText: _currentRangeStart.toString(),
                            hintStyle: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.gray,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      const Text("-", style: TextStyle(fontSize: 20)),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            disabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.green.shade900,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.green.shade900,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.green.shade900,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.green.shade900,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            hintText: _currentRangeEnd.toString(),
                            hintStyle: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.gray,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    "Select services",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Light',
                      color: AppColors.neutralGray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextField(
                    readOnly: true,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder:
                            (context) => FilterDialog(
                              availableServices: availableServices,
                              selectedServices: selectedServices,
                              onSave: (updatedServices) {
                                setState(() {
                                  selectedServices = updatedServices;
                                });
                              },
                            ),
                      );
                    },
                    controller: TextEditingController(
                      text:
                          selectedServices.isEmpty
                              ? "Select your services"
                              : selectedServices.join(", "),
                    ),
                    decoration: InputDecoration(
                      suffixIcon: Icon(
                        Icons.keyboard_arrow_down_sharp,
                        size: screenWidth * 0.06,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.03,
                        vertical: screenHeight * 0.015,
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.green.shade900),
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.green.shade900),
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.green.shade900),
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Light',
                      fontWeight: FontWeight.w500,
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.05),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(155, 50),
                            side: BorderSide(color: Colors.green.shade900),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            "CANCEL",
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final result = {
                              'services': selectedServices,
                              'location':
                                  selectedLocation != "Location"
                                      ? selectedLocation
                                      : null,
                            };
                            Navigator.pop(context, result);
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(155, 50),
                            backgroundColor: AppColors.primaryButton,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            "SAVE CHANGES",
                            style: TextStyle(
                              color: AppColors.neutralBeige,
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
