import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/confirmed-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/in-progess.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/completed-appointmnet.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/missed-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/refunded-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rejected-appointmnets.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rescheduled-appointments.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/widgets/appointment_flow_info_sheet.dart';
import 'package:leaf_em/utils/auth_navigator.dart';
import 'package:leaf_em/widgets/dialogs/complete_profile_dialog.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/models/appointment_card_data.dart';
import 'package:leaf_em/widgets/draggable_appointment_card.dart';
import 'package:leaf_em/widgets/folder_view_dialog.dart';
import 'package:reorderables/reorderables.dart';
import 'package:uuid/uuid.dart';
import 'package:leaf_em/services/layout_storage_service.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';

class AppointmentsParent extends StatefulWidget {
  const AppointmentsParent({super.key});

  @override
  State<AppointmentsParent> createState() => _AppointmentsParentState();
}

class _AppointmentsParentState extends State<AppointmentsParent> {
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  List<AppointmentCardData> _appointmentCards = [];
  final Uuid _uuid = const Uuid();
  bool _isFolderMode = false; // Toggle between reorder and folder creation mode

  @override
  void initState() {
    super.initState();
    _initializeAppointmentCards(); // Initialize cards immediately with loading state
    _initStats();
    _loadSavedLayout(); // Load saved layout after initialization
  }

  Future<void> _initStats() async {
    final cubit = context.read<AppointmentStatsCubit>();
    final existingStats = cubit.statsFor('plant_parent');
    if (existingStats.isNotEmpty) {
      _stats = existingStats;
      _isLoading = false;
      _initializeAppointmentCards(); // Update cards with cached data
    }

    await _fetchStats();
  }

  Future<void> _fetchStats() async {
    // Set loading state in cubit before making the API call
    if (!mounted) return;
    context.read<AppointmentStatsCubit>().setLoading('plant_parent', true);

    final result = await AppointmentService().fetchAppointmentStats(
      userType: 'plant_parent',
    );
    if (!mounted) return;

    if (result['success'] == true && result['data'] != null) {
      setState(() {
        _stats = result['data'];
        _isLoading = false;
      });

      context.read<AppointmentStatsCubit>().setStats('plant_parent', _stats);
      _initializeAppointmentCards();
    } else {
      setState(() {
        _isLoading = false;
      });
      // Clear loading state in cubit if API call fails
      context.read<AppointmentStatsCubit>().setLoading('plant_parent', false);
      _initializeAppointmentCards();
    }
  }

  void _initializeAppointmentCards() {
    setState(() {
      _appointmentCards = [
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Requested',

          subtitle: 'Pending approval from\nplant care sitters',
          icon: Icons.schedule_rounded,
          color: AppColors.yellow,
          count:
              _stats['requested_appointments'] != null
                  ? _stats['requested_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RequestedAppointment()),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Pending',
          subtitle: 'Awaiting confirmation\nfrom sitters',
          icon: Icons.pending_rounded,
          color: const Color(0xFF4A6A7C),
          count:
              _stats['pending_appointments'] != null
                  ? _stats['pending_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) =>
                          PendingAppointments(userType: 'plant_parent'),
                ),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Confirmed',
          subtitle: 'Ready to start\nplant care service',
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.lightGreen,
          count:
              _stats['confirmed_appointments'] != null
                  ? _stats['confirmed_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ConfirmedAppointments(),
                ),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'In Progress',
          subtitle: 'Currently active\nplant care sessions',
          icon: Icons.play_circle_outline_rounded,
          color: AppColors.teal,
          count:
              _stats['in_progress_appointments'] != null
                  ? _stats['in_progress_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => InProgress()),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Completed',
          subtitle: 'Successfully finished\nplant care sessions',
          icon: Icons.check_circle_rounded,
          color: AppColors.lightGreen,
          count:
              _stats['completed_appointments'] != null
                  ? _stats['completed_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CompletedAppointmnet()),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Cancelled',
          subtitle: 'Cancelled by you or\nplant care sitter',
          icon: Icons.cancel_outlined,
          color: AppColors.coral,
          count:
              _stats['cancelled_appointments'] != null
                  ? _stats['cancelled_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CancelledAppointment()),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Missed',
          subtitle: 'Missed scheduled\nplant care sessions',
          icon: Icons.access_time_rounded,
          color: AppColors.coral,
          count:
              _stats['missed_appointments'] != null
                  ? _stats['missed_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MissedAppointment()),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Rejected',
          subtitle: 'Rejected by plant\ncare sitters',
          icon: Icons.block_rounded,
          color: AppColors.rememberMeColor,
          count:
              _stats['rejected_appointments'] != null
                  ? _stats['rejected_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RejectedAppointmnet()),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Rescheduled',
          subtitle: 'Appointments moved to\ndifferent time slots',
          icon: Icons.calendar_today,
          color: AppColors.sage,
          count:
              _stats['rescheduled_appointments'] != null
                  ? _stats['rescheduled_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RescheduledAppointments(),
                ),
              ),
        ),
        AppointmentCardData(
          id: _uuid.v4(),
          title: 'Refunded',
          subtitle: 'Appointments with\nprocessed refunds',
          icon: Icons.money_off_rounded,
          color: AppColors.yellow,
          count:
              _stats['refunded_appointments'] != null
                  ? _stats['refunded_appointments'].toString()
                  : '0',
          isLoading: _isLoading,
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RefundedAppointments()),
              ),
        ),
      ];
    });
  }

  /// Get current user ID from UserBloc
  String? _getCurrentUserId() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      return userState.user.id;
    }
    return null;
  }

