import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class ScheduleSummaryCard {
  static Widget build(Size size, ServiceSelectionState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.schedule_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Schedule Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.015),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(size.width * 0.03),
            decoration: BoxDecoration(
              color: AppColors.cream.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.lightGreen.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildScheduleItem(
                  size,
                  Icons.calendar_today_rounded,
                  'Date',
                  _formatDate(state.selectedDate),
                ),
                SizedBox(height: size.height * 0.008),
                _buildScheduleItem(
                  size,
                  Icons.access_time_rounded,
                  'Time Window',
                  '${_formatTimeOfDay(state.startTime)} - ${_formatTimeOfDay(state.endTime)}',
                ),
                if (state.isRecurring) ...[
                  SizedBox(height: size.height * 0.008),
                  _buildScheduleItem(
                    size,
                    Icons.repeat_rounded,
                    'Recurring',
                    state.recurrencePattern ?? 'Not specified',
                  ),
                  if (state.recurrencePattern != null) ...[
                    SizedBox(height: size.height * 0.008),
                    ..._buildRecurrenceDetails(size, state),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildScheduleItem(
    Size size,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, color: AppColors.mediumGreen, size: 16),
        SizedBox(width: size.width * 0.025),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontFamily: 'Outfit',
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  static List<Widget> _buildRecurrenceDetails(
    Size size,
    ServiceSelectionState state,
  ) {
    List<Widget> details = [];
    final pattern = state.recurrencePattern!;

    // Show selected days for different patterns
    if (pattern == 'Weekly' || pattern == 'Every Other Week') {
      if (state.selectedWeeklyDays.isNotEmpty) {
        final dayNames = _getDayNames(state.selectedWeeklyDays);
        details.add(
          _buildScheduleItem(size, Icons.today_rounded, 'Day', dayNames),
        );
        details.add(SizedBox(height: size.height * 0.008));
      }
    } else if (pattern == 'Twice a Week') {
      if (state.selectedTwiceWeeklyDays.isNotEmpty) {
        final dayNames = _getDayNames(state.selectedTwiceWeeklyDays);
        details.add(
          _buildScheduleItem(size, Icons.today_rounded, 'Days', dayNames),
        );
        details.add(SizedBox(height: size.height * 0.008));
      }
    } else if (pattern == 'Monthly') {
      if (state.monthlyDate != null) {
        details.add(
          _buildScheduleItem(
            size,
            Icons.calendar_month_rounded,
            'Monthly Date',
            '${state.monthlyDate}${_getOrdinalSuffix(state.monthlyDate!)} of month',
          ),
        );
        details.add(SizedBox(height: size.height * 0.008));
      }
    }

    // Always show occurrence count (calculated if not set)
    final calculatedCount = _calculateOccurrenceCount(state);
    details.add(
      _buildScheduleItem(
        size,
        Icons.confirmation_number_rounded,
        'Occurrences',
        calculatedCount != null ? '$calculatedCount times' : 'Not specified',
      ),
    );

    // Show end condition
    if (state.endCondition != null) {
      details.add(SizedBox(height: size.height * 0.008));

      if (state.endCondition == 'Date' && state.selectedEndDate != null) {
        details.add(
          _buildScheduleItem(
            size,
            Icons.event_rounded,
            'Ends On',
            _formatDate(state.selectedEndDate),
          ),
        );
      }
    }

    return details;
  }

  static String _getDayNames(List<int> dayNumbers) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return dayNumbers.map((dayNum) => dayNames[dayNum - 1]).join(', ');
  }

  static String _getOrdinalSuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  static int? _calculateOccurrenceCount(ServiceSelectionState state) {
    if (state.occurrenceCount != null && state.occurrenceCount! > 0) {
      return state.occurrenceCount;
    }
    if (state.endCondition == 'Date' &&
        state.selectedDate != null &&
        state.selectedEndDate != null &&
        state.recurrencePattern != null &&
        state.recurrencePattern!.isNotEmpty) {
      final start = DateTime(
        state.selectedDate!.year,
        state.selectedDate!.month,
        state.selectedDate!.day,
      );
      final end = DateTime(
        state.selectedEndDate!.year,
        state.selectedEndDate!.month,
        state.selectedEndDate!.day,
      );
      int count = 0;
      switch (state.recurrencePattern) {
        case 'Weekly':
        case 'Every Other Week':
          if (state.selectedWeeklyDays.isEmpty) return null;
          // For each week, check if the selected day occurs between start and end
          DateTime current = start;
          while (!current.isAfter(end)) {
            if (state.selectedWeeklyDays.contains(current.weekday)) {
              count++;
            }
            current = current.add(Duration(days: 1));
          }
          break;
        case 'Twice a Week':
          if (state.selectedTwiceWeeklyDays.length != 2) return null;
          DateTime current = start;
          while (!current.isAfter(end)) {
            if (state.selectedTwiceWeeklyDays.contains(current.weekday)) {
              count++;
            }
            current = current.add(Duration(days: 1));
          }
          break;
        case 'Monthly':
          if (state.monthlyDate == null) return null;
          DateTime current = DateTime(
            start.year,
            start.month,
            state.monthlyDate!,
          );
          if (current.isBefore(start)) {
            current = DateTime(start.year, start.month + 1, state.monthlyDate!);
          }
          while (!current.isAfter(end)) {
            if (current.day == state.monthlyDate) {
              count++;
            }
            int nextMonth = current.month + 1;
            int nextYear = current.year;
            if (nextMonth > 12) {
              nextMonth = 1;
              nextYear++;
            }
            try {
              current = DateTime(nextYear, nextMonth, state.monthlyDate!);
            } catch (_) {
              // Skip months that don't have this date (e.g., Feb 30)
              current = DateTime(
                nextYear,
                nextMonth,
                1,
              ).add(Duration(days: 31));
            }
          }
          break;
        default:
          return null;
      }
      return count > 0 ? count : null;
    }
    return null;
  }

  static String _formatDate(DateTime? date) {
    if (date == null) return 'Not selected';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}
