import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/grouped_recurring_card.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

class AppointmentTabConfig {
  final String tabName;
  final String userType;
  final String appointmentSlotStatus;
  final String? appointmentApprovalStatus;
  final String? statusText;
  final Color? statusColor;
  final Color? statusBackgroundColor;
  final Color? statusBorderColor;
  final String primaryButtonText;
  final String? secondaryButtonText;
  final bool showChatButton;
  final bool showMoreMenu;
  final bool isPrimaryButtonEnabled;
  final double primaryButtonFontSize;
  final double secondaryButtonFontSize;
  final Function(Map<String, dynamic> appointment) onPrimaryButtonPressed;
  final Function(Map<String, dynamic> appointment)? onSecondaryButtonPressed;
  final Widget Function(
    String appointmentId,
    int index,
    List<CustomPopupMenuController> controllers,
    Map<String, dynamic> appointment,
  )?
  moreMenuBuilder;
  final EmptyStateConfig emptyStateConfig;

  AppointmentTabConfig({
    required this.tabName,
    required this.userType,
    required this.appointmentSlotStatus,
    this.appointmentApprovalStatus,
    this.statusText,
    this.statusColor,
    this.statusBackgroundColor,
    this.statusBorderColor,
    required this.primaryButtonText,
    this.secondaryButtonText,
    this.showChatButton = true,
    this.showMoreMenu = false,
    this.isPrimaryButtonEnabled = true,
    this.primaryButtonFontSize = 14,
    this.secondaryButtonFontSize = 14,
    required this.onPrimaryButtonPressed,
    this.onSecondaryButtonPressed,
    this.moreMenuBuilder,
    required this.emptyStateConfig,
  });
}

class AppointmentListConfig {
  final String title;
  final String userType;
  final String appointmentSlotStatus;
  final String? appointmentApprovalStatus;
  final String primaryButtonText;
  final String? secondaryButtonText;
  final bool showChatButton;
  final bool showMoreMenu;
  final double primaryButtonFontSize;
  final double secondaryButtonFontSize;
  final Function(Map<String, dynamic> appointment) onPrimaryButtonPressed;
  final Function(Map<String, dynamic> appointment)? onSecondaryButtonPressed;
  final Widget Function(
    String appointmentId,
    int index,
    List<CustomPopupMenuController> controllers,
    Map<String, dynamic> appointment,
  )?
  moreMenuBuilder;
  final EmptyStateConfig emptyStateConfig;
  // Tab support
  final List<AppointmentTabConfig>? tabs;
  final bool showTabs;

  AppointmentListConfig({
    required this.title,
    required this.userType,
    required this.appointmentSlotStatus,
    this.appointmentApprovalStatus,
    required this.primaryButtonText,
    this.secondaryButtonText,
    this.showChatButton = true,
    this.showMoreMenu = false,
    this.primaryButtonFontSize = 14,
    this.secondaryButtonFontSize = 14,
    required this.onPrimaryButtonPressed,
    this.onSecondaryButtonPressed,
    this.moreMenuBuilder,
    required this.emptyStateConfig,
    this.tabs,
    this.showTabs = false,
  });
}

class EmptyStateConfig {
  final String title;
  final String subtitle;
  final String imageAsset;
  final String buttonText;
  final String buttonIconAsset;
  final VoidCallback onButtonPressed;
  final String infoText;
  final IconData infoIcon;
  final bool isSitterEmptyState;

  EmptyStateConfig({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.buttonText,
    required this.buttonIconAsset,
    required this.onButtonPressed,
    required this.infoText,
    required this.infoIcon,
    this.isSitterEmptyState = false,
  });
}

class AppointmentListScreen extends StatefulWidget {
  final AppointmentListConfig config;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const AppointmentListScreen({
    Key? key,
    required this.config,
    this.showBackButton = true,
    this.onBackPressed,
  }) : super(key: key);

