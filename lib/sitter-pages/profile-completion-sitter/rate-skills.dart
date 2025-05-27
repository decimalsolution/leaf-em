import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/services/auth_service.dart';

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
        {"label": "Dust Leaves", "minRate": 0.75},
        {"label": "Fertilize", "minRate": 1.0},
        {"label": "Trim / Prune", "minRate": 1.5},
        {"label": "Mist", "minRate": 0.5},
        {"label": "Pest Control", "minRate": 2.0},
        {"label": "Repotting", "minRate": 3.0},
        {"label": "Consultation", "minRate": 5.0},
        {"label": "Propagation", "minRate": 2.5},
      ],
    },
    {
      "title": "Outdoor Potted",
      "options": [
        {"label": "Weeding", "minRate": 1.25},
        {"label": "Fertilizing", "minRate": 1.5},
        {"label": "Watering Schedule", "minRate": 1.0},
        {"label": "Mulching", "minRate": 2.0},
        {"label": "Seasonal Pruning", "minRate": 3.0},
        {"label": "Pest Control", "minRate": 2.5},
      ],
    },
    {
      "title": "Outdoor Beds",
      "options": [
        {"label": "Lawn Mowing", "minRate": 2.0},
        {"label": "Irrigation Check", "minRate": 1.5},
        {"label": "Plant Health Inspection", "minRate": 2.5},
        {"label": "Tree Trimming", "minRate": 3.5},
      ],
    },
    {
      "title": "Outdoor Garden",
      "options": [
        {"label": "Organic Treatment", "minRate": 3.0},
        {"label": "Chemical Treatment", "minRate": 3.5},
        {"label": "Insect Identification", "minRate": 2.0},
        {"label": "Preventive Care", "minRate": 2.25},
      ],
    },
    {
      "title": "Indoor Watering",
      "options": [
        {"label": "1-5 Plants", "minRate": 1.0},
        {"label": "6-10 Plants", "minRate": 1.5},
        {"label": "11-20 Plants", "minRate": 2.0},
        {"label": "21-40 Plants", "minRate": 3.0},
        {"label": "41 And More Plants", "minRate": 4.0},
        {"label": "Boarding At Sitter's Home", "minRate": 5.0},
      ],
    },
    {
      "title": "Outdoor Watering",
      "options": [
        {"label": "1-100 Sq.ft", "minRate": 1.5},
        {"label": "101-250 Sq.ft", "minRate": 2.5},
        {"label": "250+ Sq.ft", "minRate": 3.5},
      ],
    },
  ];

  Future<void> _handleNextPressed() async {
    final AuthService _authService = AuthService();
    // You may want to replace this with actual IDs from your backend
    Map<String, String> serviceIdMap = {};
    // Example: serviceIdMap['Indoor Potted|Dust Leaves'] = 'service_id_1';
    // If you have real IDs, fill this map accordingly.

    List<Map<String, dynamic>> serviceRates = [];
    selectedOptions.forEach((category, options) {
      options.forEach((option, data) {
        if (data['checked'] == true) {
          final key = '$category|$option';
          final id = serviceIdMap[key] ?? key; // fallback to label if no id
          double? rate = double.tryParse(data['rate'] ?? '');
          if (rate != null) {
            serviceRates.add({'leaf_em_service_id': id, 'rate': rate});
          }
        }
      });
    });

    final result = await _authService.completeProfile({
      'service_rates': serviceRates,
    }, 'leaf_em_service');
    if (result['success'] == true) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SitterOnboarding(userType: widget.userType),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Profile update failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, screenWidth),
              ProgressDivider(userType: widget.userType, currentStep: 4),
              SizedBox(height: screenHeight * 0.01),
              Center(
                child: Column(
                  children: [
                    Text(
                      'Set Your Skills Rates',
                      style: TextStyle(
                        fontSize: 20,
                        color: AppColors.mediumGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      'Each service has its own minimum rate',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                  ],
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
                            side: BorderSide(
                              color: AppColors.darkGreen,
                              width: screenWidth * 0.002,
                            ),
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
                              final optionData = service["options"][index];
                              final option = optionData["label"];
                              final minRate = optionData["minRate"];

                              selectedOptions[category] ??= {};
                              selectedOptions[category]![option] ??= {
                                "checked": false,
                                "rate": minRate.toStringAsFixed(2),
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
                                                .text = minRate.toStringAsFixed(
                                              2,
                                            );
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
                                          SizedBox(width: screenWidth * 0.02),
                                          Text(
                                            '(Min. rate: \$${minRate.toStringAsFixed(2)})',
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
                                                    rate < minRate) {
                                                  rateErrors[category] ??= {};
                                                  rateErrors[category]![option] =
                                                      'Rate must be at least \$${minRate.toStringAsFixed(2)}';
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
                                                  fontFamily: 'Outfit-Medium',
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
              CustomButton(text: 'NEXT', onPressed: _handleNextPressed),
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
