import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:leaf_em/services/unavailability_service.dart';
import 'dart:async';

class Availability extends StatefulWidget {
  const Availability({super.key});

  @override
  State<Availability> createState() => _AvailabilityState();
}

class _AvailabilityState extends State<Availability>
    with TickerProviderStateMixin {
  final Set<DateTime> _unavailableDates = {};
  final Map<DateTime, String> _unavailabilityIds = {};
  final _unavailabilityService = UnavailabilityService();

  // Loading and Error States
  bool _isInitialLoading = true;
  String? _errorMessage;
  bool _hasError = false;

  // Calendar State
  final DateTime _focusedDay = DateTime.now();

  // Range Selection State
  bool _isRangeMode = false;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  List<DateTime> _selectedRangeDates = [];

  // Animation Controllers
  late AnimationController _fadeController;
  late AnimationController _shimmerController;
  late AnimationController _errorAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _errorAnimation;

  // Refresh Functionality
  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadInitialData();
  }

  void _initializeAnimations() {
    // Fade animation for general UI
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    // Shimmer animation for loading states
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    // Error animation for error states
    _errorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _errorAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _errorAnimationController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeController.forward();
  }

  Future<void> _loadInitialData() async {
    await _loadUnavailableDates();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _shimmerController.dispose();
    _errorAnimationController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // Utility Methods for Better UX
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Medium',
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.coral : AppColors.lightGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: isError ? 4 : 2),
        action:
            isError
                ? SnackBarAction(
                  label: 'Retry',
                  textColor: Colors.white,
                  onPressed: () => _loadUnavailableDates(),
                )
                : null,
      ),
    );
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.lightGreen,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Processing...',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _hideLoadingDialog() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  Future<void> _handleRefresh() async {
    if (!mounted) return;
    setState(() {
      _hasError = false;
      _errorMessage = null;
    });

    try {
      await _loadUnavailableDates();
      if (mounted) {
        _showSnackBar('Calendar refreshed successfully!');
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Failed to refresh calendar', isError: true);
      }
    }
  }

  void _setErrorState(String message) {
    if (!mounted) return;
    setState(() {
      _hasError = true;
      _errorMessage = message;
      _isInitialLoading = false;
    });
    _errorAnimationController.forward();
  }

  void _clearErrorState() {
    if (!mounted) return;
    setState(() {
      _hasError = false;
      _errorMessage = null;
    });
    _errorAnimationController.reset();
  }

  void _performHapticFeedback() {
    HapticFeedback.lightImpact();
  }

  // Range Selection Methods
  void _toggleRangeMode() {
    setState(() {
      _isRangeMode = !_isRangeMode;
      if (!_isRangeMode) {
        _rangeStart = null;
        _rangeEnd = null;
        _selectedRangeDates.clear();
      }
    });
    _performHapticFeedback();
  }

  void _handleRangeSelection(DateTime selectedDay) {
    if (!_isRangeMode) return;

    if (_rangeStart == null) {
      // First selection - set start date
      setState(() {
        _rangeStart = selectedDay;
        _selectedRangeDates = [selectedDay];
      });
    } else if (_rangeEnd == null) {
      // Second selection - set end date and calculate range
      if (selectedDay.isBefore(_rangeStart!)) {
        // If selected date is before start, swap them
        setState(() {
          _rangeEnd = _rangeStart;
          _rangeStart = selectedDay;
          _selectedRangeDates = _generateDateRange(_rangeStart!, _rangeEnd!);
        });
      } else {
        setState(() {
          _rangeEnd = selectedDay;
          _selectedRangeDates = _generateDateRange(_rangeStart!, _rangeEnd!);
        });
      }
    } else {
      // Reset and start new range
      setState(() {
        _rangeStart = selectedDay;
        _rangeEnd = null;
        _selectedRangeDates = [selectedDay];
      });
    }
  }

  List<DateTime> _generateDateRange(DateTime start, DateTime end) {
    List<DateTime> dates = [];
    DateTime current = start;
    while (!current.isAfter(end)) {
      dates.add(DateTime(current.year, current.month, current.day));
      current = current.add(Duration(days: 1));
    }
    return dates;
  }

  void _clearRangeSelection() {
    setState(() {
      _rangeStart = null;
      _rangeEnd = null;
      _selectedRangeDates.clear();
    });
  }

  bool _isDateInRange(DateTime date) {
    return _selectedRangeDates.any((d) => _isSameDay(d, date));
  }

  // Enhanced Date Management Methods
  Future<void> _addUnavailableDate(DateTime date) async {
    _clearErrorState();
    _showLoadingDialog();

    try {
      // Optimistically update UI
      setState(() {
        _unavailableDates.add(date);
      });

      final res = await _unavailabilityService.addUnavailableDate(date);
      print('Unavailability Response: $res'); // Debug log

      String? id;
      // Try different possible response structures
      id =
          res['_id']?.toString() ??
          res['id']?.toString() ??
          res['data']?['_id']?.toString() ??
          res['data']?['id']?.toString();

      if (id == null) {
        print('Warning: Could not extract ID from response: $res');
        throw Exception('Failed to get unavailability ID from response');
      }

      if (mounted) {
        setState(() {
          _unavailabilityIds[date] = id!;
        });
        _hideLoadingDialog();
        _showSnackBar('Date marked as unavailable successfully!');
        _performHapticFeedback();
      }
    } catch (e) {
      print('Error adding unavailable date: $e');
      // Revert optimistic update
      if (mounted) {
        setState(() {
          _unavailableDates.removeWhere((d) => _isSameDay(d, date));
        });
        _hideLoadingDialog();
        _showSnackBar('Failed to mark date as unavailable', isError: true);
      }
    }
  }

  Future<void> _addUnavailableRange(List<DateTime> dates) async {
    _clearErrorState();
    _showLoadingDialog();

    try {
      List<DateTime> successfullyAdded = [];
      List<String> errors = [];

      for (final date in dates) {
        try {
          // Skip if already unavailable
          if (_unavailableDates.any((d) => _isSameDay(d, date))) {
            continue;
          }

          // Optimistically update UI
          setState(() {
            _unavailableDates.add(date);
          });

          final res = await _unavailabilityService.addUnavailableDate(date);
          print('Unavailability Response for $date: $res');

          String? id =
              res['_id']?.toString() ??
              res['id']?.toString() ??
              res['data']?['_id']?.toString() ??
              res['data']?['id']?.toString();

          if (id != null) {
            setState(() {
              _unavailabilityIds[date] = id;
            });
            successfullyAdded.add(date);
          } else {
            // Revert optimistic update for this date
            setState(() {
              _unavailableDates.removeWhere((d) => _isSameDay(d, date));
            });
            errors.add('${date.month}/${date.day}/${date.year}');
          }
        } catch (e) {
          // Revert optimistic update for this date
          setState(() {
            _unavailableDates.removeWhere((d) => _isSameDay(d, date));
          });
          errors.add('${date.month}/${date.day}/${date.year}');
          print('Error adding date $date: $e');
        }
      }

      if (mounted) {
        _hideLoadingDialog();

        if (successfullyAdded.isNotEmpty) {
          _showSnackBar(
            'Successfully marked ${successfullyAdded.length} date${successfullyAdded.length > 1 ? 's' : ''} as unavailable!',
          );
          _performHapticFeedback();
        }

        if (errors.isNotEmpty) {
          _showSnackBar(
            'Failed to mark ${errors.length} date${errors.length > 1 ? 's' : ''} as unavailable',
            isError: true,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _hideLoadingDialog();
        _showSnackBar('Failed to mark dates as unavailable', isError: true);
      }
    }
  }

  Future<void> _removeUnavailableDate(DateTime date) async {
    // Normalize the date to local midnight for consistent key lookup
    final DateTime normalizedDate = DateTime(date.year, date.month, date.day);
    final String? idToDelete = _unavailabilityIds[normalizedDate];
    print('_unavailabilityIds:  _unavailabilityIds');
    print('idToDelete: $idToDelete');
    if (idToDelete == null) {
      _showSnackBar('Unable to remove date - ID not found', isError: true);
      return;
    }

    _clearErrorState();
    _showLoadingDialog();

    try {
      // Do NOT update UI optimistically. Only update after backend confirms.
      await _unavailabilityService.deleteUnavailableDate(idToDelete);

      if (mounted) {
        setState(() {
          // Remove the date from the calendar after successful deletion
          final DateTime dateToRemove = _unavailableDates.firstWhere(
            (d) => _isSameDay(d, normalizedDate),
            orElse: () => normalizedDate,
          );
          _unavailableDates.removeWhere((d) => _isSameDay(d, normalizedDate));
          _unavailabilityIds.remove(dateToRemove);
        });
        _hideLoadingDialog();
        _showSnackBar('Date removed from unavailable list!');
        _performHapticFeedback();
      }
    } catch (e) {
      if (mounted) {
        _hideLoadingDialog();
        _showSnackBar('Failed to remove unavailable date', isError: true);
      }
    }
  }

  Future<void> _showRangeConfirmationDialog() async {
    if (_selectedRangeDates.isEmpty) return;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.coral.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.date_range, color: AppColors.coral, size: 30),
              ),
              SizedBox(height: 16),
              Text(
                'Mark Range Unavailable',
                style: TextStyle(
                  fontSize: 22,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          content: Container(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Are you sure you want to mark this date range as unavailable? This will prevent new appointments from being booked on these days.',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.darkGray,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.neutralBeige,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.lightGreen.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.date_range,
                            color: AppColors.darkGreen,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            '${_rangeStart!.month}/${_rangeStart!.day}/${_rangeStart!.year} - ${_rangeEnd!.month}/${_rangeEnd!.day}/${_rangeEnd!.year}',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        '${_selectedRangeDates.length} day${_selectedRangeDates.length > 1 ? 's' : ''} selected',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: AppColors.gray.withOpacity(0.3),
                        ),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGray,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.coral,
                          AppColors.coral.withOpacity(0.8),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.coral.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Mark Range Unavailable',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Outfit-Medium',
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () async {
                        _performHapticFeedback();
                        Navigator.of(context).pop();
                        await _addUnavailableRange(_selectedRangeDates);
                        _clearRangeSelection();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _showConfirmationDialog(String action, DateTime date) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,

      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color:
                      action == 'select'
                          ? AppColors.coral.withOpacity(0.1)
                          : AppColors.lightGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  action == 'select' ? Icons.event_busy : Icons.delete_outline,
                  color:
                      action == 'select'
                          ? AppColors.coral
                          : AppColors.lightGreen,
                  size: 30,
                ),
              ),
              SizedBox(height: 16),
              Text(
                action == 'select' ? 'Mark Unavailable' : 'Remove Date',
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Unbounded-Medium',
                  color: AppColors.darkGreen,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          content: Container(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  action == 'select'
                      ? 'Are you sure you want to mark this date as unavailable? This will prevent new appointments from being booked on this day.'
                      : 'Are you sure you want to remove this date from your unavailable list? This will allow new appointments to be booked.',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.darkGray,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.neutralBeige,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.lightGreen.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: AppColors.darkGreen,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        '${date.month}/${date.day}/${date.year}',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: AppColors.gray.withOpacity(0.3),
                        ),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGray,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors:
                            action == 'select'
                                ? [
                                  AppColors.coral,
                                  AppColors.coral.withOpacity(0.8),
                                ]
                                : [
                                  AppColors.lightGreen,
                                  AppColors.lightGreen.withOpacity(0.8),
                                ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (action == 'select'
                                  ? AppColors.coral
                                  : AppColors.lightGreen)
                              .withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        action == 'select' ? 'Mark Unavailable' : 'Remove',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () async {
                        _performHapticFeedback();
                        Navigator.of(context).pop();

                        if (action == 'select') {
                          await _addUnavailableDate(date);
                        } else if (action == 'delete') {
                          await _removeUnavailableDate(date);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -screenWidth * 0.03,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(8),
            child: Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: screenWidth * 0.04,
            ),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Availability Calendar',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: RefreshIndicator(
            key: _refreshKey,
            onRefresh: _handleRefresh,
            color: AppColors.lightGreen,
            backgroundColor: Colors.white,
            child:
                _hasError
                    ? SingleChildScrollView(
                      physics: AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.8,
                        child: _buildErrorState(),
                      ),
                    )
                    : _isInitialLoading
                    ? SingleChildScrollView(
                      physics: AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildShimmerContainer(
                            width: double.infinity,
                            height: 80,
                            borderRadius: screenWidth * 0.04,
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          _buildShimmerCalendar(),
                          SizedBox(height: screenHeight * 0.02),
                          _buildShimmerContainer(
                            width: double.infinity,
                            height: 60,
                            borderRadius: screenWidth * 0.03,
                          ),
                        ],
                      ),
                    )
                    : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Section with Information
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(screenWidth * 0.04),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.lightGreen.withOpacity(0.1),
                                  AppColors.neutralBeige.withOpacity(0.3),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.04,
                              ),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.info_outline,
                                    color: AppColors.darkGreen,
                                    size: 24,
                                  ),
                                ),
                                SizedBox(width: screenWidth * 0.03),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Manage Your Availability',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontFamily: 'Outfit-Bold',
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        _isRangeMode
                                            ? 'Select a date range to mark as unavailable'
                                            : 'Select dates when you\'re unavailable for plant sitting appointments',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontFamily: 'Outfit-Regular',
                                          color: AppColors.darkGray,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.015),

                          // Range Mode Toggle
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.04,
                              vertical: screenHeight * 0.01,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.2),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      _isRangeMode
                                          ? Icons.date_range
                                          : Icons.today,
                                      color:
                                          _isRangeMode
                                              ? AppColors.coral
                                              : AppColors.lightGreen,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      _isRangeMode
                                          ? 'Range Mode'
                                          : 'Single Date Mode',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'Outfit-Medium',
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: _isRangeMode,
                                  onChanged: (value) => _toggleRangeMode(),
                                  activeColor: AppColors.coral,
                                  inactiveThumbColor: AppColors.lightGreen,
                                  inactiveTrackColor: AppColors.lightGreen
                                      .withOpacity(0.3),
                                ),
                              ],
                            ),
                          ),

                          // Range Selection Status
                          if (_isRangeMode &&
                              _selectedRangeDates.isNotEmpty) ...[
                            SizedBox(height: screenHeight * 0.01),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(screenWidth * 0.04),
                              decoration: BoxDecoration(
                                color: AppColors.coral.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.03,
                                ),
                                border: Border.all(
                                  color: AppColors.coral.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: AppColors.coral,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _rangeEnd == null
                                          ? 'Select end date to complete range'
                                          : 'Range selected: ${_selectedRangeDates.length} day${_selectedRangeDates.length > 1 ? 's' : ''}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Medium',
                                        color: AppColors.coral,
                                      ),
                                    ),
                                  ),
                                  if (_rangeEnd != null)
                                    TextButton(
                                      onPressed: _clearRangeSelection,
                                      child: Text(
                                        'Clear',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontFamily: 'Outfit-Medium',
                                          color: AppColors.coral,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],

                          SizedBox(height: screenHeight * 0.02),

                          // Calendar Section
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.04,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 20,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.04,
                              ),
                              child: SizedBox(
                                height:
                                    screenHeight *
                                    0.6, // Fixed height for calendar
                                child: TableCalendar(
                                  firstDay: DateTime.now(),
                                  lastDay: DateTime.utc(2030, 12, 31),
                                  availableCalendarFormats: const {
                                    CalendarFormat.month: 'Month',
                                  },
                                  enabledDayPredicate: (day) {
                                    return day.isAfter(
                                      DateTime.now().subtract(
                                        const Duration(days: 1),
                                      ),
                                    );
                                  },
                                  shouldFillViewport: false,
                                  headerStyle: HeaderStyle(
                                    titleCentered: true,
                                    formatButtonVisible: false,
                                    leftChevronIcon: Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.lightGreen.withOpacity(
                                          0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.chevron_left,
                                        color: AppColors.darkGreen,
                                        size: 20,
                                      ),
                                    ),
                                    rightChevronIcon: Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.lightGreen.withOpacity(
                                          0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.chevron_right,
                                        color: AppColors.darkGreen,
                                        size: 20,
                                      ),
                                    ),
                                    titleTextStyle: TextStyle(
                                      fontSize: 18,
                                      fontFamily: 'Unbounded-Bold',
                                      color: AppColors.darkGreen,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.neutralBeige.withOpacity(
                                        0.3,
                                      ),
                                      border: Border(
                                        bottom: BorderSide(
                                          color: AppColors.lightGreen
                                              .withOpacity(0.2),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    headerPadding: EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                  daysOfWeekStyle: DaysOfWeekStyle(
                                    weekdayStyle: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Medium',
                                      color: AppColors.darkGreen,
                                    ),
                                    weekendStyle: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Medium',
                                      color: AppColors.gray,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.neutralBeige.withOpacity(
                                        0.2,
                                      ),
                                    ),
                                  ),
                                  focusedDay: _focusedDay,
                                  selectedDayPredicate: (day) {
                                    // Only highlight unavailable dates, not range selection
                                    return _unavailableDates.any(
                                      (d) => _isSameDay(d, day),
                                    );
                                  },
                                  onDaySelected: (selectedDay, focusedDay) {
                                    if (_isRangeMode) {
                                      _handleRangeSelection(selectedDay);
                                      // Show confirmation dialog when range is complete
                                      if (_rangeStart != null &&
                                          _rangeEnd != null) {
                                        _showRangeConfirmationDialog();
                                      }
                                    } else {
                                      if (_unavailableDates.any(
                                        (d) => _isSameDay(d, selectedDay),
                                      )) {
                                        _showConfirmationDialog(
                                          'delete',
                                          selectedDay,
                                        );
                                      } else {
                                        _showConfirmationDialog(
                                          'select',
                                          selectedDay,
                                        );
                                      }
                                    }
                                  },
                                  calendarBuilders: CalendarBuilders(
                                    defaultBuilder: (context, day, focusedDay) {
                                      // Custom styling for range selection
                                      if (_isRangeMode && _isDateInRange(day)) {
                                        return Container(
                                          margin: EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: AppColors.lightGreen
                                                .withOpacity(0.3),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: AppColors.lightGreen,
                                              width: 1,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${day.day}',
                                              style: TextStyle(
                                                color: AppColors.darkGreen,
                                                fontSize: 16,
                                                fontFamily: 'Outfit-Medium',
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                      return null; // Use default styling
                                    },
                                  ),
                                  calendarStyle: CalendarStyle(
                                    isTodayHighlighted: true,
                                    outsideDaysVisible: false,
                                    defaultTextStyle: TextStyle(
                                      color: AppColors.darkGreen,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                    weekendTextStyle: TextStyle(
                                      color: AppColors.gray,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                    selectedTextStyle: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Bold',
                                    ),
                                    todayTextStyle: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Bold',
                                    ),
                                    selectedDecoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.coral,
                                          AppColors.coral.withOpacity(0.8),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.coral.withOpacity(
                                            0.3,
                                          ),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    todayDecoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.lightGreen,
                                          AppColors.lightGreen.withOpacity(0.8),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.lightGreen
                                              .withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    markerDecoration: BoxDecoration(
                                      color: AppColors.coral,
                                      shape: BoxShape.circle,
                                    ),
                                    tablePadding: EdgeInsets.all(16),
                                    cellMargin: EdgeInsets.all(4),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.02),

                          // Legend Section
                          Container(
                            padding: EdgeInsets.all(screenWidth * 0.04),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildLegendItem(
                                  icon: Icons.today,
                                  color: AppColors.lightGreen,
                                  label: 'Today',
                                ),
                                _buildLegendItem(
                                  icon: Icons.event_busy,
                                  color: AppColors.coral,
                                  label: 'Unavailable',
                                ),
                                if (_isRangeMode)
                                  _buildLegendItem(
                                    icon: Icons.date_range,
                                    color: AppColors.lightGreen,
                                    label: 'Range',
                                  )
                                else
                                  _buildLegendItem(
                                    icon: Icons.event_available,
                                    color: AppColors.darkGreen,
                                    label: 'Available',
                                  ),
                              ],
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.02),

                          // Unavailable Dates List Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Unavailable Dates (${_unavailableDates.length})',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Outfit-Bold',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              // if (_unavailableDates.isNotEmpty)
                              //   TextButton.icon(
                              //     onPressed: () async {
                              //       try {
                              //         // Delete each date from backend
                              //         for (final date in List<DateTime>.from(
                              //           _unavailableDates,
                              //         )) {
                              //           final id = _unavailabilityIds[date];
                              //           if (id != null) {
                              //             await _unavailabilityService
                              //                 .deleteUnavailableDate(id);
                              //           }
                              //         }
                              //       } catch (e) {
                              //         print(
                              //           'Failed to clear unavailable dates: $e',
                              //         );
                              //       } finally {
                              //         setState(() {
                              //           _unavailableDates.clear();
                              //           _unavailabilityIds.clear();
                              //         });
                              //       }
                              //     },
                              //     icon: Icon(
                              //       Icons.clear_all,
                              //       color: AppColors.coral,
                              //       size: 18,
                              //     ),
                              //     label: Text(
                              //       'Clear All',
                              //       style: TextStyle(
                              //         fontSize: 14,
                              //         fontFamily: 'Outfit-Medium',
                              //         color: AppColors.coral,
                              //       ),
                              //     ),
                              //   ),
                            ],
                          ),

                          SizedBox(height: screenHeight * 0.01),

                          // Unavailable Dates List
                          _unavailableDates.isEmpty
                              ? Container(
                                height: screenHeight * 0.25,
                                child: _buildEmptyState(
                                  screenWidth,
                                  screenHeight,
                                ),
                              )
                              : Column(
                                children: () {
                                  final sortedDates =
                                      _unavailableDates.toList()
                                        ..sort((a, b) => a.compareTo(b));
                                  return sortedDates.map((date) {
                                    return AnimatedContainer(
                                      duration: Duration(milliseconds: 300),
                                      margin: EdgeInsets.only(
                                        bottom: screenHeight * 0.01,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          screenWidth * 0.03,
                                        ),
                                        border: Border.all(
                                          color: AppColors.coral.withOpacity(
                                            0.3,
                                          ),
                                          width: 1,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.05,
                                            ),
                                            blurRadius: 8,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: ListTile(
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: screenWidth * 0.04,
                                          vertical: screenHeight * 0.005,
                                        ),
                                        leading: Container(
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppColors.coral.withOpacity(
                                              0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.event_busy,
                                            color: AppColors.coral,
                                            size: 20,
                                          ),
                                        ),
                                        title: Text(
                                          '${date.month}/${date.day}/${date.year}',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'Outfit-Medium',
                                            color: AppColors.darkGreen,
                                          ),
                                        ),
                                        subtitle: Text(
                                          _getDateDescription(date),
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontFamily: 'Outfit-Regular',
                                            color: AppColors.gray,
                                          ),
                                        ),
                                        trailing: IconButton(
                                          icon: Container(
                                            padding: EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: AppColors.coral
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Icon(
                                              Icons.delete_outline,
                                              color: AppColors.coral,
                                              size: 18,
                                            ),
                                          ),
                                          onPressed: () {
                                            _showConfirmationDialog(
                                              'delete',
                                              date,
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  }).toList();
                                }(),
                              ),
                        ],
                      ),
                    ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGray,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(double screenWidth, double screenHeight) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: screenWidth * 0.25,
              height: screenWidth * 0.25,
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_available,
                size: screenWidth * 0.1,
                color: AppColors.lightGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            Text(
              'All Dates Available',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.008),
            Container(
              constraints: BoxConstraints(maxWidth: screenWidth * 0.75),
              child: Text(
                'You haven\'t marked any dates as unavailable yet. Tap on calendar dates to add unavailable periods.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.gray,
                  height: 1.3,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getDateDescription(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);
    final difference = targetDate.difference(today).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference < 7) {
      return 'In $difference days';
    } else if (difference < 30) {
      final weeks = (difference / 7).ceil();
      return 'In $weeks week${weeks > 1 ? 's' : ''}';
    } else {
      final months = (difference / 30).ceil();
      return 'In $months month${months > 1 ? 's' : ''}';
    }
  }

  // Shimmer Loading Widgets
  Widget _buildShimmerContainer({
    required double width,
    required double height,
    double borderRadius = 8.0,
  }) {
    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0, 0.0),
              end: Alignment(1.0, 0.0),
              colors: [
                AppColors.neutralBeige.withOpacity(0.3),
                AppColors.neutralBeige.withOpacity(0.6),
                AppColors.neutralBeige.withOpacity(0.3),
              ],
              stops: [0.0, 0.5, 1.0],
              transform: GradientRotation(_shimmerAnimation.value),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerCalendar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Calendar header shimmer
          _buildShimmerContainer(width: double.infinity, height: 50),
          SizedBox(height: 16),
          // Calendar days shimmer
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: 35,
            itemBuilder: (context, index) {
              return Container(
                margin: EdgeInsets.all(2),
                child: _buildShimmerContainer(
                  width: 40,
                  height: 40,
                  borderRadius: 20,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return FadeTransition(
      opacity: _errorAnimation,
      child: Container(
        padding: EdgeInsets.all(24),
        margin: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.coral.withOpacity(0.3), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.coral.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 40,
                color: AppColors.coral,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Unable to load calendar data',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.gray,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                _clearErrorState();
                _loadUnavailableDates();
              },
              icon: Icon(Icons.refresh, size: 20),
              label: Text(
                'Try Again',
                style: TextStyle(fontSize: 16, fontFamily: 'Outfit-Medium'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lightGreen,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadUnavailableDates() async {
    if (!mounted) return;

    setState(() {
      _hasError = false;
      _errorMessage = null;
    });

    // Start shimmer animation for loading state
    if (_isInitialLoading) {
      _shimmerController.repeat();
    }

    try {
      final list = await _unavailabilityService.fetchUnavailableDates();
      final Set<DateTime> dates = {};
      final Map<DateTime, String> ids = {};

      for (final item in list) {
        if (item['date'] == null) continue;
        try {
          final DateTime date = DateTime.parse(item['date']).toLocal();
          final String id =
              item['_id']?.toString() ?? item['id']?.toString() ?? '';
          final normalizedDate = DateTime(date.year, date.month, date.day);
          dates.add(normalizedDate);
          ids[normalizedDate] = id;
        } catch (dateParseError) {
          // Skip invalid date entries
          continue;
        }
      }

      if (mounted) {
        setState(() {
          _unavailableDates
            ..clear()
            ..addAll(dates);
          _unavailabilityIds
            ..clear()
            ..addAll(ids);
          _isInitialLoading = false;
          _hasError = false;
          _errorMessage = null;
        });

        // Stop shimmer animation
        _shimmerController.stop();
        _shimmerController.reset();
      }
    } catch (e) {
      if (mounted) {
        final errorMessage =
            e.toString().contains('SocketException')
                ? 'No internet connection. Please check your network and try again.'
                : e.toString().contains('TimeoutException')
                ? 'Request timed out. Please try again.'
                : 'Failed to load calendar data. Please try again.';

        _setErrorState(errorMessage);
        _shimmerController.stop();
        _shimmerController.reset();
      }
    }
  }
}
