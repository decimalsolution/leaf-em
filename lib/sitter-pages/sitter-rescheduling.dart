import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';

class SitterRescheduling extends StatefulWidget {
  final String appointmentDate;
  final String appointmentTime;

  const SitterRescheduling({
    super.key,
    required this.appointmentDate,
    required this.appointmentTime,
  });

  @override
  _SitterReschedulingState createState() => _SitterReschedulingState();
}

class _SitterReschedulingState extends State<SitterRescheduling> {
  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasSelectedDate = false;
  String _dateText = '';
  String? _dateError;
  String? _startTimeError;
  String? _endTimeError;
  DateTime? _originalDate;
  TimeOfDay? _originalStartTime;
  TimeOfDay? _originalEndTime;

  @override
  void initState() {
    super.initState();
    _initializeDateTime();
  }

  void _initializeDateTime() {
    try {
      // Parse the initial appointment date
      _selectedDate = _parseDateString(widget.appointmentDate);
      _originalDate = _selectedDate;
      _hasSelectedDate = true;
      _updateDateText();

      // Parse the time range (e.g., "12:00 am - 11:00 pm")
      final timeRange = widget.appointmentTime;
      final times = timeRange.split(' - ');

      if (times.length == 2) {
        _startTime = _parseTimeString(times[0].trim());
        _endTime = _parseTimeString(times[1].trim());
        _originalStartTime = _startTime;
        _originalEndTime = _endTime;
      } else {
        throw FormatException('Invalid time format: $timeRange');
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error parsing appointment data: ${e.toString()}';
      });
      // Set default values as fallback
      _selectedDate = DateTime.now();
      _startTime = TimeOfDay.now();
      _endTime = TimeOfDay(
        hour: TimeOfDay.now().hour + 1,
        minute: TimeOfDay.now().minute,
      );
    }
  }

  void _updateDateText() {
    if (!_hasSelectedDate) {
      setState(() {
        _dateText = 'Select a date';
      });
      return;
    }

    final DateFormat formatter = DateFormat('MMM d, yyyy');
    setState(() {
      _dateText = formatter.format(_selectedDate ?? DateTime.now());
    });
  }

  DateTime _parseDateString(String dateString) {
    // Try multiple date formats
    final formats = ['MM/dd/yyyy', 'dd/MM/yyyy', 'yyyy-MM-dd', 'MMM d, yyyy'];

    for (String format in formats) {
      try {
        return DateFormat(format).parse(dateString);
      } catch (e) {
        continue;
      }
    }

    // If all formats fail, try parsing as DateTime string
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      throw FormatException('Unable to parse date: $dateString');
    }
  }

  TimeOfDay _parseTimeString(String timeString) {
    try {
      // Handle 12-hour format with am/pm (e.g., "12:00 am" or "11:00 pm")
      if (timeString.toLowerCase().contains('am') ||
          timeString.toLowerCase().contains('pm')) {
        final format = DateFormat('h:mm a');
        final dateTime = format.parse(timeString.toLowerCase());
        return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
      }

      // Handle 24-hour format (e.g., "14:30")
      final parts = timeString.split(':');
      if (parts.length == 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        return TimeOfDay(hour: hour, minute: minute);
      }

      throw FormatException('Invalid time format');
    } catch (e) {
      throw FormatException('Unable to parse time: $timeString');
    }
  }

  void _validateDate() {
    if (_selectedDate == null) {
      setState(() {
        _dateError = 'Please select a date';
      });
      return;
    }

    if (_originalDate != null &&
        _selectedDate!.year == _originalDate!.year &&
        _selectedDate!.month == _originalDate!.month &&
        _selectedDate!.day == _originalDate!.day) {
      setState(() {
        _dateError = 'Cannot reschedule to the same date';
      });
      return;
    }

    setState(() {
      _dateError = null;
    });
  }

  void _validateStartTime() {
    if (_startTime == null) {
      setState(() {
        _startTimeError = 'Please select a start time';
      });
      return;
    }

    if (_originalStartTime != null &&
        _startTime!.hour == _originalStartTime!.hour &&
        _startTime!.minute == _originalStartTime!.minute) {
      setState(() {
        _startTimeError = 'Cannot reschedule to the same start time';
      });
      return;
    }

    setState(() {
      _startTimeError = null;
    });
  }

  void _validateEndTime() {
    if (_endTime == null) {
      setState(() {
        _endTimeError = 'Please select an end time';
      });
      return;
    }

    if (_originalEndTime != null &&
        _endTime!.hour == _originalEndTime!.hour &&
        _endTime!.minute == _originalEndTime!.minute) {
      setState(() {
        _endTimeError = 'Cannot reschedule to the same end time';
      });
      return;
    }

    if (_startTime != null && !_isEndTimeValid(_endTime!)) {
      setState(() {
        _endTimeError = 'End time must be after the start time';
      });
      return;
    }

    setState(() {
      _endTimeError = null;
    });
  }

  bool _validateAllFields() {
    _validateDate();
    _validateStartTime();
    _validateEndTime();

    return _dateError == null &&
        _startTimeError == null &&
        _endTimeError == null;
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _selectedDate ?? DateTime.now(),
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
            dialogTheme: DialogThemeData(backgroundColor: AppColors.cream),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _hasSelectedDate = true;
        _updateDateText();
        _validateDate();
      });
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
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
            dialogTheme: DialogThemeData(backgroundColor: AppColors.cream),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startTime = picked;
        _validateStartTime();
        _validateEndTime(); // Revalidate end time when start time changes

        // Auto-adjust end time if it's now before start time
        if (_endTime != null && !_isEndTimeValid(_endTime!)) {
          _endTime = TimeOfDay(hour: picked.hour + 1, minute: picked.minute);
          _validateEndTime();
        }
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          _endTime ??
          TimeOfDay(
            hour: (_startTime?.hour ?? 0) + 1,
            minute: _startTime?.minute ?? 0,
          ),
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
            dialogTheme: DialogThemeData(backgroundColor: AppColors.cream),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _endTime = picked;
        _validateEndTime();
      });
    }
  }

  bool _isEndTimeValid(TimeOfDay endTime) {
    if (_startTime == null) return true;

    final startMinutes = _startTime!.hour * 60 + _startTime!.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;

    return endMinutes > startMinutes;
  }

  String _formatTime(TimeOfDay time) {
    return time.format(context);
  }

  Future<void> _handleReschedule() async {
    if (!_validateAllFields()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Add your actual rescheduling logic here
      // await ApiService.rescheduleAppointment(...);

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        // Return the new appointment data
        Navigator.of(context).pop({
          'date': DateFormat('MM/dd/yyyy').format(_selectedDate!),
          'time': '${_formatTime(_startTime!)} - ${_formatTime(_endTime!)}',
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to reschedule appointment: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'Reschedule Appointment',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: screenHeight * 0.02),
                Text(
                  "When do you need a sitter?",
                  style: TextStyle(
                    color: AppColors.darkGray,
                    fontSize: 14,
                    fontFamily: 'Unbounded-Medium',
                  ),
                ),
                SizedBox(height: screenHeight * 0.015),
                Text(
                  "Select Appointment Date",
                  style: TextStyle(
                    color: AppColors.darkGray,
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                      border: Border.all(
                        color:
                            _dateError != null
                                ? AppColors.coral
                                : AppColors.darkGreen,
                        width: screenWidth * 0.003,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.03,
                        vertical: screenHeight * 0.012,
                      ),
                      child: Row(
                        children: [
                          Text(
                            _dateText,
                            style: TextStyle(
                              fontSize: 18,
                              color:
                                  _hasSelectedDate
                                      ? Colors.black
                                      : AppColors.gray,
                              fontFamily: 'Outfit',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.calendar_today_outlined,
                            size: screenWidth * 0.06,
                            color:
                                _dateError != null
                                    ? AppColors.coral
                                    : AppColors.darkGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_dateError != null)
                  Padding(
                    padding: EdgeInsets.only(
                      left: screenWidth * 0.03,
                      top: screenHeight * 0.005,
                    ),
                    child: Text(
                      _dateError!,
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 14,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                  ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  "Do you have a preferred window when you'd like your sitter to arrive? If you don't have a preference, just select the entire day.",
                  style: TextStyle(
                    color: AppColors.darkGray,
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                  ),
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
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          GestureDetector(
                            onTap: () => _selectStartTime(context),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.05,
                                vertical: screenHeight * 0.012,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color:
                                      _startTimeError != null
                                          ? AppColors.coral
                                          : AppColors.darkGreen,
                                ),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.025,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _startTime != null
                                        ? _formatTime(_startTime!)
                                        : 'Select Time',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_down_sharp,
                                    color:
                                        _startTimeError != null
                                            ? AppColors.coral
                                            : AppColors.darkGray,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_startTimeError != null)
                            Padding(
                              padding: EdgeInsets.only(
                                left: screenWidth * 0.03,
                                top: screenHeight * 0.005,
                              ),
                              child: Text(
                                _startTimeError!,
                                style: TextStyle(
                                  color: AppColors.coral,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Regular',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.05),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "End Time",
                            style: TextStyle(
                              color: AppColors.darkGray,
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          GestureDetector(
                            onTap: () => _selectEndTime(context),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.05,
                                vertical: screenHeight * 0.012,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color:
                                      _endTimeError != null
                                          ? AppColors.coral
                                          : AppColors.darkGreen,
                                ),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.025,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _endTime != null
                                        ? _formatTime(_endTime!)
                                        : 'Select Time',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_down_sharp,
                                    color:
                                        _endTimeError != null
                                            ? AppColors.coral
                                            : AppColors.darkGray,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_endTimeError != null)
                            Padding(
                              padding: EdgeInsets.only(
                                left: screenWidth * 0.03,
                                top: screenHeight * 0.005,
                              ),
                              child: Text(
                                _endTimeError!,
                                style: TextStyle(
                                  color: AppColors.coral,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Regular',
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
                  style: TextStyle(
                    color: AppColors.darkGray,
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
                SizedBox(height: screenHeight * 0.04),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleReschedule,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.02,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child:
                        _isLoading
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : Text(
                              'Reschedule Appointment',
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Outfit-Bold',
                                color: Colors.white,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
