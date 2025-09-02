import 'dart:async';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/services/global_appointment_listener.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import 'appointment_list_header.dart';
import 'appointment_list_models.dart';
import 'appointment_list_view.dart';
import 'awesome_loader.dart';
import 'error_state_widget.dart';

export 'appointment_list_models.dart';

class AppointmentListScreen extends StatefulWidget {
  final AppointmentListConfig config;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const AppointmentListScreen({
    super.key,
    required this.config,
    this.showBackButton = true,
    this.onBackPressed,
  });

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

  // Helper to safely call setState only when widget is still mounted
  void _safeSetState(VoidCallback fn) {
    if (mounted) {
      setState(fn);
    }
  }

  // Search and filter state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'date'; // date only
  bool _sortAscending = true;
  bool _showSearchBar = false;
  bool _showAdvancedFilters = false;

  // Recurring appointments grouping state
  bool _groupRecurringAppointments = false;

  // Date range filter state
  bool _showDateRangeFilter = true;
  bool _isDateRangePickerVisible = false;
  bool _hasSelectedDateRange = false;
  String _dateRangeText = 'Select date range';
  final DateRangePickerController _datePickerController =
      DateRangePickerController();
  DateTimeRange? _selectedDateRange;

  // Real-time appointment updates
  StreamSubscription<AppointmentChangeEvent>? _appointmentChangeSubscription;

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