  @override
  State<AppointmentListScreen> createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen>
    with TickerProviderStateMixin {
  // Single tab state
  bool isLoading = true;
  String? errorMessage;
  bool hasAppointments = true;
  List<Map<String, dynamic>> appointments = [];
  List<Map<String, dynamic>> filteredAppointments = [];
  List<CustomPopupMenuController> _controllers = [];

  // Multi-tab state
  TabController? _tabController;
  Map<int, bool> _isLoadingTabs = {};
  Map<int, String?> _errorMessageTabs = {};
  Map<int, bool> _hasAppointmentsTabs = {};
  Map<int, List<Map<String, dynamic>>> _appointmentsTabs = {};
  Map<int, List<Map<String, dynamic>>> _filteredAppointmentsTabs = {};
  Map<int, List<CustomPopupMenuController>> _controllersTabs = {};

  late AnimationController _buttonAnimationController;
  late Animation<double> _buttonAnimation;

  // Search and filter state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'date'; // date, distance
  bool _sortAscending = false;
  bool _showSearchBar = false;
  bool _showAdvancedFilters = false;

  // Recurring appointments grouping state
  bool _groupRecurringAppointments = false;

  @override
  void initState() {
    super.initState();
    _buttonAnimationController = AnimationController(
      duration: Duration(milliseconds: 150),
      vsync: this,
    );
    _buttonAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Initialize tabs if needed
    if (widget.config.showTabs && widget.config.tabs != null) {
      _tabController = TabController(
        length: widget.config.tabs!.length,
        vsync: this,
      );
      for (int i = 0; i < widget.config.tabs!.length; i++) {
        _isLoadingTabs[i] = true;
        _errorMessageTabs[i] = null;
        _hasAppointmentsTabs[i] = true;
        _appointmentsTabs[i] = [];
        _filteredAppointmentsTabs[i] = [];
        _controllersTabs[i] = [];
      }
      _fetchAllTabAppointments();
    } else {
      _fetchAppointments();
    }
  }

  @override
  void dispose() {
    _buttonAnimationController.dispose();
    _tabController?.dispose();
    _searchController.dispose();

    // Dispose single tab controllers
    for (var controller in _controllers) {
      controller.dispose();
    }

    // Dispose multi-tab controllers
    for (var controllers in _controllersTabs.values) {
      for (var controller in controllers) {
        controller.dispose();
      }
    }

    super.dispose();
  }

  void _performSearch(String query) {
    setState(() {
      _searchQuery = query;
      _applyFiltersAndSort();
    });
  }

  Map<String, List<Map<String, dynamic>>> _groupAppointmentsByRecurringId(
    List<Map<String, dynamic>> appointments,
  ) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    final List<Map<String, dynamic>> nonRecurring = [];

    for (final appointment in appointments) {
      final isRecurring = appointment['is_recurring'] == true;
      final recurringGroupId = appointment['recurring_group_id']?.toString();

      if (isRecurring &&
          recurringGroupId != null &&
          recurringGroupId.isNotEmpty) {
        if (!grouped.containsKey(recurringGroupId)) {
          grouped[recurringGroupId] = [];
        }
        grouped[recurringGroupId]!.add(appointment);
      } else {
        nonRecurring.add(appointment);
      }
    }

    // Add non-recurring appointments as individual groups
    for (final appointment in nonRecurring) {
      final uniqueKey = 'single_${appointment['_id']}';
      grouped[uniqueKey] = [appointment];
    }

    return grouped;
  }

