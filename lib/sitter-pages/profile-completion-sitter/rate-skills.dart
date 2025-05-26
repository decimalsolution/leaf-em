import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class RateSkills extends StatefulWidget {
  final String userType;

  const RateSkills({super.key, required this.userType});

  @override
  State<RateSkills> createState() => _RateSkillsState();
}

class _RateSkillsState extends State<RateSkills> {
  final Map<String, Map<String, dynamic>> selectedOptions = {};
  final Map<String, Map<String, TextEditingController>> rateControllers = {};
  final Map<String, Map<String, String?>> rateErrors = {};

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
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, screenWidth),
              ProgressDivider(userType: widget.userType, currentStep: 4),
              SizedBox(height: screenHeight * 0.01),
              Center(
                child: Text(
                  'Set Your Skills Rates',
                  style: TextStyle(
                    fontSize: 20,
                    color: AppColors.mediumGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Expanded(
                child: ListView(
                  children:
                      services.map((service) {
                        final category = service["title"];
                        return Card(
                          margin: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.005,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                          ),
                          child: ExpansionTile(
                            title: Text(
                              category,
                              style: TextStyle(
                                color: AppColors.lightGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            children: List.generate(service["options"].length, (
                              index,
                            ) {
                              final option = service["options"][index];
                              selectedOptions[category] ??= {};
                              selectedOptions[category]![option] ??= {
                                "checked": false,
                                "rate": "0.50",
                              };
                              rateControllers[category] ??= {};
                              rateControllers[category]![option] ??=
                                  TextEditingController(
                                    text:
                                        selectedOptions[category]![option]!["rate"],
                                  );

                              final isChecked =
                                  selectedOptions[category]![option]!["checked"];

                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.02,
                                  vertical: screenHeight * 0.002,
                                ),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: isChecked,
                                      activeColor: AppColors.lightGreen,
                                      onChanged: (value) {
                                        setState(() {
                                          selectedOptions[category]![option]!["checked"] =
                                              value;
                                          if (value == true &&
                                              rateControllers[category]![option]!
                                                  .text
                                                  .isEmpty) {
                                            rateControllers[category]![option]!
                                                .text = "0.50";
                                          }
                                          selectedOptions[category]![option]!["rate"] =
                                              rateControllers[category]![option]!
                                                  .text;
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Text(
                                            option,
                                            style: TextStyle(
                                              color: AppColors.darkGreen,
                                              fontFamily: 'Outfit-Medium',
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            '(Minimum rate for your services is \$0.50)',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 8,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: screenWidth * 0.25,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextFormField(
                                            style: TextStyle(
                                              color:
                                                  isChecked
                                                      ? AppColors.darkGreen
                                                      : Colors.black54,
                                              fontFamily: 'Outfit-Medium',
                                              fontSize: 16,
                                            ),
                                            controller:
                                                rateControllers[category]![option],
                                            readOnly: !isChecked,
                                            enabled: isChecked,
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                            decoration: InputDecoration(
                                              isDense: true,
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                    vertical:
                                                        screenHeight * 0.01,
                                                    horizontal:
                                                        screenWidth * 0.02,
                                                  ),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.all(
                                                  Radius.circular(
                                                    screenWidth * 0.02,
                                                  ),
                                                ),
                                                borderSide: BorderSide(
                                                  color:
                                                      rateErrors[category]?[option] !=
                                                              null
                                                          ? AppColors.coral
                                                          : AppColors.darkGreen,
                                                  width: screenWidth * 0.003,
                                                ),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.all(
                                                  Radius.circular(
                                                    screenWidth * 0.02,
                                                  ),
                                                ),
                                                borderSide: BorderSide(
                                                  color:
                                                      rateErrors[category]?[option] !=
                                                              null
                                                          ? AppColors.coral
                                                          : AppColors.darkGreen,
                                                  width: screenWidth * 0.003,
                                                ),
                                              ),
                                            ),
                                            onChanged: (value) {
                                              setState(() {
                                                selectedOptions[category]![option]!["rate"] =
                                                    value;

                                                double? rate = double.tryParse(
                                                  value,
                                                );
                                                if (rate == null ||
                                                    rate < 0.50) {
                                                  rateErrors[category] ??= {};
                                                  rateErrors[category]![option] =
                                                      'Rate must be at least \$0.50';
                                                } else {
                                                  rateErrors[category] ??= {};
                                                  rateErrors[category]![option] =
                                                      null;
                                                }
                                              });
                                            },
                                          ),
                                          if (rateErrors[category]?[option] !=
                                              null)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 4.0,
                                              ),
                                              child: Text(
                                                rateErrors[category]![option]!,
                                                style: TextStyle(
                                                  color: AppColors.coral,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        );
                      }).toList(),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              CustomButton(
                text: 'NEXT',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              SitterOnboarding(userType: widget.userType),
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

  Widget _buildHeader(BuildContext context, double screenWidth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Rate Skills',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.lightGreen,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        IconButton(
          icon: SvgPicture.asset(
            'assets/icons/user-rounded.svg',
            color: AppColors.lightGreen,
            width: screenWidth * 0.06,
          ),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder:
                    (context) =>
                        SitterProfile(userType: '', isLimitedView: true),
              ),
            );
          },
        ),
      ],
    );
  }
}