    // Initialize real-time appointment change listener
    _initializeAppointmentChangeListener();
  }

  @override
  void dispose() {
    _buttonAnimationController.dispose();
    _tabController?.dispose();
    _searchController.dispose();
    _datePickerController.dispose();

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

    // Dispose appointment change subscription
    _appointmentChangeSubscription?.cancel();

    super.dispose();
  }

  void _performSearch(String query) {
    setState(() {
      _searchQuery = query;
      _applyFiltersAndSort();
    });
  }

  void _updateDateRangeText(PickerDateRange range) {
    if (range.startDate != null && range.endDate != null) {
      final formatter = DateFormat('MMM d');
      final startText = formatter.format(range.startDate!);
      final endText = formatter.format(range.endDate!);
      final yearText = DateFormat(', yyyy').format(range.endDate!);

      setState(() {
        _dateRangeText = '$startText - $endText$yearText';
        _selectedDateRange = DateTimeRange(
          start: range.startDate!,
          end: range.endDate!,
        );
        _hasSelectedDateRange = true;
      });
    }
  }

  void _applyDateFilter() {
    setState(() {
      _isDateRangePickerVisible = false;
    });
    _applyFiltersAndSort();
  }

  void _clearDateFilter() {
    setState(() {
      _hasSelectedDateRange = false;
      _dateRangeText = 'Select date range';
      _isDateRangePickerVisible = false;
      _selectedDateRange = null;
    });
    _applyFiltersAndSort();
  }

  void _showDateRangeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Date Range',
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: Colors.grey[600]),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 300,
                  child: SfDateRangePicker(
                    controller: _datePickerController,
                    selectionMode: DateRangePickerSelectionMode.range,
                    view: DateRangePickerView.month,
                    maxDate: DateTime.now(),
                    backgroundColor: Colors.white,
                    selectionColor: AppColors.darkGreen,
                    rangeSelectionColor: AppColors.darkGreen.withOpacity(0.1),
                    startRangeSelectionColor: AppColors.darkGreen,
                    endRangeSelectionColor: AppColors.darkGreen,
                    todayHighlightColor: AppColors.darkGreen.withOpacity(0.7),
                    headerStyle: DateRangePickerHeaderStyle(
                      textStyle: TextStyle(
                        fontFamily: 'Outfit-SemiBold',
                        fontSize: 16,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    monthViewSettings: DateRangePickerMonthViewSettings(
                      viewHeaderStyle: DateRangePickerViewHeaderStyle(
                        textStyle: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          fontSize: 12,
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ),
                    monthCellStyle: DateRangePickerMonthCellStyle(
                      textStyle: TextStyle(
                        fontFamily: 'Outfit-Regular',
                        fontSize: 14,
                        color: Colors.black,
                      ),
                      todayTextStyle: TextStyle(
                        fontFamily: 'Outfit-SemiBold',
                        fontSize: 14,
                        color: AppColors.darkGreen,
                      ),
                      leadingDatesTextStyle: TextStyle(
                        fontFamily: 'Outfit-Regular',
                        fontSize: 14,
                        color: Colors.grey[400],
                      ),
                      trailingDatesTextStyle: TextStyle(
                        fontFamily: 'Outfit-Regular',
                        fontSize: 14,
                        color: Colors.grey[400],
                      ),
                    ),
                    onSelectionChanged: (args) {
                      if (args.value is PickerDateRange) {
                        _updateDateRangeText(args.value);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _clearDateFilter();
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.darkGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          'Clear',
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontFamily: 'Outfit-Medium',
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          _applyDateFilter();
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          'Apply Filter',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Outfit-Medium',
                            fontSize: 14,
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
      },
    );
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

      // Apply date range filter
      if (_hasSelectedDateRange && _selectedDateRange != null) {
        filtered =
            filtered.where((appointment) {
              final appointmentDate = DateTime.tryParse(
                appointment['appointment_slots']?['date'] ?? '',
              );
              if (appointmentDate != null) {
                return appointmentDate.isAfter(
                      _selectedDateRange!.start.subtract(Duration(days: 1)),
                    ) &&
                    appointmentDate.isBefore(
                      _selectedDateRange!.end.add(Duration(days: 1)),
                    );
              }
              return false;
            }).toList();
      }

      // Apply sorting
      filtered.sort((a, b) {
        final dateA =
            DateTime.tryParse(a['appointment_slots']?['date'] ?? '') ??
            DateTime.now();
        final dateB =
            DateTime.tryParse(b['appointment_slots']?['date'] ?? '') ??
            DateTime.now();
        final comparison = dateA.compareTo(dateB);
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

        // Apply date range filter
        if (_hasSelectedDateRange && _selectedDateRange != null) {
          filtered =
              filtered.where((appointment) {
                final appointmentDate = DateTime.tryParse(
                  appointment['appointment_slots']?['date'] ?? '',
                );
                if (appointmentDate != null) {
                  return appointmentDate.isAfter(
                        _selectedDateRange!.start.subtract(Duration(days: 1)),
                      ) &&
                      appointmentDate.isBefore(
                        _selectedDateRange!.end.add(Duration(days: 1)),
                      );
                }
                return false;
              }).toList();
        }

        // Apply sorting
        filtered.sort((a, b) {
          final dateA =
              DateTime.tryParse(a['appointment_slots']?['date'] ?? '') ??
              DateTime.now();
          final dateB =
              DateTime.tryParse(b['appointment_slots']?['date'] ?? '') ??
              DateTime.now();
          final comparison = dateA.compareTo(dateB);
          return _sortAscending ? comparison : -comparison;
        });

        _filteredAppointmentsTabs[i] = filtered;
      }
    }
  }

  Future<void> _fetchAppointments({bool showFullLoader = true}) async {
    if (showFullLoader) {
      _safeSetState(() {
        isLoading = true;
        errorMessage = null;
      });
    } else {
      // If we're refreshing, keep the existing list visible and just clear errors
      _safeSetState(() {
        errorMessage = null;
      });
    }

    final result = await AppointmentService().fetchAppointments(
      userType: widget.config.userType,
      appointmentSlotStatus: widget.config.appointmentSlotStatus,
      appointmentApprovalStatus: widget.config.appointmentApprovalStatus,
      cancelledBy: widget.config.cancelledBy,
    );

    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      _safeSetState(() {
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
      _safeSetState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasAppointments = false;
      });
    }
  }

  Future<void> _fetchAllTabAppointments({bool showFullLoader = true}) async {
    if (widget.config.tabs == null) return;

    for (int i = 0; i < widget.config.tabs!.length; i++) {
      await _fetchTabAppointments(i, showFullLoader: showFullLoader);
    }
  }

  Future<void> _fetchTabAppointments(
    int tabIndex, {
    bool showFullLoader = true,
  }) async {
    if (widget.config.tabs == null || tabIndex >= widget.config.tabs!.length)
      return;

    final tabConfig = widget.config.tabs![tabIndex];

    if (showFullLoader) {
      _safeSetState(() {
        _isLoadingTabs[tabIndex] = true;
        _errorMessageTabs[tabIndex] = null;
      });
    } else {
      // Keep list visible when refreshing
      _safeSetState(() {
        _errorMessageTabs[tabIndex] = null;
      });
    }

    final result = await AppointmentService().fetchAppointments(
      userType: tabConfig.userType,
      appointmentSlotStatus: tabConfig.appointmentSlotStatus,
      appointmentApprovalStatus: tabConfig.appointmentApprovalStatus,
      cancelledBy: tabConfig.cancelledBy,
    );

    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      _safeSetState(() {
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
      _safeSetState(() {
        _errorMessageTabs[tabIndex] =
            result['message'] ?? 'Failed to fetch appointments';
        _isLoadingTabs[tabIndex] = false;
        _hasAppointmentsTabs[tabIndex] = false;
      });
    }
  }

  Widget _buildEmptyState({EmptyStateConfig? customConfig}) {
    final config = customConfig ?? widget.config.emptyStateConfig;

    // Build the core empty state widget
    final Widget emptyWidget =
        config.isSitterEmptyState
            ? EmptyStateSitter(
              title: config.title,
              subtitle: config.subtitle,
              imageAsset: config.imageAsset,
              buttonText: config.buttonText,
              buttonIconAsset: config.buttonIconAsset,
              onButtonPressed: config.onButtonPressed,
              infoText: config.infoText,
              infoIcon: config.infoIcon,
            )
            : EmptyState(
              title: config.title,
              subtitle: config.subtitle,
              imageAsset: config.imageAsset,
              buttonText: config.buttonText,
              buttonIconAsset: config.buttonIconAsset,
              onButtonPressed: config.onButtonPressed,
              infoText: config.infoText,
              infoIcon: config.infoIcon,
            );

    // Wrap with RefreshIndicator so user can pull-to-refresh even on empty list
    return RefreshIndicator(
      onRefresh: refreshAppointments,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 60), // give some top space before widget
          emptyWidget,
          SizedBox(height: 60), // extra space bottom to allow pull beyond
        ],
      ),
    );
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
        // Modern Search and Filter Header (refactored)
        AppointmentListHeader(
          appointmentCount: appointmentCount,
          userType: widget.config.userType,
          showSearchBar: _showSearchBar,
          showAdvancedFilters: _showAdvancedFilters,
          searchController: _searchController,
          searchQuery: _searchQuery,
          onToggleSearchBar: () {
            setState(() {
              _showSearchBar = !_showSearchBar;
              if (!_showSearchBar) {
                _searchController.clear();
                _performSearch('');
              }
            });
          },
          onToggleAdvancedFilters: () {
            setState(() {
              _showAdvancedFilters = !_showAdvancedFilters;
            });
          },
          onSearchQueryChanged: _performSearch,
          sortBy: _sortBy,
          sortAscending: _sortAscending,
          onSortChanged: (sort, ascending) {
            setState(() {
              _sortBy = sort;
              _sortAscending = ascending;
              _applyFiltersAndSort();
            });
          },
          groupRecurring: _groupRecurringAppointments,
          onToggleGroupRecurring: () {
            setState(() {
              _groupRecurringAppointments = !_groupRecurringAppointments;
            });
          },
          // Date range filter parameters
          showDateRangeFilter: _showDateRangeFilter,
          isDateRangePickerVisible: _isDateRangePickerVisible,
          hasSelectedDateRange: _hasSelectedDateRange,
          dateRangeText: _dateRangeText,
          datePickerController: _datePickerController,
          onToggleDateRangePicker: () {
            _showDateRangeDialog();
          },
          onDateRangeChanged: _updateDateRangeText,
          onApplyDateFilter: _applyDateFilter,
          onClearDateFilter: _clearDateFilter,
        ),
        // Appointment list
        Expanded(
          child: AppointmentListView(
            displayAppointments:
                tabIndex != null
                    ? (_filteredAppointmentsTabs[tabIndex] ?? [])
                    : filteredAppointments,
            controllers: controllers,
            tabConfig: tabConfig,
            tabIndex: tabIndex,
            parentConfig: widget.config,
            groupRecurringAppointments: _groupRecurringAppointments,
            buttonAnimationController: _buttonAnimationController,
            buttonAnimation: _buttonAnimation,
            onRefresh: refreshAppointments,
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
      return const AwesomeLoader(message: 'Loading appointments...');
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
      return const AwesomeLoader(message: 'Loading appointments...');
    }

    if (errorMessage != null) {
      return _buildErrorState(
        errorMessage: errorMessage!,
        onRetry: () => _fetchAppointments(),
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
    return ErrorStateWidget(
      message: 'We couldn\'t load your appointments right now.',
      errorDetails: errorMessage,
      onRetry: onRetry,
    );
  }

  // Public method to refresh appointments
  Future<void> refreshAppointments() async {
    if (widget.config.showTabs && widget.config.tabs != null) {
      await _fetchAllTabAppointments(showFullLoader: false);
    } else {
      await _fetchAppointments(showFullLoader: false);
    }
  }

  /// Initialize real-time appointment change listener
  void _initializeAppointmentChangeListener() {
    _appointmentChangeSubscription = GlobalAppointmentListener()
        .appointmentChangeStream
        .listen(_handleAppointmentChange);
  }

  /// Handle real-time appointment changes
  void _handleAppointmentChange(AppointmentChangeEvent event) {
    try {
      print(
        'Appointment change received in list: ${event.appointmentId} - ${event.oldStatus} -> ${event.newStatus}',
      );

      // Check if this appointment is currently being displayed
      final shouldUpdate = _shouldUpdateForAppointment(event);

      if (shouldUpdate) {
        print('Updating appointment list for change: ${event.appointmentId}');

        // Remove appointment from current list if it's no longer relevant
        if (event.newStatus != null && !_isStatusRelevant(event.newStatus!)) {
          _removeAppointmentFromList(event.appointmentId);
        }

        // Refresh the appropriate list
        if (widget.config.showTabs && widget.config.tabs != null) {
          // For multi-tab view, refresh all tabs
          _fetchAllTabAppointments(showFullLoader: false);
        } else {
          // For single tab view, refresh current list
          _fetchAppointments(showFullLoader: false);
        }
      }
    } catch (e) {
      print('Error handling appointment change: $e');
    }
  }

  /// Check if the appointment change should trigger an update
  bool _shouldUpdateForAppointment(AppointmentChangeEvent event) {
    // Check if the appointment is in our current list
    final appointmentExists = _appointmentExistsInCurrentList(
      event.appointmentId,
    );

    // Check if the status change affects our current view
    final statusRelevant =
        _isStatusRelevant(event.oldStatus ?? '') ||
        _isStatusRelevant(event.newStatus ?? '');

    return appointmentExists || statusRelevant;
  }

  /// Check if an appointment exists in the current list
  bool _appointmentExistsInCurrentList(String appointmentId) {
    if (widget.config.showTabs && widget.config.tabs != null) {
      // Check in all tabs
      for (final appointments in _appointmentsTabs.values) {
        if (appointments.any((apt) => apt['_id'] == appointmentId)) {
          return true;
        }
      }
    } else {
      // Check in single tab
      return appointments.any((apt) => apt['_id'] == appointmentId);
    }
    return false;
  }

  /// Check if a status is relevant to the current view
  bool _isStatusRelevant(String status) {
    if (widget.config.showTabs && widget.config.tabs != null) {
      // Check if status matches any tab
      for (final tab in widget.config.tabs!) {
        if (tab.appointmentSlotStatus == status) {
          return true;
        }
      }
    } else {
      // Check if status matches current view
      return widget.config.appointmentSlotStatus == status;
    }
    return false;
  }

  /// Remove appointment from current list
  void _removeAppointmentFromList(String appointmentId) {
    if (widget.config.showTabs && widget.config.tabs != null) {
      // Remove from all tabs
      for (int i = 0; i < _appointmentsTabs.length; i++) {
        _appointmentsTabs[i]?.removeWhere((apt) => apt['_id'] == appointmentId);
        _filteredAppointmentsTabs[i]?.removeWhere(
          (apt) => apt['_id'] == appointmentId,
        );
      }
    } else {
      // Remove from single tab
      appointments.removeWhere((apt) => apt['_id'] == appointmentId);
      filteredAppointments.removeWhere((apt) => apt['_id'] == appointmentId);
    }

    if (mounted) {
      setState(() {});
    }
  }
}