  void _applyFiltersAndSort() {
    // Apply search and sort for single tab
    if (!widget.config.showTabs) {
      List<Map<String, dynamic>> filtered = List.from(appointments);

      // Apply search filter
      if (_searchQuery.isNotEmpty) {
        filtered =
            filtered.where((appointment) {
              final searchLower = _searchQuery.toLowerCase();

              // Get appointment number
              String appointmentNumber = '';
              if (appointment['appointmentNo'] != null) {
                appointmentNumber =
                    appointment['appointmentNo'].toString().toLowerCase();
              } else {
                final dynamic id = appointment['_id'];
                if (id is String && id.isNotEmpty) {
                  final int startIndex = id.length >= 10 ? id.length - 10 : 0;
                  appointmentNumber = id.substring(startIndex).toLowerCase();
                }
              }

              // Get name based on user type
              String targetName = '';
              if (widget.config.userType == 'plant_parent') {
                // Plant parent searches for sitter name
                if (appointment['plant_sitter'] != null) {
                  final firstName =
                      appointment['plant_sitter']['first_name']?.toString() ??
                      '';
                  final lastName =
                      appointment['plant_sitter']['last_name']?.toString() ??
                      '';
                  targetName = '$firstName $lastName'.toLowerCase();
                } else if (appointment['sitter_info']?['name'] != null) {
                  targetName =
                      appointment['sitter_info']['name']
                          .toString()
                          .toLowerCase();
                }
              } else {
                // Plant sitter searches for parent name
                if (appointment['plant_parent'] != null) {
                  final firstName =
                      appointment['plant_parent']['first_name']?.toString() ??
                      '';
                  final lastName =
                      appointment['plant_parent']['last_name']?.toString() ??
                      '';
                  targetName = '$firstName $lastName'.toLowerCase();
                }
              }

              return appointmentNumber.contains(searchLower) ||
                  targetName.contains(searchLower);
            }).toList();
      }

      // Apply sorting
      filtered.sort((a, b) {
        int comparison = 0;
        switch (_sortBy) {
          case 'date':
            final dateA =
                DateTime.tryParse(a['appointment_slots']?['date'] ?? '') ??
                DateTime.now();
            final dateB =
                DateTime.tryParse(b['appointment_slots']?['date'] ?? '') ??
                DateTime.now();
            comparison = dateA.compareTo(dateB);
            break;
          case 'distance':
            // Distance comparison - using sitter location data if available
            final distanceA = a['distance_km']?.toDouble() ?? 0.0;
            final distanceB = b['distance_km']?.toDouble() ?? 0.0;
            comparison = distanceA.compareTo(distanceB);
            break;
        }
        return _sortAscending ? comparison : -comparison;
      });

      filteredAppointments = filtered;
    } else {
      // Apply search and sort for tabs
      for (int i = 0; i < (widget.config.tabs?.length ?? 0); i++) {
        List<Map<String, dynamic>> filtered = List.from(
          _appointmentsTabs[i] ?? [],
        );

        // Apply search filter
        if (_searchQuery.isNotEmpty) {
          filtered =
              filtered.where((appointment) {
                final searchLower = _searchQuery.toLowerCase();

                // Get appointment number
                String appointmentNumber = '';
                if (appointment['appointmentNo'] != null) {
                  appointmentNumber =
                      appointment['appointmentNo'].toString().toLowerCase();
                } else {
                  final dynamic id = appointment['_id'];
                  if (id is String && id.isNotEmpty) {
                    final int startIndex = id.length >= 10 ? id.length - 10 : 0;
                    appointmentNumber = id.substring(startIndex).toLowerCase();
                  }
                }

                // Get name based on user type
                String targetName = '';
                if (widget.config.userType == 'plant_parent') {
                  // Plant parent searches for sitter name
                  if (appointment['plant_sitter'] != null) {
                    final firstName =
                        appointment['plant_sitter']['first_name']?.toString() ??
                        '';
                    final lastName =
                        appointment['plant_sitter']['last_name']?.toString() ??
                        '';
                    targetName = '$firstName $lastName'.toLowerCase();
                  } else if (appointment['sitter_info']?['name'] != null) {
                    targetName =
                        appointment['sitter_info']['name']
                            .toString()
                            .toLowerCase();
                  }
                } else {
                  // Plant sitter searches for parent name
                  if (appointment['plant_parent'] != null) {
                    final firstName =
                        appointment['plant_parent']['first_name']?.toString() ??
                        '';
                    final lastName =
                        appointment['plant_parent']['last_name']?.toString() ??
                        '';
                    targetName = '$firstName $lastName'.toLowerCase();
                  }
                }

                return appointmentNumber.contains(searchLower) ||
                    targetName.contains(searchLower);
              }).toList();
        }

        // Apply sorting
        filtered.sort((a, b) {
          int comparison = 0;
          switch (_sortBy) {
            case 'date':
              final dateA =
                  DateTime.tryParse(a['appointment_slots']?['date'] ?? '') ??
                  DateTime.now();
              final dateB =
                  DateTime.tryParse(b['appointment_slots']?['date'] ?? '') ??
                  DateTime.now();
              comparison = dateA.compareTo(dateB);
              break;
            case 'distance':
              // Distance comparison - using sitter location data if available
              final distanceA = a['distance_km']?.toDouble() ?? 0.0;
              final distanceB = b['distance_km']?.toDouble() ?? 0.0;
              comparison = distanceA.compareTo(distanceB);
              break;
          }
          return _sortAscending ? comparison : -comparison;
        });

        _filteredAppointmentsTabs[i] = filtered;
      }
    }
  }

