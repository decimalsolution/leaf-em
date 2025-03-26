import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          "Filter",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, opticalSize: screenWidth * 0.03),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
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
            DropdownButtonFormField<String>(
              icon: const Icon(Icons.keyboard_arrow_down_sharp),
              iconSize: screenWidth * 0.06,
              padding: EdgeInsets.all(screenWidth * 0.005),
              menuMaxHeight: screenHeight * 0.2,
              isExpanded: true,
              dropdownColor: Colors.white,
              decoration: InputDecoration(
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
                  borderSide: BorderSide(color: Colors.green.shade900),
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.02,
                ),
              ),
              hint: Text(
                selectedLocation,
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Light',
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray,
                ),
              ),
              items:
                  hasValue
                      ? [
                        DropdownMenuItem(
                          child: Text(
                            "Location 1",
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Light',
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                          value: "Location 1",
                        ),
                        DropdownMenuItem(
                          child: Text(
                            "Location 2",
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Light',
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                          value: "Location 2",
                        ),
                        DropdownMenuItem(
                          child: Text(
                            "Location 3",
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Light',
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                          value: "Location 3",
                        ),
                      ]
                      : [
                        DropdownMenuItem(
                          child: Text(
                            "There's Nothing to show!",
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Light',
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                          value: "There's Nothing to show!",
                        ),
                      ],
              onChanged: (value) {
                setState(() {
                  selectedLocation = value ?? "Location";
                });
              },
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
                        borderSide: BorderSide(color: Colors.green.shade900),
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      hintText: _currentRangeStart.toString(),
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
                        borderSide: BorderSide(color: Colors.green.shade900),
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      hintText: _currentRangeEnd.toString(),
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
                  vertical: screenHeight * 0.025,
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
                fontSize: 18,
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
                      minimumSize: Size(155, 50),
                      side: BorderSide(color: Colors.green.shade900),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "CANCEL",
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 16,
                        fontFamily: 'Outfit-Bold',
                      ),
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        selectedServices,
                      ); // pass back the selected services
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(155, 50),
                      backgroundColor: Color.fromRGBO(189, 82, 65, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "SAVE CHANGES",
                      style: TextStyle(
                        color: AppColors.neutralBeige,
                        fontSize: 16,
                        fontFamily: 'Outfit-Bold',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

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
    // final double screenWidth = MediaQuery.of(context).size.width;
    return AlertDialog(
      title: Text(
        "Select Services",
        style: TextStyle(
          fontSize: 18,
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
                style: TextStyle(fontSize: 16, fontFamily: 'Outfit-Light'),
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
              activeColor: Colors.red,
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
              fontSize: 16,
              fontFamily: 'Outfit-Bold',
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
            backgroundColor: Color.fromRGBO(189, 82, 65, 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            "SAVE CHANGES",
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Bold',
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
