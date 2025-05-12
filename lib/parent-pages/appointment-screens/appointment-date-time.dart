import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/summary.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:intl/intl.dart';

class AppointmentDateTime extends StatefulWidget {
  const AppointmentDateTime({super.key});

  @override
  _AppointmentDateTimeState createState() => _AppointmentDateTimeState();
}

class _AppointmentDateTimeState extends State<AppointmentDateTime> {
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now().add(const Duration(days: 1)),
  );
  String _dateRangeText = '';
  TimeOfDay _startTime = const TimeOfDay(hour: 12, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 23, minute: 0);
  bool _isRecurring = false;

  bool _hasSelectedDate = false;

  @override
  void initState() {
    super.initState();
    _updateDateRangeText();
  }

  void _updateDateRangeText() {
    if (!_hasSelectedDate) {
      setState(() {
        _dateRangeText = 'Select a date range';
      });
      return;
    }

    final DateFormat formatter = DateFormat('MMM d, yyyy');
    setState(() {
      _dateRangeText =
          _selectedDateRange.start == _selectedDateRange.end
              ? formatter.format(_selectedDateRange.start)
              : '${formatter.format(_selectedDateRange.start)} - ${formatter.format(_selectedDateRange.end)}';
    });
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.mediumGreen,
              onPrimary: Colors.white,
              surface: AppColors.cream,
              onSurface: Colors.black,
              secondary: AppColors.lightGreen,
            ),
            dialogBackgroundColor: AppColors.cream,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
        _hasSelectedDate = true;
        _updateDateRangeText();
      });
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
    );
    if (picked != null) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  String _formatTime(TimeOfDay time) {
    return time.format(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.mediumGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Date and Time",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
          vertical: screenHeight * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "When do you need a sitter?",
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            Text(
              "Select Appointment Date Range",
              style: TextStyle(color: AppColors.darkGray, fontSize: 14),
            ),
            SizedBox(height: screenHeight * 0.01),
            InkWell(
              onTap: () => _selectDateRange(context),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(screenWidth * 0.035),
                  border: Border.all(
                    color: AppColors.darkGreen,
                    width: screenWidth * 0.003,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.03,
                    vertical: screenHeight * 0.02,
                  ),
                  child: Row(
                    children: [
                      Text(
                        _dateRangeText,
                        style: TextStyle(
                          fontSize: 18,
                          color:
                              _hasSelectedDate ? Colors.black : AppColors.gray,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.calendar_today_outlined,
                        size: screenWidth * 0.065,
                        color: AppColors.darkGreen,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Do you have a preferred window when you'd like your sitter to arrive? If you don't have a preference, just select the entire day.",
              style: TextStyle(color: AppColors.gray, fontSize: 14),
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Start Time",
                        style: TextStyle(
                          color: AppColors.darkGray,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      GestureDetector(
                        onTap: () => _selectStartTime(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.05,
                            vertical: screenHeight * 0.02,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.darkGreen),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.025,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatTime(_startTime),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down_sharp,
                                color: AppColors.darkGray,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "End Time",
                        style: TextStyle(
                          color: AppColors.darkGray,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      GestureDetector(
                        onTap: () => _selectEndTime(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.05,
                            vertical: screenHeight * 0.02,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.darkGreen),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.025,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatTime(_endTime),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down_sharp,
                                color: AppColors.darkGray,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Date range and time slots are only a request and are not guaranteed unless confirmed directly with the sitter.",
              style: TextStyle(color: AppColors.darkGray, fontSize: 14),
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Recurring Appointment",
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Switch(
                  value: _isRecurring,
                  onChanged: (bool value) {
                    setState(() {
                      _isRecurring = value;
                    });
                  },
                  activeColor: AppColors.neutralBeige,
                  activeTrackColor: AppColors.primaryButton,
                  inactiveThumbColor: AppColors.neutralBeige,
                  inactiveTrackColor: AppColors.neutralGray,
                ),
              ],
            ),
            if (_isRecurring)
              Padding(
                padding: EdgeInsets.only(top: screenHeight * 0.01),
                child: Text(
                  "Recurring appointments will repeat weekly on the selected days.",
                  style: TextStyle(color: AppColors.darkGray, fontSize: 14),
                ),
              ),
            const Spacer(),
            CustomButton(
              text: 'CONTINUE',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const Summary()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
