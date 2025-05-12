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
  DateTime _focusedDay = DateTime.now();
  // ignore: unused_field
  DateTime? _selectedDay;

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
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
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate:
                (day) => _unavailableDates.any((d) => _isSameDay(d, day)),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
                if (_unavailableDates.any((d) => _isSameDay(d, selectedDay))) {
                  _unavailableDates.removeWhere(
                    (d) => _isSameDay(d, selectedDay),
                  );
                } else {
                  _unavailableDates.add(selectedDay);
                }
              });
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
          SizedBox(height: screenHeight * 0.02),
          Text(
            'Unavailable Dates:',
            style: TextStyle(
              fontSize: 18,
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
                          padding: EdgeInsets.all(screenWidth * 0.03),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.001,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.01,
                              ),
                            ),
                            child: ListTile(
                              title: Text(
                                '${date.year}-${date.month}-${date.day}',
                              ),
                              trailing: IconButton(
                                icon: Icon(Icons.delete),
                                onPressed: () {
                                  setState(() {
                                    _unavailableDates.remove(date);
                                  });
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
    );
  }
}
