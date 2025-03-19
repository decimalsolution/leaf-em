import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/filter-alert.dart';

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
                // fontWeight: FontWeight.w600,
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
                "Select your location",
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
                          child: Text("Location 1"),
                          value: "Location 1",
                        ),
                        DropdownMenuItem(
                          child: Text("Location 2"),
                          value: "Location 2",
                        ),
                        DropdownMenuItem(
                          child: Text("Location 3"),
                          value: "Location 3",
                        ),
                      ]
                      : [
                        DropdownMenuItem(
                          child: Text("There's Nothing to show!"),
                          value: "There's Nothing to show!",
                        ),
                      ],
              onChanged: (value) {},
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Rating",
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Light',
                // fontWeight: FontWeight.w600,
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
                // fontWeight: FontWeight.w600,
                color: AppColors.neutralGray,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            TextField(
              readOnly: true,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => FilterDialog(),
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
                    onPressed: () {},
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
                      Navigator.pop(context);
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

// class ServiceSelectionScreen extends StatefulWidget {
//   final List<String> services;
//   final List<String> selectedServices;

//   const ServiceSelectionScreen({
//     super.key,
//     required this.services,
//     required this.selectedServices,
//   });

//   @override
//   _ServiceSelectionScreenState createState() => _ServiceSelectionScreenState();
// }

// class _ServiceSelectionScreenState extends State<ServiceSelectionScreen> {
//   late List<String> selectedItems;

//   @override
//   void initState() {
//     super.initState();
//     selectedItems = List.from(widget.selectedServices);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: const Text("Select Services"),
//       content: SizedBox(
//         width: double.maxFinite,
//         child: ListView.builder(
//           shrinkWrap: true,
//           itemCount: widget.services.length,
//           itemBuilder: (context, index) {
//             return CheckboxListTile(
//               title: Text(widget.services[index]),
//               value: selectedItems.contains(widget.services[index]),
//               onChanged: (bool? value) {
//                 setState(() {
//                   if (value == true) {
//                     selectedItems.add(widget.services[index]);
//                   } else {
//                     selectedItems.remove(widget.services[index]);
//                   }
//                 });
//               },
//             );
//           },
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text("Cancel"),
//         ),
//         ElevatedButton(
//           onPressed: () {
//             Navigator.pop(context, selectedItems);
//           },
//           style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//           child: const Text("Save"),
//         ),
//       ],
//     );
//   }
// }
