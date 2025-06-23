import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class Availability extends StatefulWidget {
  const Availability({super.key});

  @override
  State<Availability> createState() => _AvailabilityState();
}

class _AvailabilityState extends State<Availability>
    with TickerProviderStateMixin {
  final Set<DateTime> _unavailableDates = {};
  final DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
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
                        '${date.day}/${date.month}/${date.year}',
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
                      onPressed: () {
                        if (action == 'select') {
                          setState(() {
                            if (_unavailableDates.any(
                              (d) => _isSameDay(d, date),
                            )) {
                              _unavailableDates.removeWhere(
                                (d) => _isSameDay(d, date),
                              );
                            } else {
                              _unavailableDates.add(date);
                            }
                          });
                        } else if (action == 'delete') {
                          setState(() {
                            _unavailableDates.removeWhere(
                              (d) => _isSameDay(d, date),
                            );
                          });
                        }
                        Navigator.of(context).pop();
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
          child: SingleChildScrollView(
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
                    borderRadius: BorderRadius.circular(screenWidth * 0.04),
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
                          color: AppColors.lightGreen.withOpacity(0.2),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                              'Select dates when you\'re unavailable for plant sitting appointments',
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

                SizedBox(height: screenHeight * 0.02),

                // Calendar Section
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(screenWidth * 0.04),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(screenWidth * 0.04),
                    child: TableCalendar(
                      firstDay: DateTime.now(),
                      lastDay: DateTime.utc(2030, 12, 31),
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Month',
                      },
                      enabledDayPredicate: (day) {
                        return day.isAfter(
                          DateTime.now().subtract(const Duration(days: 1)),
                        );
                      },
                      headerStyle: HeaderStyle(
                        titleCentered: true,
                        formatButtonVisible: false,
                        leftChevronIcon: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen.withOpacity(0.1),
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
                            color: AppColors.lightGreen.withOpacity(0.1),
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
                          color: AppColors.neutralBeige.withOpacity(0.3),
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.lightGreen.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                        ),
                        headerPadding: EdgeInsets.symmetric(vertical: 16),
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
                          color: AppColors.neutralBeige.withOpacity(0.2),
                        ),
                      ),
                      focusedDay: _focusedDay,
                      selectedDayPredicate:
                          (day) =>
                              _unavailableDates.any((d) => _isSameDay(d, day)),
                      onDaySelected: (selectedDay, focusedDay) {
                        if (_unavailableDates.any(
                          (d) => _isSameDay(d, selectedDay),
                        )) {
                          _showConfirmationDialog('delete', selectedDay);
                        } else {
                          _showConfirmationDialog('select', selectedDay);
                        }
                      },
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
                              color: AppColors.coral.withOpacity(0.3),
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
                              color: AppColors.lightGreen.withOpacity(0.3),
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

                SizedBox(height: screenHeight * 0.02),

                // Legend Section
                Container(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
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
                    if (_unavailableDates.isNotEmpty)
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _unavailableDates.clear();
                          });
                        },
                        icon: Icon(
                          Icons.clear_all,
                          color: AppColors.coral,
                          size: 18,
                        ),
                        label: Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.coral,
                          ),
                        ),
                      ),
                  ],
                ),

                SizedBox(height: screenHeight * 0.01),

                // Unavailable Dates List
                _unavailableDates.isEmpty
                    ? Container(
                      height: screenHeight * 0.25,
                      child: _buildEmptyState(screenWidth, screenHeight),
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
                                color: AppColors.coral.withOpacity(0.3),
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
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.04,
                                vertical: screenHeight * 0.005,
                              ),
                              leading: Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.coral.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.event_busy,
                                  color: AppColors.coral,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                '${date.day}/${date.month}/${date.year}',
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
                                    color: AppColors.coral.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: AppColors.coral,
                                    size: 18,
                                  ),
                                ),
                                onPressed: () {
                                  _showConfirmationDialog('delete', date);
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
}
