import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/service_location_service.dart';
import 'package:leaf_em/utils/validators.dart';

class RateSkills extends StatefulWidget {
  final String userType;

  const RateSkills({super.key, required this.userType});

  @override
  State<RateSkills> createState() => _RateSkillsState();
}

class _RateSkillsState extends State<RateSkills> {
  // State management
  final Map<String, Map<String, ServiceOption>> _selectedOptions = {};
  final Map<String, Map<String, TextEditingController>> _rateControllers = {};
  final Map<String, Map<String, String?>> _rateErrors = {};
  String? _skillSelectionError;

  List<ServiceCategory> _services = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _expandedCategory;

  // Services
  final ServiceLocationService _serviceLocationService =
      ServiceLocationService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _fetchServiceLocationsAndPrefill();
  }

  @override
  void dispose() {
    // Clean up controllers
    _rateControllers.forEach((category, controllers) {
      controllers.forEach((option, controller) {
        controller.dispose();
      });
    });
    super.dispose();
  }

  // Main data fetching and initialization
  Future<void> _fetchServiceLocationsAndPrefill() async {
    setState(() => _isLoading = true);

    try {
      await _fetchAvailableServices();
      await _prefillUserServices();
    } catch (e) {
      _showErrorMessage('Failed to load services: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchAvailableServices() async {
    final result = await _serviceLocationService.fetchGroupedServiceLocations();

    if (result['success'] != true) {
      throw Exception(result['message'] ?? 'Failed to fetch services');
    }

    final List<dynamic> data = result['data'] ?? [];
    print(data);
    _services =
        data.map<ServiceCategory>((group) {
          return ServiceCategory.fromJson(group);
        }).toList();
  }

  Future<void> _prefillUserServices() async {
    final result = await _serviceLocationService.fetchUserServiceLocations();

    if (result['success'] != true || result['data'] == null) {
      _initializeDefaultOptions();
      return;
    }

    final List<dynamic> userServices = result['data'];
    final userServiceMap = _buildUserServiceMap(userServices);

    _initializeOptionsWithUserData(userServiceMap, userServices);
  }

  Map<String, Map<String, dynamic>> _buildUserServiceMap(
    List<dynamic> userServices,
  ) {
    final map = <String, Map<String, dynamic>>{};

    for (final service in userServices) {
      final id = service['leaf_em_service_id'];
      if (id != null) {
        map[id] = {
          'rate': service['rate']?.toString(),
          'constant_id': service['constant_details_id'],
        };
      }
    }

    return map;
  }

  void _initializeOptionsWithUserData(
    Map<String, Map<String, dynamic>> userServiceMap,
    List<dynamic> userServices,
  ) {
    for (final category in _services) {
      _selectedOptions[category.title] = {};
      _rateControllers[category.title] = {};

      for (final option in category.options) {
        final userService = _findMatchingUserService(
          userServices,
          option.id,
          option.constantId,
        );

        final serviceOption = ServiceOption(
          checked: userService != null,
          rate: _getUserRate(userService, option.minRate),
          id: option.id,
          constantId: option.constantId,
          label: option.label,
          minRate: option.minRate,
        );

        _selectedOptions[category.title]![option.label] = serviceOption;
        _rateControllers[category.title]![option.label] = TextEditingController(
          text: serviceOption.rate,
        );
      }
    }
  }

  void _initializeDefaultOptions() {
    for (final category in _services) {
      _selectedOptions[category.title] = {};
      _rateControllers[category.title] = {};

      for (final option in category.options) {
        final serviceOption = ServiceOption(
          checked: false,
          rate: option.minRate.toStringAsFixed(2),
          id: option.id,
          constantId: option.constantId,
          label: option.label,
          minRate: option.minRate,
        );

        _selectedOptions[category.title]![option.label] = serviceOption;
        _rateControllers[category.title]![option.label] = TextEditingController(
          text: serviceOption.rate,
        );
      }
    }
  }

  dynamic _findMatchingUserService(
    List<dynamic> userServices,
    String serviceId,
    String constantId,
  ) {
    return userServices.firstWhere((service) {
      final userServiceId = service['leaf_em_service_id']?.toString();
      final userConstantId = service['constant_details_id']?.toString();
      return userServiceId == serviceId && userConstantId == constantId;
    }, orElse: () => null);
  }

  String _getUserRate(dynamic userService, double minRate) {
    if (userService == null) {
      return minRate.toStringAsFixed(2);
    }

    final userRate = userService['rate'];
    if (userRate != null && double.tryParse(userRate.toString()) != null) {
      return double.parse(userRate.toString()).toStringAsFixed(2);
    }

    return minRate.toStringAsFixed(2);
  }

  // Event handlers
  void _onServiceToggled(
    String category,
    String option,
    bool? value,
    double minRate,
  ) {
    setState(() {
      final serviceOption = _selectedOptions[category]![option]!;
      serviceOption.checked = value ?? false;

      if (value == true && _rateControllers[category]![option]!.text.isEmpty) {
        final rateText = minRate.toStringAsFixed(2);
        _rateControllers[category]![option]!.text = rateText;
        serviceOption.rate = rateText;
      }

      // Clear validation error if at least one skill is selected
      if (value == true) {
        _skillSelectionError = Validators.validateSkillRates(_selectedOptions);
      }
    });
  }

  void _onRateChanged(
    String category,
    String option,
    String value,
    double minRate,
  ) {
    setState(() {
      _selectedOptions[category]![option]!.rate = value;

      final rate = double.tryParse(value);
      _rateErrors[category] ??= {};

      if (rate == null || rate < minRate) {
        _rateErrors[category]![option] =
            'Rate must be at least \$${minRate.toStringAsFixed(2)}';
      } else {
        _rateErrors[category]![option] = null;
      }

      // Clear validation error if rate is valid
      if (rate != null && rate >= minRate) {
        _skillSelectionError = Validators.validateSkillRates(_selectedOptions);
      }
    });
  }

  Future<void> _handleNextPressed() async {
    // Validate skill selection
    setState(() {
      _skillSelectionError = Validators.validateSkillRates(_selectedOptions);
    });

    if (_skillSelectionError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_skillSelectionError!)));
      return;
    }

    if (!_validateRates()) return;

    setState(() => _isSubmitting = true);

    try {
      final serviceRates = _buildServiceRatesPayload();
      final result = await _authService.completeProfile({
        'service_rates': serviceRates,
        'step': 'leaf_em_service',
      }, 'leaf_em_service');

      if (result['success'] == true) {
        _navigateToNextScreen();
      } else {
        _showErrorMessage(result['message'] ?? 'Profile update failed');
      }
    } catch (e) {
      _showErrorMessage('An error occurred: $e');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  bool _validateRates() {
    bool isValid = true;

    _selectedOptions.forEach((category, options) {
      options.forEach((option, data) {
        if (data.checked) {
          final rate = double.tryParse(data.rate);
          if (rate == null || rate <= 0) {
            isValid = false;
          }
        }
      });
    });

    return isValid;
  }

  List<Map<String, dynamic>> _buildServiceRatesPayload() {
    final serviceRates = <Map<String, dynamic>>[];

    _selectedOptions.forEach((category, options) {
      options.forEach((option, data) {
        if (data.checked) {
          final rate = double.tryParse(data.rate);
          if (rate != null) {
            serviceRates.add({
              'leaf_em_service_id': data.id,
              'rate': rate,
              'constant_details_id': data.constantId,
            });
          }
        }
      });
    });

    return serviceRates;
  }

  void _navigateToNextScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SitterOnboarding(userType: widget.userType),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildContent(size),
      ),
    );
  }

  Widget _buildContent(Size size) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(size.width),
          ProgressDivider(userType: widget.userType, currentStep: 4),
          SizedBox(height: size.height * 0.01),
          _buildTitle(size.height),
          SizedBox(height: size.height * 0.02),
          Expanded(child: _buildServicesList(size)),
          SizedBox(height: size.height * 0.02),
          _buildNextButton(),
          SizedBox(height: size.height * 0.02),
        ],
      ),
    );
  }

  Widget _buildHeader(double screenWidth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          'Step 4:',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.darkGreen,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        SizedBox(width: screenWidth * 0.02),
        Text(
          'Rate Skills',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.lightGreen,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        Spacer(),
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

  Widget _buildTitle(double screenHeight) {
    return Center(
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
          if (_skillSelectionError != null)
            Padding(
              padding: EdgeInsets.only(top: screenHeight * 0.01),
              child: Text(
                _skillSelectionError!,
                style: TextStyle(
                  color: AppColors.coral,
                  fontSize: 14,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServicesList(Size size) {
    return ListView.builder(
      itemCount: _services.length,
      itemBuilder: (context, index) {
        final service = _services[index];
        return _buildServiceCard(service, size);
      },
    );
  }

  Widget _buildServiceCard(ServiceCategory service, Size size) {
    // Check if any skill in this category is selected
    bool hasSelectedSkill = false;
    _selectedOptions[service.title]?.forEach((option, data) {
      if (data.checked) {
        hasSelectedSkill = true;
      }
    });

    return Card(
      margin: EdgeInsets.symmetric(vertical: size.height * 0.005),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color:
              _skillSelectionError != null && !hasSelectedSkill
                  ? AppColors.coral
                  : AppColors.darkGreen,
          width: size.width * 0.002,
        ),
        borderRadius: BorderRadius.circular(size.width * 0.03),
      ),
      child: ExpansionTile(
        title: Text(
          service.title,
          style: TextStyle(
            color:
                _skillSelectionError != null && !hasSelectedSkill
                    ? AppColors.coral
                    : AppColors.lightGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        initiallyExpanded: _expandedCategory == service.title,
        onExpansionChanged: (expanded) {
          setState(() {
            _expandedCategory = expanded ? service.title : null;
          });
        },
        children:
            service.options.map((option) {
              return _buildServiceOption(service.title, option, size);
            }).toList(),
      ),
    );
  }

  Widget _buildServiceOption(String category, ServiceOption option, Size size) {
    _selectedOptions[category] ??= {};
    _selectedOptions[category]![option.label] ??= ServiceOption(
      checked: false,
      rate: option.minRate.toStringAsFixed(2),
      id: option.id,
      constantId: option.constantId,
      label: option.label,
      minRate: option.minRate,
    );

    _rateControllers[category] ??= {};
    _rateControllers[category]![option.label] ??= TextEditingController(
      text: _selectedOptions[category]![option.label]!.rate,
    );

    final serviceOption = _selectedOptions[category]![option.label]!;
    final controller = _rateControllers[category]![option.label]!;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.02,
        vertical: size.height * 0.002,
      ),
      child: Row(
        children: [
          Checkbox(
            value: serviceOption.checked,
            activeColor: AppColors.lightGreen,
            onChanged:
                _isSubmitting
                    ? null
                    : (value) => _onServiceToggled(
                      category,
                      option.label,
                      value,
                      option.minRate,
                    ),
          ),
          Expanded(child: _buildOptionDetails(option)),
          SizedBox(
            width: size.width * 0.25,
            child: _buildRateInput(
              category,
              option.label,
              controller,
              serviceOption,
              size,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionDetails(ServiceOption option) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          option.label,
          style: TextStyle(
            color: AppColors.darkGreen,
            fontFamily: 'Outfit-Medium',
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '(Min. rate: \$${option.minRate.toStringAsFixed(2)})',
          style: TextStyle(color: Colors.grey[500], fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildRateInput(
    String category,
    String optionLabel,
    TextEditingController controller,
    ServiceOption serviceOption,
    Size size,
  ) {
    final option = _services
        .firstWhere((s) => s.title == category)
        .options
        .firstWhere((o) => o.label == optionLabel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          style: TextStyle(
            color: serviceOption.checked ? AppColors.darkGreen : Colors.black54,
            fontFamily: 'Outfit-Medium',
            fontSize: 16,
          ),
          controller: controller,
          readOnly: !serviceOption.checked || _isSubmitting,
          enabled: serviceOption.checked && !_isSubmitting,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: _buildInputDecoration(category, optionLabel, size),
          onChanged:
              (value) =>
                  _onRateChanged(category, optionLabel, value, option.minRate),
        ),
        if (_rateErrors[category]?[optionLabel] != null)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              _rateErrors[category]![optionLabel]!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 12,
                fontFamily: 'Outfit-Medium',
              ),
            ),
          ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(
    String category,
    String option,
    Size size,
  ) {
    final hasError = _rateErrors[category]?[option] != null;
    final borderColor = hasError ? AppColors.coral : AppColors.darkGreen;

    return InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
        vertical: size.height * 0.01,
        horizontal: size.width * 0.02,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(size.width * 0.02),
        borderSide: BorderSide(color: borderColor, width: size.width * 0.003),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(size.width * 0.02),
        borderSide: BorderSide(color: borderColor, width: size.width * 0.003),
      ),
    );
  }

  Widget _buildNextButton() {
    return CustomButton(
      text: 'NEXT',
      onPressed: _isSubmitting ? null : _handleNextPressed,
      isLoading: _isSubmitting,
    );
  }
}

// Data models for better structure
class ServiceCategory {
  final String title;
  final List<ServiceOption> options;

  ServiceCategory({required this.title, required this.options});

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    final title = _formatTitle(json['_id'] ?? '');
    final locations = json['locations'] as List<dynamic>;

    final options =
        locations.map<ServiceOption>((loc) {
          final service = loc['service'] ?? {};
          return ServiceOption(
            label: _formatTitle(service['name'] ?? ''),
            minRate: (loc['rate'] ?? 0.0).toDouble(),
            id: service['_id'] ?? '',
            constantId: loc['constant_id'] ?? '',
            checked: false,
            rate: '0.00',
          );
        }).toList();

    return ServiceCategory(title: title, options: options);
  }

  static String _formatTitle(String title) {
    return title
        .split(' ')
        .map(
          (word) =>
              word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '',
        )
        .join(' ');
  }
}

class ServiceOption {
  final String label;
  final double minRate;
  final String id;
  final String constantId;
  bool checked;
  String rate;

  ServiceOption({
    required this.label,
    required this.minRate,
    required this.id,
    required this.constantId,
    required this.checked,
    required this.rate,
  });
}