  /// Save current layout to SharedPreferences
  Future<void> _saveLayout() async {
    final userId = _getCurrentUserId();
    if (userId != null) {
      await LayoutStorageService.saveLayout(userId, _appointmentCards);
      await LayoutStorageService.saveFolderMode(userId, _isFolderMode);
    }
  }

  /// Load saved layout from SharedPreferences
  Future<void> _loadSavedLayout() async {
    final userId = _getCurrentUserId();
    if (userId != null) {
      // Load saved folder mode
      final savedFolderMode = await LayoutStorageService.loadFolderMode(userId);
      setState(() {
        _isFolderMode = savedFolderMode;
      });

      // Load saved layout
      final savedCards = await LayoutStorageService.loadLayout(userId);
      if (savedCards != null && savedCards.isNotEmpty) {
        setState(() {
          _appointmentCards = _restoreCardCallbacks(savedCards);
        });
      }
    }
  }

  /// Restore onTap callbacks for loaded cards
  List<AppointmentCardData> _restoreCardCallbacks(
    List<AppointmentCardData> cards,
  ) {
    return cards.map((card) {
      if (card.isFolder) {
        // For folders, restore children recursively and set empty onTap
        final restoredChildren =
            card.children != null
                ? _restoreCardCallbacks(card.children!)
                : null;

        return card.copyWith(
          children: restoredChildren,
          onTap: () {}, // Folders use onFolderTap instead
        );
      } else {
        // For regular cards, restore the original onTap callback
        return _getOriginalCard(card.title) ?? card;
      }
    }).toList();
  }

  /// Get original card with proper onTap callback based on title
  AppointmentCardData? _getOriginalCard(String title) {
    final originalCards = _getOriginalAppointmentCards();
    return originalCards.firstWhere(
      (card) => card.title == title,
      orElse: () => originalCards.first, // Fallback
    );
  }

