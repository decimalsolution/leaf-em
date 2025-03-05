import 'package:flutter/material.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  double _currentRangeStart = 0;
  double _currentRangeEnd = 5;
  List<String> selectedServices = [];

  void _openServiceSelectionScreen() async {
    List<String> services = [
      "Propagation",
      "Frost Prep - Beds",
      "Frost Prep - Gardens",
      "Frost Prep - Potted",
      "Consultation",
      "Pest Control",
    ];

    final result = await showDialog<List<String>>(
      context: context,
      builder:
          (context) => ServiceSelectionScreen(
            services: services,
            selectedServices: selectedServices,
          ),
    );

    if (result != null) {
      setState(() {
        selectedServices = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF4D6B30),
        title: const Text("Filter", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {},
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Location",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              hint: const Text("Select your location"),
              items: [],
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            Text(
              "Rating",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            RangeSlider(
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
                      border: OutlineInputBorder(),
                      hintText: _currentRangeStart.toString(),
                    ),
                  ),
                ),
                const SizedBox(width: 10), // Thoda gap dene ke liye
                const Text("-", style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10), // Thoda gap dene ke liye
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: _currentRangeEnd.toString(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              "Select your services",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              readOnly: true,
              onTap: _openServiceSelectionScreen,
              controller: TextEditingController(
                text:
                    selectedServices.isEmpty
                        ? "Select your services"
                        : selectedServices.join(", "),
              ),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
              ),
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 44),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(155, 60),
                      side: BorderSide(color: Colors.green.shade900),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "CANCEL",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(155, 60),
                      backgroundColor: Color.fromRGBO(189, 82, 65, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "SAVE CHANGES",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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

class ServiceSelectionScreen extends StatefulWidget {
  final List<String> services;
  final List<String> selectedServices;

  const ServiceSelectionScreen({
    super.key,
    required this.services,
    required this.selectedServices,
  });

  @override
  _ServiceSelectionScreenState createState() => _ServiceSelectionScreenState();
}

class _ServiceSelectionScreenState extends State<ServiceSelectionScreen> {
  late List<String> selectedItems;

  @override
  void initState() {
    super.initState();
    selectedItems = List.from(widget.selectedServices);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Select Services"),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.services.length,
          itemBuilder: (context, index) {
            return CheckboxListTile(
              title: Text(widget.services[index]),
              value: selectedItems.contains(widget.services[index]),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    selectedItems.add(widget.services[index]);
                  } else {
                    selectedItems.remove(widget.services[index]);
                  }
                });
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, selectedItems);
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: const Text("Save"),
        ),
      ],
    );
  }
}
