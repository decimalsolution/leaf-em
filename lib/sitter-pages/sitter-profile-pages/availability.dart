import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:table_calendar/table_calendar.dart';

class Availability extends StatefulWidget {
  const Availability({super.key});

  @override
  State<Availability> createState() => _AvailabilityState();
}

class _AvailabilityState extends State<Availability> {
  final Set<DateTime> _unavailableDates = {};
  final DateTime _focusedDay = DateTime.now();
  // ignore: unused_field
  DateTime? _selectedDay;

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _showConfirmationDialog(String action, DateTime date) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            action == 'select' ? 'Mark Unavailable' : 'Delete Unavailable Date',
            style: TextStyle(fontSize: 20, fontFamily: 'Unbounded-Medium'),
            textAlign: TextAlign.center,
          ),
          content: Text(
            action == 'select'
                ? 'Are you sure you want to mark this date as unavailable?'
                : 'Are you sure you want to delete this date from the unavailable list?',
            style: TextStyle(fontSize: 16, fontFamily: 'Outfit-Regular'),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.darkGreen,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                action == 'select' ? 'Mark' : 'Delete',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.darkGreen,
                ),
              ),
              onPressed: () {
                if (action == 'select') {
                  setState(() {
                    if (_unavailableDates.any((d) => _isSameDay(d, date))) {
                      _unavailableDates.removeWhere((d) => _isSameDay(d, date));
                    } else {
                      _unavailableDates.add(date);
                    }
                  });
                } else if (action == 'delete') {
                  setState(() {
                    _unavailableDates.remove(date);
                  });
                }
                Navigator.of(context).pop();
              },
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
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -screenWidth * 0.03,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
            size: screenWidth * 0.04,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Availability',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.darkGreen,
                    width: screenWidth * 0.001,
                  ),
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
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
                    titleTextStyle: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Unbounded',
                      color: AppColors.darkGreen,
                    ),
                    weekendStyle: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Unbounded',
                      color: AppColors.gray,
                    ),
                  ),
                  focusedDay: _focusedDay,
                  selectedDayPredicate:
                      (day) => _unavailableDates.any((d) => _isSameDay(d, day)),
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
                      fontFamily: 'Outfit-Medium',
                    ),
                    todayTextStyle: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                    ),
                    selectedDecoration: BoxDecoration(
                      color: AppColors.coral,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Unavailable Dates:',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.darkGreen,
                ),
              ),
              Expanded(
                child: ListView(
                  children:
                      _unavailableDates
                          .map(
                            (date) => Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: screenHeight * 0.007,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.darkGreen,
                                    width: screenWidth * 0.002,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.03,
                                  ),
                                ),
                                child: ListTile(
                                  title: Text(
                                    '${date.year}-${date.month}-${date.day}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                  trailing: IconButton(
                                    icon: Icon(Icons.delete_outline_outlined),
                                    onPressed: () {
                                      _showConfirmationDialog('delete', date);
                                    },
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