  /// Get the original appointment cards with proper callbacks
  List<AppointmentCardData> _getOriginalAppointmentCards() {
    return [
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Requested',
        subtitle: 'Pending approval from\nplant care sitters',
        icon: Icons.schedule_rounded,
        color: AppColors.yellow,
        count:
            _stats['requested_appointments'] != null
                ? _stats['requested_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RequestedAppointment()),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Pending',
        subtitle: 'Awaiting confirmation\nfrom sitters',
        icon: Icons.pending_rounded,
        color: const Color(0xFF4A6A7C),
        count:
            _stats['pending_appointments'] != null
                ? _stats['pending_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => PendingAppointments(userType: 'plant_parent'),
              ),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Confirmed',
        subtitle: 'Ready to start\nplant care service',
        icon: Icons.check_circle_outline_rounded,
        color: AppColors.lightGreen,
        count:
            _stats['confirmed_appointments'] != null
                ? _stats['confirmed_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ConfirmedAppointments()),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'In Progress',
        subtitle: 'Currently active\nplant care sessions',
        icon: Icons.play_circle_outline_rounded,
        color: AppColors.teal,
        count:
            _stats['in_progress_appointments'] != null
                ? _stats['in_progress_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => InProgress()),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Completed',
        subtitle: 'Successfully finished\nplant care sessions',
        icon: Icons.check_circle_rounded,
        color: AppColors.lightGreen,
        count:
            _stats['completed_appointments'] != null
                ? _stats['completed_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CompletedAppointmnet()),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Cancelled',
        subtitle: 'Cancelled by you or\nplant care sitter',
        icon: Icons.cancel_outlined,
        color: AppColors.coral,
        count:
            _stats['cancelled_appointments'] != null
                ? _stats['cancelled_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CancelledAppointment()),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Missed',
        subtitle: 'Missed scheduled\nplant care sessions',
        icon: Icons.access_time_rounded,
        color: AppColors.coral,
        count:
            _stats['missed_appointments'] != null
                ? _stats['missed_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MissedAppointment()),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Rejected',
        subtitle: 'Rejected by plant\ncare sitters',
        icon: Icons.block_rounded,
        color: AppColors.rememberMeColor,
        count:
            _stats['rejected_appointments'] != null
                ? _stats['rejected_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RejectedAppointmnet()),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Rescheduled',
        subtitle: 'Appointments moved to\ndifferent time slots',
        icon: Icons.calendar_today,
        color: AppColors.sage,
        count:
            _stats['rescheduled_appointments'] != null
                ? _stats['rescheduled_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RescheduledAppointments(),
              ),
            ),
      ),
      AppointmentCardData(
        id: _uuid.v4(),
        title: 'Refunded',
        subtitle: 'Appointments with\nprocessed refunds',
        icon: Icons.money_off_rounded,
        color: AppColors.yellow,
        count:
            _stats['refunded_appointments'] != null
                ? _stats['refunded_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RefundedAppointments()),
            ),
      ),
    ];
  }

  void _resetLayout() {
    setState(() {
      _isFolderMode = false; // Reset to reorder mode
      _initializeAppointmentCards(); // Reset to original order
    });
    _saveLayout(); // Save the reset layout
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      // Use the exact same logic as the official example
      _appointmentCards.insert(newIndex, _appointmentCards.removeAt(oldIndex));
    });
    _saveLayout(); // Save layout after reordering
  }

  void _onDrop(
    AppointmentCardData draggedCard,
    AppointmentCardData targetCard,
  ) {
    if (targetCard.isFolder) {
      // Add to existing folder
      setState(() {
        final folderIndex = _appointmentCards.indexWhere(
          (card) => card.id == targetCard.id,
        );
        if (folderIndex != -1) {
          _appointmentCards[folderIndex] = _appointmentCards[folderIndex]
              .addChild(draggedCard);
          // Remove the dragged card from its current position
          _appointmentCards.removeWhere((card) => card.id == draggedCard.id);
        }
      });
      _saveLayout(); // Save layout after adding to folder
    } else {
      // Check if we're just reordering (same card)
      if (draggedCard.id == targetCard.id) {
        return; // No change needed
      }

      if (_isFolderMode) {
        _createFolder(draggedCard, targetCard);
      } else {
        // Simple reordering (swapping positions)
        setState(() {
          final targetIndex = _appointmentCards.indexWhere(
            (card) => card.id == targetCard.id,
          );
          final draggedIndex = _appointmentCards.indexWhere(
            (card) => card.id == draggedCard.id,
          );

          if (targetIndex != -1 && draggedIndex != -1) {
            // Swap the positions
            _appointmentCards[targetIndex] = draggedCard;
            _appointmentCards[draggedIndex] = targetCard;
          }
        });
        _saveLayout(); // Save layout after swapping
      }
    }
  }

  void _createFolder(AppointmentCardData card1, AppointmentCardData card2) {
    // Show dialog to get folder name
    showDialog(
      context: context,
      builder:
          (context) => _FolderNameDialog(
            onConfirm: (folderName) {
              setState(() {
                // Find the index of the first card before removing anything
                final card1Index = _appointmentCards.indexWhere(
                  (card) => card.id == card1.id,
                );

                // Create the folder
                final folderId = _uuid.v4();
                final folder = AppointmentCardData.createFolder(
                  id: folderId,
                  folderName: folderName,
                  children: [card1, card2],
                );

                // Remove the original cards
                _appointmentCards.removeWhere(
                  (card) => card.id == card1.id || card.id == card2.id,
                );

                // Add the folder at the position of the first card
                final insertIndex =
                    card1Index != -1 ? card1Index : _appointmentCards.length;
                _appointmentCards.insert(insertIndex, folder);
              });
              _saveLayout(); // Save layout after creating folder
            },
          ),
    );
  }

  void _onFolderTap(AppointmentCardData folderData) {
    showDialog(
      context: context,
      builder:
          (context) => FolderViewDialog(
            folderData: folderData,
            onReorder: (item, newIndex) {
              // Handle reordering within folder if needed
            },
            onRemoveFromFolder: (item) {
              setState(() {
                final folderIndex = _appointmentCards.indexWhere(
                  (card) => card.id == folderData.id,
                );
                if (folderIndex != -1) {
                  _appointmentCards[folderIndex] =
                      _appointmentCards[folderIndex].removeChild(item.id);

                  // If folder becomes empty, remove it and add the item back to main list
                  if (_appointmentCards[folderIndex].isEmpty) {
                    _appointmentCards.removeAt(folderIndex);
                    _appointmentCards.add(item);
                  } else {
                    // Add the item back to the main list
                    _appointmentCards.add(item);
                  }
                }
              });
              _saveLayout(); // Save layout after removing from folder
            },
            onFolderNameChanged: (newName) {
              setState(() {
                final folderIndex = _appointmentCards.indexWhere(
                  (card) => card.id == folderData.id,
                );
                if (folderIndex != -1) {
                  _appointmentCards[folderIndex] =
                      _appointmentCards[folderIndex].copyWith(
                        title: newName,
                        folderName: newName,
                      );
                }
              });
              _saveLayout(); // Save layout after changing folder name
            },

            onFolderIconChanged: (newIcon) {
              setState(() {
                final folderIndex = _appointmentCards.indexWhere(
                  (card) => card.id == folderData.id,
                );
                if (folderIndex != -1) {
                  _appointmentCards[folderIndex] =
                      _appointmentCards[folderIndex].copyWith(icon: newIcon);
                }
              });
              _saveLayout(); // Save layout after changing folder icon
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 80,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Appointments',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage your plant care schedule',
              style: TextStyle(
                color: AppColors.gray,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.darkGreen,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Bookappointment()),
                );
              },
              child: Container(
                width: 48,
                height: 48,
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick Action Card
              _buildQuickActionCard(context),

              const SizedBox(height: 32),

              Row(
                children: [
                  Text(
                    'Appointment Status',
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 20,
                      fontFamily: 'Outfit-SemiBold',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => AppointmentFlowInfoSheet.show(context),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.darkGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 20,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Menu button for layout options
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'reset') {
                        _resetLayout();
                      } else if (value == 'toggle_mode') {
                        setState(() {
                          _isFolderMode = !_isFolderMode;
                        });
                        _saveLayout(); // Save layout after toggling mode
                      }
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 8,
                    color: Colors.white,
                    itemBuilder:
                        (BuildContext context) => [
                          PopupMenuItem<String>(
                            value: 'toggle_mode',
                            height: 48,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkGreen.withOpacity(
                                        0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      _isFolderMode
                                          ? Icons.drag_indicator_rounded
                                          : Icons.folder_rounded,
                                      size: 18,
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _isFolderMode
                                              ? 'Switch to Reorder'
                                              : 'Switch to Folder',
                                          style: TextStyle(
                                            color: AppColors.darkGreen,
                                            fontSize: 14,
                                            fontFamily: 'Outfit-SemiBold',
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          _isFolderMode
                                              ? 'Enable drag to reorder'
                                              : 'Create folders by dragging',
                                          style: TextStyle(
                                            color: AppColors.gray,
                                            fontSize: 12,
                                            fontFamily: 'Outfit-Regular',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'reset',
                            height: 48,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.coral.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                      color: AppColors.coral,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Reset Layout',
                                          style: TextStyle(
                                            color: AppColors.coral,
                                            fontSize: 14,
                                            fontFamily: 'Outfit-SemiBold',
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          'Restore original order',
                                          style: TextStyle(
                                            color: AppColors.gray,
                                            fontSize: 12,
                                            fontFamily: 'Outfit-Regular',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.darkGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.darkGreen.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.settings,
                        size: 16,

                        color: AppColors.darkGreen.withOpacity(0.7),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Appointment Status Grid
              _buildAppointmentGrid(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(BuildContext context) {
    return BlocBuilder<SetupProgressCubit, List<String>>(
      builder: (context, completedSteps) {
        final checklistItems = [
          {
            'title': 'Profile Information',
            'subtitle': 'Tell us about yourself',
            'icon': Icons.person_outline,
            'step': 'personal_info',
          },
          {
            'title': 'Add Address',
            'subtitle': 'Where you need plant care',
            'icon': Icons.location_on_outlined,
            'step': 'address',
          },
        ];
        final completedCount =
            checklistItems
                .where((item) => completedSteps.contains(item['step']))
                .length;
        final allStepsCompleted = completedCount == checklistItems.length;

        return GestureDetector(
          onTap: () async {
            if (!allStepsCompleted) {
              await showDialog(
                context: context,
                builder:
                    (dialogContext) => CompleteProfileDialog(
                      onCompleteProfile: () async {
                        Navigator.of(dialogContext).pop();
                        await checkAuthAndNavigate(context);
                      },
                    ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Bookappointment()),
              );
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.darkGreen,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SvgPicture.asset(
                        'assets/icons/calendar-plus-icon.svg',
                        width: 24,
                        height: 24,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Book New Appointment',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontFamily: 'Outfit-SemiBold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Schedule care for your plants',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                              fontFamily: 'Outfit-Regular',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 20,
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

  Widget _buildAppointmentGrid(BuildContext context) {
    final children =
        _appointmentCards.map((card) {
          return SizedBox(
            key: ValueKey(card.id),
            width: (MediaQuery.of(context).size.width - 60) / 2,
            child: DragTargetAppointmentCard(
              data: card,
              onFolderTap: card.isFolder ? () => _onFolderTap(card) : null,
              onDrop: _onDrop,
              isFolderMode: _isFolderMode,
            ),
          );
        }).toList();

    if (_isFolderMode) {
      // In folder mode, use regular Wrap to allow custom drag and drop
      return Wrap(spacing: 16.0, runSpacing: 16.0, children: children);
    } else {
      // In reorder mode, use ReorderableWrap for reordering
      return ReorderableWrap(
        spacing: 16.0,
        runSpacing: 16.0,
        onReorder: _onReorder,
        children: children,
      );
    }
  }
}

class _FolderNameDialog extends StatefulWidget {
  final Function(String) onConfirm;

  const _FolderNameDialog({required this.onConfirm});

  @override
  State<_FolderNameDialog> createState() => _FolderNameDialogState();
}

class _FolderNameDialogState extends State<_FolderNameDialog> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.text = 'New Folder';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.darkGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.folder_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Folder',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 18,
                          fontFamily: 'Outfit-SemiBold',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter a name for your folder',
                        style: TextStyle(
                          color: AppColors.gray,
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Text field
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: 'Folder name',
                hintStyle: TextStyle(
                  color: AppColors.gray.withOpacity(0.6),
                  fontSize: 16,
                  fontFamily: 'Outfit-Regular',
                ),
                filled: true,
                fillColor: AppColors.gray.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.gray.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.gray.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.darkGreen, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 16,
                fontFamily: 'Outfit-Regular',
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  widget.onConfirm(value.trim());
                  Navigator.of(context).pop();
                }
              },
            ),

            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: AppColors.gray.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: 16,
                        fontFamily: 'Outfit-SemiBold',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final folderName = _controller.text.trim();
                      if (folderName.isNotEmpty) {
                        widget.onConfirm(folderName);
                        Navigator.of(context).pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Create',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Outfit-SemiBold',
                        fontWeight: FontWeight.w600,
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
