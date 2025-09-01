import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/service_location_service.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/utils/app_config.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/profile_progress_header.dart';

class RateSkills extends StatefulWidget {
  final String userType;

  const RateSkills({super.key, required this.userType});

  @override
  State<RateSkills> createState() => _RateSkillsState();
}

class _RateSkillsState extends State<RateSkills> with TickerProviderStateMixin {
  // State management
  final Map<String, Map<String, ServiceOption>> _selectedOptions = {};
  final Map<String, Map<String, TextEditingController>> _rateControllers = {};
  final Map<String, Map<String, String?>> _rateErrors = {};
  String? _skillSelectionError;

  List<ServiceCategory> _services = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _expandedCategory;
  bool _isNoticeVisible = true;
  bool _isKeyboardVisible = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Services
  final ServiceLocationService _serviceLocationService =
      ServiceLocationService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _refreshAppConfig();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fetchServiceLocationsAndPrefill();
  }

  Future<void> _refreshAppConfig() async {
    try {
      await AppConfig().refresh();
      if (mounted) {
        setState(() {
          // Trigger rebuild to reflect latest config values
        });
      }
    } catch (e) {
      print('Error refreshing app config: $e');
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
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
      _fadeController.forward();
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

        // Check if this is a watering service that should be pre-selected and locked
        final isWateringService = _isWateringService(category.title);

        final serviceOption = ServiceOption(
          checked:
              userService != null ||
              isWateringService, // Pre-select watering services
          rate: _getUserRate(userService, option.minRate),
          id: option.id,
          constantId: option.constantId,
          label: option.label,
          minRate: option.minRate,
          type: option.type, // Include type from option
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
        // Check if this is a watering service that should be pre-selected and locked
        final isWateringService = _isWateringService(category.title);

        final serviceOption = ServiceOption(
          checked: isWateringService, // Pre-select watering services
          rate: option.minRate.toStringAsFixed(2),
          id: option.id,
          constantId: option.constantId,
          label: option.label,
          minRate: option.minRate,
          type: option.type, // Include type from option
        );

        _selectedOptions[category.title]![option.label] = serviceOption;
        _rateControllers[category.title]![option.label] = TextEditingController(
          text: serviceOption.rate,
        );
      }
    }
  }

  // Helper method to identify watering services that should be pre-selected and locked
  bool _isWateringService(String categoryTitle) {
    // Convert to lowercase for case-insensitive comparison
    final lowerTitle = categoryTitle.toLowerCase();
    return lowerTitle.contains('plant') ||
        lowerTitle.contains('square-feet') ||
        lowerTitle.contains('indoor watering') ||
        lowerTitle.contains('outdoor watering');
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
    // Check if this is a watering service that cannot be unchecked
    final isWateringService = _isWateringService(category);

    // If trying to uncheck a watering service, prevent it
    if (isWateringService && value == false) {
      return; // Don't allow unchecking watering services
    }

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
    // Ensure watering services are always checked before saving
    _ensureWateringServicesChecked();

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
        // Fetch updated progress
        final setupProgress = await _authService.fetchSetupProgress();
        if (setupProgress['success'] == true && setupProgress['data'] != null) {
          final steps = context.read<SetupProgressCubit>().state;
          steps.add('leaf_em_service');
          if (mounted) {
            context.read<SetupProgressCubit>().setCompletedSteps(steps);
          }
        }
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

  // Safety method to ensure watering services are always checked
  void _ensureWateringServicesChecked() {
    _selectedOptions.forEach((category, options) {
      if (_isWateringService(category)) {
        options.forEach((option, data) {
          if (!data.checked) {
            data.checked = true;
            // Set default rate if not already set
            if (data.rate.isEmpty || double.tryParse(data.rate) == null) {
              data.rate = data.minRate.toStringAsFixed(2);
              _rateControllers[category]?[option]?.text = data.rate;
            }
          }
        });
      }
    });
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
        // Always include watering services, even if somehow unchecked
        final isWateringService = _isWateringService(category);
        if (data.checked || isWateringService) {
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

  Widget _buildInfoBanner(Size size) {
    // Hide notice if keyboard is visible or if user closed it
    if (_isKeyboardVisible || !_isNoticeVisible) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.all(size.width * 0.05),
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.info_outline,
              color: AppColors.lightGreen,
              size: 18,
            ),
          ),
          SizedBox(width: size.width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Important: Take Home Pay Notice',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-SemiBold',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: size.height * 0.005),
                Text(
                  'A ${AppConfig().platformFeeForSitter}% percentage of each appointment will be deducted before payout. Please ensure your rates are in line with what you expect to take home after deductions.',
                  style: TextStyle(
                    color: AppColors.darkGreen.withOpacity(0.8),
                    fontFamily: 'Outfit-Regular',
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: size.height * 0.01),
                Text(
                  'Note: Indoor and outdoor watering services are required and cannot be unchecked. You can adjust their rates as needed.',
                  style: TextStyle(
                    color: AppColors.darkGreen.withOpacity(0.8),
                    fontFamily: 'Outfit-Regular',
                    fontSize: 12,
                    height: 1.4,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          // Close button
          GestureDetector(
            onTap: () {
              setState(() {
                _isNoticeVisible = false;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.close, color: AppColors.lightGreen, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Listen to keyboard visibility changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
      final newKeyboardVisible = keyboardHeight > 0;
      if (newKeyboardVisible != _isKeyboardVisible) {
        setState(() {
          _isKeyboardVisible = newKeyboardVisible;
        });
      }
    });

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(140),
        child: SafeArea(
          child: ProfileProgressHeader(
            onBack: () {
              Navigator.of(context).pop();
            },
            userType: widget.userType,
            currentStep: 4,
            totalSteps: 5,
            stepTitle: 'Set Your Skills & Rates',
            onProfileTap: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder:
                      (context) => SitterProfile(
                        isLimitedView: true,
                        allowBackNavigation: true,
                      ),
                ),
              );
            },
            onSkip: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => SitterOnboarding(userType: widget.userType),
                ),
              );
            },
          ),
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            // Close keyboard when tapping outside of input fields
            FocusScope.of(context).unfocus();
          },
          child:
              _isLoading
                  ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.lightGreen,
                      ),
                    ),
                  )
                  : FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildContent(size),
                  ),
        ),
      ),
    );
  }

  Widget _buildContent(Size size) {
    return Column(
      children: [
        // Container(
        //   width: double.infinity,
        //   padding: EdgeInsets.fromLTRB(
        //     size.width * 0.05,
        //     size.height * 0.02,
        //     size.width * 0.05,
        //     size.height * 0.015,
        //   ),
        //   decoration: const BoxDecoration(
        //     color: Colors.white,
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.black12,
        //         offset: Offset(0, 2),
        //         blurRadius: 8,
        //       ),
        //     ],
        //   ),
        //   child: _buildTitle(size.height),
        // ),
        _buildInfoBanner(size),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
            child: _buildServicesList(size),
          ),
        ),
        Container(
          padding: EdgeInsets.all(size.width * 0.05),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                offset: Offset(0, -2),
                blurRadius: 8,
              ),
            ],
          ),
          child: _buildNextButton(),
        ),
      ],
    );
  }

  Widget _buildTitle(double screenHeight) {
    return Column(
      children: [
        Text(
          'Set Your Skills & Rates',
          style: TextStyle(
            fontSize: 24,
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w700,
            fontFamily: 'Outfit-Bold',
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        Text(
          'Choose your services and set competitive rates',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 16,
            fontFamily: 'Outfit-Regular',
          ),
        ),
        if (_skillSelectionError != null) ...[
          SizedBox(height: screenHeight * 0.01),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.coral.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.coral.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: AppColors.coral, size: 16),
                const SizedBox(width: 8),
                Flexible(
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
          ),
        ],
      ],
    );
  }

  Widget _buildServicesList(Size size) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
      itemCount: _services.length,
      itemBuilder: (context, index) {
        final service = _services[index];
        return Padding(
          padding: EdgeInsets.only(bottom: size.height * 0.015),
          child: _buildServiceCard(service, size),
        );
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

    final isExpanded = _expandedCategory == service.title;
    final hasError = _skillSelectionError != null && !hasSelectedSkill;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              hasError
                  ? AppColors.coral.withOpacity(0.6)
                  : hasSelectedSkill
                  ? AppColors.lightGreen.withOpacity(0.6)
                  : Colors.grey[300]!,
          width: hasError || hasSelectedSkill ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color:
                hasError
                    ? AppColors.coral.withOpacity(0.1)
                    : hasSelectedSkill
                    ? AppColors.lightGreen.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 8,
            spreadRadius: hasError || hasSelectedSkill ? 1 : 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
            splashColor: AppColors.lightGreen.withOpacity(0.1),
            highlightColor: AppColors.lightGreen.withOpacity(0.05),
          ),
          child: ExpansionTile(
            tilePadding: EdgeInsets.symmetric(
              horizontal: size.width * 0.04,
              vertical: size.height * 0.005,
            ),
            childrenPadding: EdgeInsets.only(
              left: size.width * 0.02,
              right: size.width * 0.02,
              bottom: size.height * 0.01,
            ),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    hasSelectedSkill
                        ? AppColors.lightGreen.withOpacity(0.2)
                        : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getServiceIcon(service.title),
                color:
                    hasSelectedSkill ? AppColors.lightGreen : Colors.grey[600],
                size: 20,
              ),
            ),
            title: Text(
              service.title,
              style: TextStyle(
                color:
                    hasError
                        ? AppColors.coral
                        : hasSelectedSkill
                        ? AppColors.lightGreen
                        : AppColors.darkGreen,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                fontFamily: 'Outfit-SemiBold',
              ),
            ),
            subtitle:
                hasSelectedSkill
                    ? Text(
                      '${_getSelectedCount(service.title)} service${_getSelectedCount(service.title) != 1 ? 's' : ''} selected',
                      style: TextStyle(
                        color: AppColors.lightGreen,
                        fontSize: 12,
                        fontFamily: 'Outfit-Regular',
                      ),
                    )
                    : null,
            trailing: AnimatedRotation(
              turns: isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 300),
              child: Icon(
                Icons.keyboard_arrow_down,
                color:
                    hasSelectedSkill ? AppColors.lightGreen : Colors.grey[600],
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
        ),
      ),
    );
  }

  IconData _getServiceIcon(String serviceTitle) {
    switch (serviceTitle.toLowerCase()) {
      case 'indoor plants':
        return Icons.eco;
      case 'outdoor plants':
        return Icons.nature;
      case 'garden maintenance':
        return Icons.grass;
      default:
        return Icons.local_florist;
    }
  }

  int _getSelectedCount(String category) {
    int count = 0;
    _selectedOptions[category]?.forEach((option, data) {
      if (data.checked) count++;
    });
    return count;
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
      type: option.type, // Include type from option
    );

    _rateControllers[category] ??= {};
    _rateControllers[category]![option.label] ??= TextEditingController(
      text: _selectedOptions[category]![option.label]!.rate,
    );

    final serviceOption = _selectedOptions[category]![option.label]!;
    final controller = _rateControllers[category]![option.label]!;

    return Container(
      margin: EdgeInsets.symmetric(vertical: size.height * 0.005),
      padding: EdgeInsets.all(size.width * 0.03),
      decoration: BoxDecoration(
        color:
            serviceOption.checked
                ? AppColors.lightGreen.withOpacity(0.05)
                : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              serviceOption.checked
                  ? AppColors.lightGreen.withOpacity(0.3)
                  : Colors.grey[200]!,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Transform.scale(
            scale: 1.2,
            child: Checkbox(
              value: serviceOption.checked,
              activeColor: AppColors.lightGreen,
              checkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged:
                  _isWateringService(category) || _isSubmitting
                      ? null // Disable checkbox for watering services
                      : (value) => _onServiceToggled(
                        category,
                        option.label,
                        value,
                        option.minRate,
                      ),
            ),
          ),
          SizedBox(width: size.width * 0.02),
          Expanded(
            flex: 3,
            child: _buildOptionDetails(option, serviceOption.checked),
          ),
          SizedBox(width: size.width * 0.03),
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

  Widget _buildOptionDetails(ServiceOption option, bool isSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          option.label,
          style: TextStyle(
            color: isSelected ? AppColors.darkGreen : Colors.grey[700],
            fontFamily: 'Outfit-Medium',
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
          overflow: TextOverflow.visible,
          softWrap: true,
        ),
        if (option.type == 'service') ...[
          const SizedBox(height: 2),
          Text(
            'price per plant/sq.ft',
            style: TextStyle(
              color: isSelected ? AppColors.lightGreen : AppColors.sage,
              fontSize: 11,
              fontFamily: 'Outfit-Medium',
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.lightGreen.withOpacity(0.1)
                    : Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Min: \$${option.minRate.toStringAsFixed(2)}',
            style: TextStyle(
              color: isSelected ? AppColors.lightGreen : Colors.grey[600],
              fontSize: 11,
              fontFamily: 'Outfit-Regular',
              fontWeight: FontWeight.w500,
            ),
          ),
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

    final hasError = _rateErrors[category]?[optionLabel] != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow:
                (serviceOption.checked || _isWateringService(category))
                    ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        offset: const Offset(0, 1),
                        blurRadius: 3,
                      ),
                    ]
                    : null,
          ),
          child: TextFormField(
            style: TextStyle(
              color:
                  (serviceOption.checked || _isWateringService(category))
                      ? AppColors.darkGreen
                      : Colors.grey[400],
              fontFamily: 'Outfit-SemiBold',
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            controller: controller,
            readOnly:
                (!serviceOption.checked && !_isWateringService(category)) ||
                _isSubmitting,
            enabled:
                (serviceOption.checked || _isWateringService(category)) &&
                !_isSubmitting,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: size.height * 0.015,
                horizontal: size.width * 0.03,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 12, right: 8),
                child: Text(
                  '\$',
                  style: TextStyle(
                    color:
                        (serviceOption.checked || _isWateringService(category))
                            ? AppColors.darkGreen
                            : Colors.grey[400],
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0),
              filled: true,
              fillColor:
                  (serviceOption.checked || _isWateringService(category))
                      ? Colors.white
                      : Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color:
                      hasError
                          ? AppColors.coral
                          : (serviceOption.checked ||
                              _isWateringService(category))
                          ? AppColors.lightGreen.withOpacity(0.5)
                          : Colors.grey[300]!,
                  width: hasError ? 2 : 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color:
                      hasError
                          ? AppColors.coral
                          : (serviceOption.checked ||
                              _isWateringService(category))
                          ? AppColors.lightGreen.withOpacity(0.5)
                          : Colors.grey[500]!,
                  width: hasError ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: hasError ? AppColors.coral : AppColors.lightGreen,
                  width: 2,
                ),
              ),
            ),
            onChanged:
                (value) => _onRateChanged(
                  category,
                  optionLabel,
                  value,
                  option.minRate,
                ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.coral.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: AppColors.coral, size: 12),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _rateErrors[category]![optionLabel]!,
                    style: TextStyle(
                      color: AppColors.coral,
                      fontSize: 11,
                      fontFamily: 'Outfit-Regular',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNextButton() {
    return CustomButton(
      text: 'CONTINUE',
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
            type: service['type'] ?? 'service', // Extract type from service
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
  final String type; // Add service type
  bool checked;
  String rate;

  ServiceOption({
    required this.label,
    required this.minRate,
    required this.id,
    required this.constantId,
    required this.type, // Add required type parameter
    required this.checked,
    required this.rate,
  });
}
