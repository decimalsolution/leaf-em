import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';

class CustomCalendar extends StatefulWidget {
  final DateTime? selectedDate;
  final DateTime? originalAppointmentDate;
  final Function(DateTime) onDateSelected;
  final Future<Map<String, dynamic>> Function(DateTime) checkAvailability;
  final String sitterId;

  const CustomCalendar({
    super.key,
    this.selectedDate,
    this.originalAppointmentDate,
    required this.onDateSelected,
    required this.checkAvailability,
    required this.sitterId,
  });

  @override
  State<CustomCalendar> createState() => _CustomCalendarState();
}

class _CustomCalendarState extends State<CustomCalendar>
    with TickerProviderStateMixin {
  late DateTime _currentMonth;
  late PageController _pageController;
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  Map<String, bool> _availabilityCache = {};
  Map<String, bool> _loadingDates = {};
  DateTime? _hoveredDate;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(
      widget.selectedDate?.year ?? DateTime.now().year,
      widget.selectedDate?.month ?? DateTime.now().month,
      1,
    );

    _pageController = PageController();

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _slideController.forward();
    _fadeController.forward();

    // Pre-load availability for visible dates
    _preloadAvailability();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  String _getDateKey(DateTime date) {
    return "${date.year}-${date.month}-${date.day}";
  }

  Future<void> _preloadAvailability() async {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);

    for (int day = 1; day <= lastDay.day; day++) {
      final date = DateTime(_currentMonth.year, _currentMonth.month, day);
      if (date.isAfter(DateTime.now().subtract(const Duration(days: 1)))) {
        _checkDateAvailability(date, silent: true);
      }
    }
  }

  Future<void> _checkDateAvailability(
    DateTime date, {
    bool silent = false,
  }) async {
    final dateKey = _getDateKey(date);

    if (_availabilityCache.containsKey(dateKey)) return;

    if (!silent) {
      setState(() {
        _loadingDates[dateKey] = true;
      });
    }

    try {
      final result = await widget.checkAvailability(date);
      final isAvailable =
          result['success'] == true && (result['data']?['available'] ?? false);

      setState(() {
        _availabilityCache[dateKey] = isAvailable;
        _loadingDates.remove(dateKey);
      });
    } catch (e) {
      setState(() {
        _availabilityCache[dateKey] = false;
        _loadingDates.remove(dateKey);
      });
    }
  }

  bool _isDateAvailable(DateTime date) {
    final dateKey = _getDateKey(date);
    return _availabilityCache[dateKey] ?? true;
  }

  bool _isDateLoading(DateTime date) {
    final dateKey = _getDateKey(date);
    return _loadingDates[dateKey] ?? false;
  }

  bool _isSameDate(DateTime? date1, DateTime? date2) {
    if (date1 == null || date2 == null) return false;
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  void _onDateTap(DateTime date) {
    // Check if it's the original appointment date
    if (_isSameDate(date, widget.originalAppointmentDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Cannot reschedule to the same date. Please select a different date.",
          ),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
      return;
    }

    // Check availability and call onDateSelected
    _checkDateAvailability(date).then((_) {
      widget.onDateSelected(date);
    });
  }

  void _changeMonth(int delta) {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + delta,
        1,
      );
    });

    // Trigger slide animation
    _slideController.reset();
    _slideController.forward();

    // Pre-load availability for new month
    _preloadAvailability();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.mediumGreen.withOpacity(0.05),
            blurRadius: 40,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(size),
            _buildCalendarGrid(size),
            _buildLegend(size),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Size size) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.mediumGreen,
            AppColors.mediumGreen.withOpacity(0.8),
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.05,
        vertical: size.height * 0.02,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildNavigationButton(
            icon: Icons.chevron_left_rounded,
            onTap: () => _changeMonth(-1),
          ),
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Text(
                  DateFormat('MMMM yyyy').format(_currentMonth),
                  key: ValueKey(_currentMonth),
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Outfit-SemiBold',
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
          _buildNavigationButton(
            icon: Icons.chevron_right_rounded,
            onTap: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  Widget _buildCalendarGrid(Size size) {
    return Padding(
      padding: EdgeInsets.all(size.width * 0.04),
      child: Column(
        children: [
          _buildWeekHeaders(size),
          SizedBox(height: size.height * 0.015),
          SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _buildDaysGrid(size),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekHeaders(Size size) {
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Row(
      children:
          weekDays
              .map(
                (day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.gray,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
    );
  }

  Widget _buildDaysGrid(Size size) {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final startDate = firstDay.subtract(Duration(days: firstDay.weekday - 1));

    final weeks = <Widget>[];
    DateTime currentWeekStart = startDate;

    while (currentWeekStart.isBefore(lastDay) ||
        currentWeekStart.month == _currentMonth.month) {
      final weekDays = <Widget>[];

      for (int i = 0; i < 7; i++) {
        final date = currentWeekStart.add(Duration(days: i));
        weekDays.add(_buildDayCell(size, date));
      }

      weeks.add(Row(children: weekDays));
      currentWeekStart = currentWeekStart.add(const Duration(days: 7));

      if (weeks.length >= 6) break; // Limit to 6 weeks max
    }

    return Column(
      children:
          weeks
              .map(
                (week) => Container(
                  margin: EdgeInsets.only(bottom: size.height * 0.008),
                  child: week,
                ),
              )
              .toList(),
    );
  }

  Widget _buildDayCell(Size size, DateTime date) {
    final isCurrentMonth = date.month == _currentMonth.month;
    final isToday = _isSameDate(date, DateTime.now());
    final isSelected = _isSameDate(date, widget.selectedDate);
    final isPast = date.isBefore(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    final isOriginalDate = _isSameDate(date, widget.originalAppointmentDate);
    final isAvailable = _isDateAvailable(date) && !isPast && !isOriginalDate;
    final isLoading = _isDateLoading(date);
    final isHovered = _isSameDate(date, _hoveredDate);

    Color backgroundColor = Colors.transparent;
    Color textColor = AppColors.gray;
    Color borderColor = Colors.transparent;
    double elevation = 0;

    if (isSelected) {
      backgroundColor = AppColors.mediumGreen;
      textColor = Colors.white;
      elevation = 4;
    } else if (isToday) {
      backgroundColor = AppColors.lightGreen.withOpacity(0.2);
      textColor = AppColors.mediumGreen;
      borderColor = AppColors.mediumGreen;
    } else if (isOriginalDate) {
      backgroundColor = AppColors.coral.withOpacity(0.1);
      textColor = AppColors.coral;
      borderColor = AppColors.coral.withOpacity(0.3);
    } else if (!isAvailable && isCurrentMonth && !isPast) {
      backgroundColor = AppColors.gray.withOpacity(0.1);
      textColor = AppColors.gray;
    } else if (isCurrentMonth && !isPast) {
      backgroundColor =
          isHovered
              ? AppColors.lightGreen.withOpacity(0.1)
              : Colors.transparent;
      textColor = AppColors.darkGreen;
    } else {
      textColor = AppColors.gray.withOpacity(0.4);
    }

    return Expanded(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          margin: EdgeInsets.all(2),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap:
                  (isCurrentMonth && !isPast && isAvailable)
                      ? () => _onDateTap(date)
                      : null,
              onHover: (hovering) {
                setState(() {
                  _hoveredDate = hovering ? date : null;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 1),
                  boxShadow:
                      elevation > 0
                          ? [
                            BoxShadow(
                              color: AppColors.mediumGreen.withOpacity(0.3),
                              blurRadius: elevation * 2,
                              offset: Offset(0, elevation),
                            ),
                          ]
                          : [],
                ),
                child: Stack(
                  children: [
                    Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily:
                              isSelected || isToday
                                  ? 'Outfit-SemiBold'
                                  : 'Outfit-Medium',
                          color: textColor,
                        ),
                        child: Text(date.day.toString()),
                      ),
                    ),

                    // Loading indicator
                    if (isLoading)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          width: 8,
                          height: 8,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isSelected ? Colors.white : AppColors.mediumGreen,
                            ),
                          ),
                        ),
                      ),

                    // Availability indicator
                    if (!isLoading && isCurrentMonth && !isPast && !isSelected)
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color:
                                isOriginalDate
                                    ? AppColors.coral
                                    : isAvailable
                                    ? AppColors.mediumGreen
                                    : AppColors.gray.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(Size size) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: AppColors.cream.withOpacity(0.3),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem(
            color: AppColors.mediumGreen,
            label: 'Available',
            size: size,
          ),
          _buildLegendItem(
            color: AppColors.gray.withOpacity(0.5),
            label: 'Unavailable',
            size: size,
          ),
          if (widget.originalAppointmentDate != null)
            _buildLegendItem(
              color: AppColors.coral,
              label: 'Original Date',
              size: size,
            ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required Size size,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: size.width * 0.015),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontFamily: 'Outfit-Medium',
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }
}