  Future<void> _fetchAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result = await AppointmentService().fetchAppointments(
      userType: widget.config.userType,
      appointmentSlotStatus: widget.config.appointmentSlotStatus,
      appointmentApprovalStatus: widget.config.appointmentApprovalStatus,
    );

    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        appointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        // Create individual controllers for each appointment
        _controllers = List.generate(
          appointments.length,
          (index) => CustomPopupMenuController(),
        );
        hasAppointments = appointments.isNotEmpty;
        isLoading = false;
      });
      _applyFiltersAndSort();
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasAppointments = false;
      });
    }
  }

  Future<void> _fetchAllTabAppointments() async {
    if (widget.config.tabs == null) return;

    for (int i = 0; i < widget.config.tabs!.length; i++) {
      await _fetchTabAppointments(i);
    }
  }

  Future<void> _fetchTabAppointments(int tabIndex) async {
    if (widget.config.tabs == null || tabIndex >= widget.config.tabs!.length)
      return;

    final tabConfig = widget.config.tabs![tabIndex];

    setState(() {
      _isLoadingTabs[tabIndex] = true;
      _errorMessageTabs[tabIndex] = null;
    });

    final result = await AppointmentService().fetchAppointments(
      userType: tabConfig.userType,
      appointmentSlotStatus: tabConfig.appointmentSlotStatus,
      appointmentApprovalStatus: tabConfig.appointmentApprovalStatus,
    );

    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        _appointmentsTabs[tabIndex] =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        // Create individual controllers for each appointment in this tab
        _controllersTabs[tabIndex] = List.generate(
          _appointmentsTabs[tabIndex]!.length,
          (index) => CustomPopupMenuController(),
        );
        _hasAppointmentsTabs[tabIndex] =
            _appointmentsTabs[tabIndex]!.isNotEmpty;
        _isLoadingTabs[tabIndex] = false;
      });
      _applyFiltersAndSort();
    } else {
      setState(() {
        _errorMessageTabs[tabIndex] =
            result['message'] ?? 'Failed to fetch appointments';
        _isLoadingTabs[tabIndex] = false;
        _hasAppointmentsTabs[tabIndex] = false;
      });
    }
  }

  Widget _buildAppointmentListView({
    required List<Map<String, dynamic>> displayAppointments,
    required List<CustomPopupMenuController> controllers,
    required AppointmentTabConfig? tabConfig,
    int? tabIndex,
    required double screenWidth,
    required double screenHeight,
  }) {
    if (_groupRecurringAppointments) {
      // Group appointments by recurring_group_id
      final groupedAppointments = _groupAppointmentsByRecurringId(
        displayAppointments,
      );
      final groupEntries = groupedAppointments.entries.toList();

      return ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.03,
          vertical: screenHeight * 0.01,
        ),
        itemCount: groupEntries.length,
        itemBuilder: (context, index) {
          final entry = groupEntries[index];
          final appointmentGroup = entry.value;

          // Check if this is a recurring group (more than 1 appointment)
          final isRecurringGroup =
              appointmentGroup.length > 1 &&
              appointmentGroup.first['is_recurring'] == true;

          if (isRecurringGroup) {
            // Use the first appointment for status calculation
            final primaryAppointment = appointmentGroup.first;
            final statusData = _calculateAppointmentStatus(
              primaryAppointment,
              tabConfig,
            );

            return GroupedRecurringCard(
              appointments: appointmentGroup,
              statusText: statusData['statusText'],
              statusColor: statusData['statusColor'],
              statusBackgroundColor: statusData['statusBackgroundColor'],
              statusBorderColor: statusData['statusBorderColor'],
              primaryButtonText:
                  tabConfig?.primaryButtonText ??
                  widget.config.primaryButtonText,
              secondaryButtonText:
                  tabConfig?.secondaryButtonText ??
                  widget.config.secondaryButtonText,
              showChatButton:
                  tabConfig?.showChatButton ?? widget.config.showChatButton,
              showMoreMenu:
                  tabConfig?.showMoreMenu ?? widget.config.showMoreMenu,
              showPrimaryButton: true,
              isPrimaryButtonEnabled: statusData['isPrimaryButtonEnabled'],
              moreMenuWidget:
                  tabConfig?.moreMenuBuilder?.call(
                    primaryAppointment['_id'],
                    index,
                    controllers,
                    primaryAppointment,
                  ) ??
                  widget.config.moreMenuBuilder?.call(
                    primaryAppointment['_id'],
                    index,
                    controllers,
                    primaryAppointment,
                  ),
              popupController:
                  ((tabConfig?.showMoreMenu ?? widget.config.showMoreMenu) &&
                          index < controllers.length)
                      ? controllers[index]
                      : null,
              buttonAnimationController: _buttonAnimationController,
              buttonAnimation: _buttonAnimation,
              onPrimaryButtonPressed:
                  () => (tabConfig?.onPrimaryButtonPressed ??
                      widget.config.onPrimaryButtonPressed)(primaryAppointment),
              onSecondaryButtonPressed:
                  (tabConfig?.onSecondaryButtonPressed ??
                              widget.config.onSecondaryButtonPressed) !=
                          null
                      ? () => (tabConfig?.onSecondaryButtonPressed ??
                          widget.config.onSecondaryButtonPressed)!(
                        primaryAppointment,
                      )
                      : null,
            );
          } else {
            // Single appointment - use regular card
            final appointment = appointmentGroup.first;
            final statusData = _calculateAppointmentStatus(
              appointment,
              tabConfig,
            );

            return AppointmentCardWidget(
              appointment: appointment,
              statusText: statusData['statusText'],
              statusColor: statusData['statusColor'],
              statusBackgroundColor: statusData['statusBackgroundColor'],
              statusBorderColor: statusData['statusBorderColor'],
              primaryButtonText:
                  tabConfig?.primaryButtonText ??
                  widget.config.primaryButtonText,
              secondaryButtonText:
                  tabConfig?.secondaryButtonText ??
                  widget.config.secondaryButtonText,
              showChatButton:
                  tabConfig?.showChatButton ?? widget.config.showChatButton,
              showMoreMenu:
                  tabConfig?.showMoreMenu ?? widget.config.showMoreMenu,
              isPrimaryButtonEnabled: statusData['isPrimaryButtonEnabled'],
              primaryButtonFontSize:
                  tabConfig?.primaryButtonFontSize ??
                  widget.config.primaryButtonFontSize,
              secondaryButtonFontSize:
                  tabConfig?.secondaryButtonFontSize ??
                  widget.config.secondaryButtonFontSize,
              moreMenuWidget:
                  tabConfig?.moreMenuBuilder?.call(
                    appointment['_id'],
                    index,
                    controllers,
                    appointment,
                  ) ??
                  widget.config.moreMenuBuilder?.call(
                    appointment['_id'],
                    index,
                    controllers,
                    appointment,
                  ),
              popupController:
                  ((tabConfig?.showMoreMenu ?? widget.config.showMoreMenu) &&
                          index < controllers.length)
                      ? controllers[index]
                      : null,
              buttonAnimationController: _buttonAnimationController,
              buttonAnimation: _buttonAnimation,
              onPrimaryButtonPressed:
                  () => (tabConfig?.onPrimaryButtonPressed ??
                      widget.config.onPrimaryButtonPressed)(appointment),
              onSecondaryButtonPressed:
                  (tabConfig?.onSecondaryButtonPressed ??
                              widget.config.onSecondaryButtonPressed) !=
                          null
                      ? () => (tabConfig?.onSecondaryButtonPressed ??
                          widget.config.onSecondaryButtonPressed)!(appointment)
                      : null,
            );
          }
        },
      );
    } else {
      // Regular list view without grouping
      return ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.03,
          vertical: screenHeight * 0.01,
        ),
        itemCount: displayAppointments.length,
        itemBuilder: (context, index) {
          final appointment = displayAppointments[index];
          final statusData = _calculateAppointmentStatus(
            appointment,
            tabConfig,
          );

          return AppointmentCardWidget(
            appointment: appointment,
            statusText: statusData['statusText'],
            statusColor: statusData['statusColor'],
            statusBackgroundColor: statusData['statusBackgroundColor'],
            statusBorderColor: statusData['statusBorderColor'],
            primaryButtonText:
                tabConfig?.primaryButtonText ?? widget.config.primaryButtonText,
            secondaryButtonText:
                tabConfig?.secondaryButtonText ??
                widget.config.secondaryButtonText,
            showChatButton:
                tabConfig?.showChatButton ?? widget.config.showChatButton,
            showMoreMenu: tabConfig?.showMoreMenu ?? widget.config.showMoreMenu,
            isPrimaryButtonEnabled: statusData['isPrimaryButtonEnabled'],
            moreMenuWidget:
                tabConfig?.moreMenuBuilder?.call(
                  appointment['_id'],
                  index,
                  controllers,
                  appointment,
                ) ??
                widget.config.moreMenuBuilder?.call(
                  appointment['_id'],
                  index,
                  controllers,
                  appointment,
                ),
            popupController:
                ((tabConfig?.showMoreMenu ?? widget.config.showMoreMenu) &&
                        index < controllers.length)
                    ? controllers[index]
                    : null,
            buttonAnimationController: _buttonAnimationController,
            buttonAnimation: _buttonAnimation,
            onPrimaryButtonPressed:
                () => (tabConfig?.onPrimaryButtonPressed ??
                    widget.config.onPrimaryButtonPressed)(appointment),
            onSecondaryButtonPressed:
                (tabConfig?.onSecondaryButtonPressed ??
                            widget.config.onSecondaryButtonPressed) !=
                        null
                    ? () => (tabConfig?.onSecondaryButtonPressed ??
                        widget.config.onSecondaryButtonPressed)!(appointment)
                    : null,
          );
        },
      );
    }
  }

  Map<String, dynamic> _calculateAppointmentStatus(
    Map<String, dynamic> appointment,
    AppointmentTabConfig? tabConfig,
  ) {
    // Dynamic status configuration for all appointments
    String statusText = '';
    Color? statusColor;
    Color? statusBackgroundColor;
    Color? statusBorderColor;
    bool isPrimaryButtonEnabled = tabConfig?.isPrimaryButtonEnabled ?? true;

    // Extract status fields
    final slot = appointment['appointment_slots'] ?? {};
    final approvalStatus = slot['approval_status'] ?? '';
    final slotStatus = slot['status'] ?? '';

    // Compute status and colors for all appointment types
    if (slotStatus == 'requested' && approvalStatus == 'pending') {
      statusText = 'Pending';
      statusColor = AppColors.yellow;
      statusBackgroundColor = AppColors.yellow.withOpacity(0.1);
      statusBorderColor = AppColors.yellow.withOpacity(0.3);
      isPrimaryButtonEnabled =
          widget.config.userType == 'plant_sitter' ? true : false;
    } else if (slotStatus == 'requested' && approvalStatus == 'accepted') {
      statusText = 'Payment Due';
      statusColor = AppColors.yellow;
      statusBackgroundColor = AppColors.yellow.withOpacity(0.1);
      statusBorderColor = AppColors.yellow.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'negotiated') {
      statusText = 'Negotiated';
      statusColor = Colors.blue[700];
      statusBackgroundColor = Colors.blue[200];
      statusBorderColor = Colors.blue[300];
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'confirmed') {
      statusText = 'Confirmed';
      statusColor = AppColors.lightGreen;
      statusBackgroundColor = AppColors.lightGreen.withOpacity(0.15);
      statusBorderColor = AppColors.lightGreen.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'rejected') {
      statusText = 'Rejected';
      statusColor = AppColors.coral;
      statusBackgroundColor = AppColors.coral.withOpacity(0.1);
      statusBorderColor = AppColors.coral.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'refunded') {
      statusText = 'Refunded';
      statusColor = AppColors.yellow;
      statusBackgroundColor = AppColors.yellow.withOpacity(0.1);
      statusBorderColor = AppColors.yellow.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'completed') {
      statusText = 'Completed';
      statusColor = AppColors.lightGreen;
      statusBackgroundColor = AppColors.lightGreen.withOpacity(0.15);
      statusBorderColor = AppColors.lightGreen.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'cancelled') {
      statusText = 'Cancelled';
      statusColor = AppColors.coral;
      statusBackgroundColor = AppColors.coral.withOpacity(0.1);
      statusBorderColor = AppColors.coral.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'rescheduled') {
      statusText = 'Rescheduled';
      statusColor = AppColors.coral;
      statusBackgroundColor = AppColors.coral.withOpacity(0.1);
      statusBorderColor = AppColors.coral.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'missed') {
      statusText = 'Missed';
      statusColor = AppColors.coral;
      statusBackgroundColor = AppColors.coral.withOpacity(0.1);
      statusBorderColor = AppColors.coral.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'current') {
      statusText = 'In Progress';
      statusColor = AppColors.teal;
      statusBackgroundColor = AppColors.teal.withOpacity(0.1);
      statusBorderColor = AppColors.teal.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    }

    return {
      'statusText': statusText,
      'statusColor': statusColor,
      'statusBackgroundColor': statusBackgroundColor,
      'statusBorderColor': statusBorderColor,
      'isPrimaryButtonEnabled': isPrimaryButtonEnabled,
    };
  }

  Widget _buildEmptyState({EmptyStateConfig? customConfig}) {
    final config = customConfig ?? widget.config.emptyStateConfig;
    if (config.isSitterEmptyState) {
      return EmptyStateSitter(
        title: config.title,
        subtitle: config.subtitle,
        imageAsset: config.imageAsset,
        buttonText: config.buttonText,
        buttonIconAsset: config.buttonIconAsset,
        onButtonPressed: config.onButtonPressed,
        infoText: config.infoText,
        infoIcon: config.infoIcon,
      );
    } else {
      return EmptyState(
        title: config.title,
        subtitle: config.subtitle,
        imageAsset: config.imageAsset,
        buttonText: config.buttonText,
        buttonIconAsset: config.buttonIconAsset,
        onButtonPressed: config.onButtonPressed,
        infoText: config.infoText,
        infoIcon: config.infoIcon,
      );
    }
  }

  Widget _buildAppointmentList({
    required List<Map<String, dynamic>> appointments,
    required List<CustomPopupMenuController> controllers,
    required AppointmentTabConfig? tabConfig,
    int? tabIndex,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final displayAppointments =
        tabIndex != null
            ? (_filteredAppointmentsTabs[tabIndex] ?? [])
            : filteredAppointments;
    final appointmentCount = displayAppointments.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Modern Search and Filter Header
        Container(
          margin: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.03,
            vertical: screenHeight * 0.01,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkGreen.withOpacity(0.08),
                blurRadius: 20,
                offset: Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            children: [
              // Main header with search and quick actions
              Container(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Top row with count and search
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkGreen.withOpacity(
                                        0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$appointmentCount',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Bold',
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'appointment${appointmentCount != 1 ? 's' : ''}',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Bold',
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              if (appointmentCount > 0)
                                Row(
                                  children: [
                                    Icon(
                                      _searchQuery.isNotEmpty
                                          ? Icons.filter_alt
                                          : Icons.list_alt,
                                      size: 14,
                                      color: Colors.grey[600],
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      _searchQuery.isNotEmpty
                                          ? 'Filtered results'
                                          : 'All appointments',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontFamily: 'Outfit-Regular',
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        // Quick action buttons
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              // Search toggle
                              _buildQuickActionButton(
                                icon: Icons.search_rounded,
                                isActive: _showSearchBar,
                                onPressed: () {
                                  setState(() {
                                    _showSearchBar = !_showSearchBar;
                                    if (!_showSearchBar) {
                                      _searchController.clear();
                                      _performSearch('');
                                    }
                                  });
                                },
                              ),
                              // Advanced filters toggle
                              _buildQuickActionButton(
                                icon: Icons.tune_rounded,
                                isActive: _showAdvancedFilters,
                                onPressed: () {
                                  setState(() {
                                    _showAdvancedFilters =
                                        !_showAdvancedFilters;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Search bar (conditionally shown with animation)
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      height: _showSearchBar ? 64 : 0,
                      child:
                          _showSearchBar
                              ? Container(
                                margin: EdgeInsets.only(top: 16),
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        _searchQuery.isNotEmpty
                                            ? AppColors.darkGreen.withOpacity(
                                              0.3,
                                            )
                                            : Colors.grey[300]!,
                                  ),
                                ),
                                child: Center(
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: _performSearch,
                                    textAlignVertical: TextAlignVertical.center,
                                    style: TextStyle(
                                      fontFamily: 'Outfit-Regular',
                                      fontSize: 15,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          widget.config.userType ==
                                                  'plant_parent'
                                              ? 'Search # or sitter name'
                                              : 'Search # or parent name',
                                      hintStyle: TextStyle(
                                        fontFamily: 'Outfit-Regular',
                                        color: Colors.grey[500],
                                        fontSize: 15,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.search_rounded,
                                        color: AppColors.darkGreen.withOpacity(
                                          0.7,
                                        ),
                                        size: 22,
                                      ),
                                      suffixIcon:
                                          _searchQuery.isNotEmpty
                                              ? IconButton(
                                                icon: Icon(
                                                  Icons.clear_rounded,
                                                  size: 22,
                                                  color: Colors.grey[600],
                                                ),
                                                onPressed: () {
                                                  _searchController.clear();
                                                  _performSearch('');
                                                },
                                              )
                                              : null,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                              )
                              : SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
              // Advanced filters (collapsible)
              AnimatedContainer(
                duration: Duration(milliseconds: 400),
                curve: Curves.easeInOut,
                height: _showAdvancedFilters ? null : 0,
                child:
                    _showAdvancedFilters
                        ? Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          padding: EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Section title
                              Row(
                                children: [
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 18,
                                    color: AppColors.darkGreen,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Advanced Filters',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Bold',
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              // Filter options - vertical layout to prevent overflow
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Sort options
                                  _buildSortChipSelector(),
                                  SizedBox(height: 12),
                                  // Group recurring toggle
                                  Row(
                                    children: [
                                      Text(
                                        'Options',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontFamily: 'Outfit-Medium',
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      _buildToggleChip(
                                        label: 'Group Recurring',
                                        icon: Icons.layers_rounded,
                                        isActive: _groupRecurringAppointments,
                                        onToggle: () {
                                          setState(() {
                                            _groupRecurringAppointments =
                                                !_groupRecurringAppointments;
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                        : SizedBox.shrink(),
              ),
            ],
          ),
        ),
        // Appointment list
        Expanded(
          child: _buildAppointmentListView(
            displayAppointments:
                tabIndex != null
                    ? (_filteredAppointmentsTabs[tabIndex] ?? [])
                    : filteredAppointments,
            controllers: controllers,
            tabConfig: tabConfig,
            tabIndex: tabIndex,
            screenWidth: screenWidth,
            screenHeight: screenHeight,
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent(int tabIndex) {
    final tabConfig = widget.config.tabs![tabIndex];
    final isLoading = _isLoadingTabs[tabIndex] ?? true;
    final errorMessage = _errorMessageTabs[tabIndex];
    final hasAppointments = _hasAppointmentsTabs[tabIndex] ?? true;
    final appointments = _appointmentsTabs[tabIndex] ?? [];
    final controllers = _controllersTabs[tabIndex] ?? [];

    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return _buildErrorState(
        errorMessage: errorMessage,
        onRetry: () => _fetchTabAppointments(tabIndex),
      );
    }

    if (hasAppointments) {
      return _buildAppointmentList(
        appointments: _filteredAppointmentsTabs[tabIndex] ?? [],
        controllers: controllers,
        tabConfig: tabConfig,
        tabIndex: tabIndex,
      );
    }

    return _buildEmptyState(customConfig: tabConfig.emptyStateConfig);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        titleSpacing: widget.showBackButton ? -screenWidth * 0.03 : null,
        title: Text(
          widget.config.title,
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        leading:
            widget.showBackButton
                ? IconButton(
                  icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
                  onPressed:
                      widget.onBackPressed ?? () => Navigator.pop(context),
                )
                : null,
        automaticallyImplyLeading: widget.showBackButton,
        bottom:
            widget.config.showTabs && widget.config.tabs != null
                ? TabBar(
                  controller: _tabController,
                  labelColor: AppColors.cream,
                  unselectedLabelColor: AppColors.cream.withOpacity(0.6),
                  indicatorColor: AppColors.cream,
                  labelStyle: TextStyle(
                    fontFamily: 'Outfit-Medium',
                    fontSize: 16,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontFamily: 'Outfit-Medium',
                    fontSize: 16,
                  ),
                  tabs:
                      widget.config.tabs!.asMap().entries.map((entry) {
                        final index = entry.key;
                        final tabConfig = entry.value;
                        final appointmentCount =
                            _appointmentsTabs[index]?.length ?? 0;

                        return Tab(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(tabConfig.tabName),
                              if (appointmentCount > 0) ...[
                                SizedBox(width: 8),
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: AppColors.cream,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$appointmentCount',
                                      style: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontSize: 12,
                                        fontFamily: 'Outfit-Medium',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                )
                : null,
      ),
      body:
          widget.config.showTabs && widget.config.tabs != null
              ? TabBarView(
                controller: _tabController,
                children:
                    widget.config.tabs!.asMap().entries.map((entry) {
                      final index = entry.key;
                      return _buildTabContent(index);
                    }).toList(),
              )
              : _buildSingleTabContent(),
    );
  }

  Widget _buildSingleTabContent() {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return _buildErrorState(
        errorMessage: errorMessage!,
        onRetry: _fetchAppointments,
      );
    }

    if (hasAppointments) {
      return _buildAppointmentList(
        appointments: filteredAppointments,
        controllers: _controllers,
        tabConfig: null,
      );
    }

    return _buildEmptyState();
  }

  Widget _buildErrorState({
    required String errorMessage,
    required VoidCallback onRetry,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
        child: Container(
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkGreen.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon with subtle background
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.coral.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: AppColors.coral,
                ),
              ),
              SizedBox(height: 24),
              // Main title
              Text(
                'Oops! Something went wrong',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: 12),
              // Subtitle
              Text(
                'We couldn\'t load your appointments right now.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Regular',
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
              SizedBox(height: 16),
              // Error message in a visible container
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.coral.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.coral.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: AppColors.coral),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        errorMessage,
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.coral,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 28),
              // Enhanced retry button
              Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkGreen.withOpacity(0.2),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: Icon(Icons.refresh_rounded),
                  label: Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: TextStyle(
                      fontFamily: 'Outfit-Medium',
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Public method to refresh appointments
  Future<void> refreshAppointments() async {
    if (widget.config.showTabs && widget.config.tabs != null) {
      await _fetchAllTabAppointments();
    } else {
      await _fetchAppointments();
    }
  }

  // Helper method to build quick action buttons
  Widget _buildQuickActionButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 40,
      height: 40,
      margin: EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isActive ? AppColors.darkGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          size: 20,
          color: isActive ? Colors.white : AppColors.darkGreen.withOpacity(0.7),
        ),
        onPressed: onPressed,
      ),
    );
  }

  // Helper method to build sort chip selector
  Widget _buildSortChipSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sort By',
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildSortChip(
              label: 'Date',
              icon: Icons.calendar_today_rounded,
              value: 'date',
            ),
            _buildSortChip(
              label: 'Distance',
              icon: Icons.location_on_rounded,
              value: 'distance',
            ),
          ],
        ),
      ],
    );
  }

  // Helper method to build individual sort chips
  Widget _buildSortChip({
    required String label,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _sortBy == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          if (_sortBy == value) {
            _sortAscending = !_sortAscending;
          } else {
            _sortBy = value;
            _sortAscending = false;
          }
          _applyFiltersAndSort();
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.darkGreen : Colors.grey[300]!,
          ),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: AppColors.darkGreen.withOpacity(0.2),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ]
                  : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.darkGreen,
            ),
            SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit-Medium',
                color: isSelected ? Colors.white : AppColors.darkGreen,
              ),
            ),
            if (isSelected) ...[
              SizedBox(width: 4),
              Icon(
                _sortAscending
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: Colors.white,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Helper method to build toggle chips
  Widget _buildToggleChip({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onToggle,
  }) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? AppColors.darkGreen : Colors.grey[300]!,
          ),
          boxShadow:
              isActive
                  ? [
                    BoxShadow(
                      color: AppColors.darkGreen.withOpacity(0.2),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ]
                  : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive ? Colors.white : AppColors.darkGreen,
            ),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Medium',
                color: isActive ? Colors.white : AppColors.darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
