import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class SetMyRate extends StatefulWidget {
  const SetMyRate({super.key});

  @override
  State<SetMyRate> createState() => _SetMyRateState();
}

class _SetMyRateState extends State<SetMyRate> {
  Map<String, List<bool>> selectedOptions = {};
  Map<String, List<bool>> isExpanded = {};
  Map<String, List<String>> serviceRates = {};

  final List<Map<String, dynamic>> services = [
    {
      "title": "Indoor Potted",
      "options": [
        "Dust Leaves",
        "Fertilize",
        "Trim / Prune",
        "Mist",
        "Pest Control",
        "Repotting",
        "Consultation",
        "Propagation",
      ],
    },
    {
      "title": "Outdoor Potted",
      "options": [
        "Weeding",
        "Fertilizing",
        "Watering Schedule",
        "Mulching",
        "Seasonal Pruning",
        "Pest Control",
      ],
    },
    {
      "title": "Outdoor Beds",
      "options": [
        "Lawn Mowing",
        "Irrigation Check",
        "Plant Health Inspection",
        "Tree Trimming",
      ],
    },
    {
      "title": "Outdoor Garden",
      "options": [
        "Organic Treatment",
        "Chemical Treatment",
        "Insect Identification",
        "Preventive Care",
      ],
    },
    {
      "title": "Indoor Watering",
      "options": [
        "1-5 Plants",
        "6-10 Plants",
        "11-20 Plants",
        "21-40 Plants",
        "41 And More Plants",
        "Boarding At Sitter's Home",
      ],
    },
    {
      "title": "Outdoor Watering",
      "options": ["1-100 Sq.ft", "101-250 Sq.ft", "250+ Sq.ft"],
    },
  ];

  @override
  void initState() {
    super.initState();
    for (var service in services) {
      String title = service["title"];
      List<String> options = List<String>.from(service["options"]);
      selectedOptions[title] = List.filled(options.length, false);
      isExpanded[title] = List.filled(options.length, false);
      serviceRates[title] = List.filled(options.length, "0.50");
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -5,
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_sharp, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Set My Rates',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: ListView.builder(
          itemCount: services.length,
          itemBuilder: (context, index) {
            return _buildServiceCard(
              context,
              services[index]["title"],
              services[index]["options"],
            );
          },
        ),
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context,
    String title,
    List<String> options,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          vertical: screenWidth * 0.01,
          horizontal: screenWidth * 0.05,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Outfit-Medium',
            fontSize: screenWidth * 0.05,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_outlined,
          size: screenWidth * 0.035,
        ),
        onTap: () {
          _showCustomDialog(context, title, options);
        },
      ),
    );
  }

  void _showCustomDialog(
    BuildContext context,
    String title,
    List<String> options,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    if (!selectedOptions.containsKey(title)) {
      selectedOptions[title] = List.filled(options.length, false);
    }
    if (!isExpanded.containsKey(title)) {
      isExpanded[title] = List.filled(options.length, false);
    }
    if (!serviceRates.containsKey(title)) {
      serviceRates[title] = List.filled(options.length, "0.50");
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: EdgeInsets.all(screenWidth * 0.03),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 24,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    ListView.builder(
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        return Column(
                          spacing: screenWidth * 0.01,
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              horizontalTitleGap: -3,
                              leading: Checkbox(
                                value: selectedOptions[title]![index],
                                activeColor: AppColors.darkGreen,
                                onChanged: (bool? value) {
                                  setState(() {
                                    selectedOptions[title]![index] =
                                        value ?? false;
                                  });
                                },
                              ),
                              title: Text(
                                options[index],
                                style: TextStyle(
                                  fontSize: screenWidth * 0.04,
                                  fontFamily: 'Outfit-Medium',
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  isExpanded[title]![index]
                                      ? Icons.keyboard_arrow_down
                                      : Icons.keyboard_arrow_right,
                                  color: Colors.black,
                                  size: screenWidth * 0.04,
                                ),
                                onPressed: () {
                                  setState(() {
                                    isExpanded[title]![index] =
                                        !isExpanded[title]![index];
                                  });
                                },
                              ),
                            ),
                            if (isExpanded[title]![index])
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.05,
                                ),
                                child: TextField(
                                  decoration: InputDecoration(
                                    labelText: "Enter service rate",
                                    labelStyle: TextStyle(
                                      fontSize: screenWidth * 0.04,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.03,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.coral,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.03,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.coral,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.03,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppColors.coral,
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    serviceRates[title]![index] = value;
                                  },
                                  controller: TextEditingController(
                                    text: serviceRates[title]![index],
                                  ),
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.04,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child: CustomButton(
                        text: 'SAVE AND CONTINUE',
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
