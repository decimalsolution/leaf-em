import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/service_location_service.dart';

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

  List<Map<String, dynamic>> services = [];
  bool isLoading = false;
  bool isSubmitting = false;
  String? expandedCategory; // Track the currently expanded category

  @override
  void initState() {
    super.initState();
    _fetchServiceLocations();
  }

  Future<void> _fetchServiceLocations() async {
    setState(() {
      isLoading = true;
    });
    final serviceLocationService = ServiceLocationService();
    final result = await serviceLocationService.fetchGroupedServiceLocations();
    if (result['success'] == true) {
      final List<dynamic> data = result['data'] ?? [];
      final List<Map<String, dynamic>> mappedServices =
          data.map<Map<String, dynamic>>((group) {
            String title = (group['_id'] ?? '')
                .toString()
                .split(' ')
                .map(
                  (w) =>
                      w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : '',
                )
                .join(' ');
            List<Map<String, dynamic>> options =
                (group['locations'] as List<dynamic>).map<Map<String, dynamic>>(
                  (loc) {
                    final service = loc['service'] ?? {};
                    String label = (service['name'] ?? '')
                        .toString()
                        .split(' ')
                        .map(
                          (w) =>
                              w.isNotEmpty
                                  ? w[0].toUpperCase() + w.substring(1)
                                  : '',
                        )
                        .join(' ');
                    return {
                      'label': label,
                      'minRate': loc['rate'] ?? 0.0,
                      'id': service['_id'] ?? '',
                      'constant_id': loc['constant_id'] ?? '',
                    };
                  },
                ).toList();

            print("Options: $options");
            return {'title': title, 'options': options};
          }).toList();
      setState(() {
        services = mappedServices;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      print('Failed to fetch service locations:');
      print(result['message']);
    }
  }

  Future<void> _handleNextPressed() async {
    setState(() {
      isSubmitting = true;
    });
    final AuthService _authService = AuthService();
    List<Map<String, dynamic>> serviceRates = [];
    selectedOptions.forEach((category, options) {
      options.forEach((option, data) {
        if (data['checked'] == true) {
          final id = data['id'];
          double? rate = double.tryParse(data['rate'] ?? '');
          print("Data ${data}");

          if (id != null && rate != null) {
            serviceRates.add({
              'leaf_em_service_id': id,
              'rate': rate,
              'constant_details_id': data['constant_id'],
            });
          }
        }
      });
    });

    print("serviceRates: $serviceRates");

    final result = await _authService.completeProfile({
      'service_rates': serviceRates,
      'step': 'leaf_em_service',
    }, 'leaf_em_service');
    setState(() {
      isSubmitting = false;
    });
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
        child:
            isLoading
                ? Center(child: CircularProgressIndicator())
                : Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, screenWidth),
                      ProgressDivider(
                        userType: widget.userType,
                        currentStep: 4,
                      ),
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
                                    initiallyExpanded:
                                        expandedCategory == category,
                                    onExpansionChanged: (expanded) {
                                      setState(() {
                                        expandedCategory =
                                            expanded ? category : null;
                                      });
                                    },
                                    children: List.generate(service["options"].length, (
                                      index,
                                    ) {
                                      final optionData =
                                          service["options"][index];
                                      final option = optionData["label"];
                                      final minRate = optionData["minRate"];
                                      final id = optionData["id"];

                                      selectedOptions[category] ??= {};
                                      selectedOptions[category]![option] ??= {
                                        "checked": false,
                                        "rate": minRate.toStringAsFixed(2),
                                        "id": id,
                                        "constant_id":
                                            optionData["constant_id"],
                                      };
                                      rateControllers[category] ??= {};
                                      rateControllers[category]![option] ??=
                                          TextEditingController(
                                            text:
                                                selectedOptions[category]![option]!['rate'],
                                          );

                                      final isChecked =
                                          selectedOptions[category]![option]!['checked'];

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
                                              onChanged:
                                                  isSubmitting
                                                      ? null
                                                      : (value) {
                                                        setState(() {
                                                          selectedOptions[category]![option]!['checked'] =
                                                              value;
                                                          if (value == true &&
                                                              rateControllers[category]![option]!
                                                                  .text
                                                                  .isEmpty) {
                                                            rateControllers[category]![option]!
                                                                .text = minRate
                                                                .toStringAsFixed(
                                                                  2,
                                                                );
                                                          }
                                                          selectedOptions[category]![option]!['rate'] =
                                                              rateControllers[category]![option]!
                                                                  .text;
                                                        });
                                                      },
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    option,
                                                    style: TextStyle(
                                                      color:
                                                          AppColors.darkGreen,
                                                      fontFamily:
                                                          'Outfit-Medium',
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  SizedBox(height: 2),
                                                  Text(
                                                    '(Min. rate: \$${minRate.toStringAsFixed(2)})',
                                                    style: TextStyle(
                                                      color: Colors.grey[500],
                                                      fontSize: 10,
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
                                                              ? AppColors
                                                                  .darkGreen
                                                              : Colors.black54,
                                                      fontFamily:
                                                          'Outfit-Medium',
                                                      fontSize: 16,
                                                    ),
                                                    controller:
                                                        rateControllers[category]![option],
                                                    readOnly:
                                                        !isChecked ||
                                                        isSubmitting,
                                                    enabled:
                                                        isChecked &&
                                                        !isSubmitting,
                                                    keyboardType:
                                                        TextInputType.numberWithOptions(
                                                          decimal: true,
                                                        ),
                                                    decoration: InputDecoration(
                                                      isDense: true,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                            vertical:
                                                                screenHeight *
                                                                0.01,
                                                            horizontal:
                                                                screenWidth *
                                                                0.02,
                                                          ),
                                                      border: OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                              Radius.circular(
                                                                screenWidth *
                                                                    0.02,
                                                              ),
                                                            ),
                                                        borderSide: BorderSide(
                                                          color:
                                                              rateErrors[category]?[option] !=
                                                                      null
                                                                  ? AppColors
                                                                      .coral
                                                                  : AppColors
                                                                      .darkGreen,
                                                          width:
                                                              screenWidth *
                                                              0.003,
                                                        ),
                                                      ),
                                                      focusedBorder: OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                              Radius.circular(
                                                                screenWidth *
                                                                    0.02,
                                                              ),
                                                            ),
                                                        borderSide: BorderSide(
                                                          color:
                                                              rateErrors[category]?[option] !=
                                                                      null
                                                                  ? AppColors
                                                                      .coral
                                                                  : AppColors
                                                                      .darkGreen,
                                                          width:
                                                              screenWidth *
                                                              0.003,
                                                        ),
                                                      ),
                                                    ),
                                                    onChanged: (value) {
                                                      setState(() {
                                                        selectedOptions[category]![option]!['rate'] =
                                                            value;
                                                        double? rate =
                                                            double.tryParse(
                                                              value,
                                                            );
                                                        if (rate == null ||
                                                            rate < minRate) {
                                                          rateErrors[category] ??=
                                                              {};
                                                          rateErrors[category]![option] =
                                                              'Rate must be at least \$${minRate.toStringAsFixed(2)}';
                                                        } else {
                                                          rateErrors[category] ??=
                                                              {};
                                                          rateErrors[category]![option] =
                                                              null;
                                                        }
                                                      });
                                                    },
                                                  ),
                                                  if (rateErrors[category]?[option] !=
                                                      null)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            top: 4.0,
                                                          ),
                                                      child: Text(
                                                        rateErrors[category]![option]!,
                                                        style: TextStyle(
                                                          color:
                                                              AppColors.coral,
                                                          fontSize: 12,
                                                          fontFamily:
                                                              'Outfit-Medium',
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
                      isSubmitting
                          ? Center(child: CircularProgressIndicator())
                          : CustomButton(
                            text: 'NEXT',
                            onPressed: _handleNextPressed,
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
