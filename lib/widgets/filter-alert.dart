import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class FilterDialog extends StatefulWidget {
  @override
  _FilterDialogState createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<String> allItems = [
    "Propagation",
    "Propagation",
    "Frost Prep - Beds",
    "Frost Prep - Gardens",
    "Frost Prep - Potted",
    "Consultation",
    "Pest Control",
    "Harvesting",
    "Chemical Treatment",
  ];
  List<String> filteredItems = [];
  Map<String, bool> selectedItems = {};

  @override
  void initState() {
    super.initState();
    filteredItems = List.from(allItems);
    for (var item in allItems) {
      selectedItems[item] = false;
    }
  }

  void _filterSearch(String query) {
    setState(() {
      filteredItems =
          allItems
              .where((item) => item.toLowerCase().contains(query.toLowerCase()))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: TextField(
        controller: _searchController,
        onChanged: _filterSearch,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_sharp),
          hintText: "Search",
          hintStyle: TextStyle(
            fontSize: 18,
            fontFamily: 'Outfit-Light',
            color: AppColors.neutralGray,
          ),
          border: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.black),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.black),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.black),
          ),
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: screenHeight * 0.5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filteredItems.length,
                itemBuilder: (context, index) {
                  String item = filteredItems[index];
                  return CheckboxListTile(
                    activeColor: AppColors.primaryButton,
                    title: Text(
                      item,
                      style: TextStyle(
                        color: AppColors.darkGray,
                        fontSize: 16,
                        fontFamily: 'Outfit-Thin',
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    value: selectedItems[item] ?? false,
                    onChanged: (bool? value) {
                      setState(() {
                        selectedItems[item] = value ?? false;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        Row(
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenHeight * 0.01,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.02),
                ),
                foregroundColor: Colors.black,
                side: BorderSide(
                  color: AppColors.coral,
                  width: screenWidth * 0.003,
                ),
              ),
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontSize: 16,
                  // fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.02),
            ElevatedButton(
              onPressed: () {
                List<String> selected =
                    selectedItems.entries
                        .where((entry) => entry.value)
                        .map((entry) => entry.key)
                        .toList();
                Navigator.pop(context, selected);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.02),
                ),
              ),
              child: Text(
                "Save Changes",
                style: TextStyle(
                  color: AppColors.neutralBeige,
                  fontSize: 16,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
