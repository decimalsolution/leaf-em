import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/empty-state.dart';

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
}
