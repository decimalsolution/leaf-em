// ignore_for_file: unused_field

import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/summary.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class AppointmentDateTime extends StatefulWidget {
  const AppointmentDateTime({super.key});

  @override
  _AppointmentDateTimeState createState() => _AppointmentDateTimeState();
}

class _AppointmentDateTimeState extends State<AppointmentDateTime> {
  DateTimeRange _selectedDateRange = ServiceSelectionState().selectedDateRange;
  String _dateRangeText = '';
  TimeOfDay _startTime = ServiceSelectionState().startTime;
  TimeOfDay _endTime = ServiceSelectionState().endTime;
  bool _isRecurring = ServiceSelectionState().isRecurring;
  bool _hasSelectedDate = false;
  String _recurrencePattern = ServiceSelectionState().recurrencePattern;
  String _endCondition = ServiceSelectionState().endCondition;
  DateTime? _selectedEndDate = ServiceSelectionState().selectedEndDate;
  int? _occurrenceCount = ServiceSelectionState().occurrenceCount;

  @override
  void initState() {
    super.initState();
    _updateDateRangeText();
  }

  void _updateDateRangeText() {
    if (!_hasSelectedDate) {
      setState(() {
        _dateRangeText = 'Select a date';
      });
      return;
    }

    final DateFormat formatter = DateFormat('MMM d, yyyy');
    setState(() {
      // If the start and end date are the same, it's a single date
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
            dialogTheme: DialogThemeData(backgroundColor: AppColors.cream),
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
            // typography:
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    // Ensure that the end time cannot be before the start time
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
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
    if (picked != null &&
        picked.hour >= _startTime.hour &&
        (picked.hour > _startTime.hour || picked.minute >= _startTime.minute)) {
      setState(() {
        _endTime = picked;
      });
    } else {
      // Show a dialog or snack bar to let the user know the selected time is invalid
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("End time must be after the start time.")),
      );
    }
  }

  String _formatTime(TimeOfDay time) {
    return time.format(context);
  }

  String? _validateAppointment() {
    if (!_hasSelectedDate) {
      return 'Please select an appointment date.';
    }
    // Time validation is already handled in pickers, but double-check
    if (_endTime.hour < _startTime.hour ||
        (_endTime.hour == _startTime.hour &&
            _endTime.minute <= _startTime.minute)) {
      return 'End time must be after start time.';
    }
    if (_isRecurring) {
      if (_recurrencePattern.isEmpty) {
        return 'Please select a recurrence pattern.';
      }
      if (_endCondition.isEmpty) {
        return 'Please select an end condition for recurrence.';
      }
      if (_endCondition == 'Date' && _selectedEndDate == null) {
        return 'Please select an end date for recurrence.';
      }
      if (_endCondition == 'Occurrences' &&
          (_occurrenceCount == null || _occurrenceCount! <= 0)) {
        return 'Please enter a valid number of occurrences.';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: CustomButton(
          text: 'CONTINUE',
          onPressed: () {
            final error = _validateAppointment();
            if (error != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error)));
              return;
            }
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (context) => const Summary()));
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'DATE AND TIME',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.lightGreen,
                        fontFamily: 'Unbounded-Bold',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.01),
                ProgressDivider(currentStep: 5, totalSteps: 6),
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
                                vertical: screenHeight * 0.02,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.darkGreen),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.025,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatTime(_startTime),
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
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
                                vertical: screenHeight * 0.02,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.darkGreen),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.025,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatTime(_endTime),
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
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
                    Text(
                      "Recurring Appointment",
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 16,
                        fontFamily: 'Unbounded-Medium',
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
                if (_isRecurring) ...[
                  Padding(
                    padding: EdgeInsets.only(top: screenHeight * 0.01),
                    child: Text(
                      "Recurring appointments will repeat on the selected pattern.",
                      style: TextStyle(
                        color: AppColors.darkGray,
                        fontSize: 14,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  Text(
                    "Recurrence Pattern",
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 16,
                      fontFamily: 'Unbounded-Medium',
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: RadioListTile(
                          title: Text(
                            'Weekly',
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              fontSize: 14,
                            ),
                          ),
                          contentPadding: EdgeInsets.zero,
                          value: 'Weekly',
                          groupValue: _recurrencePattern,
                          activeColor: AppColors.primaryButton,
                          onChanged: (String? value) {
                            setState(() {
                              _recurrencePattern = value!;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: RadioListTile(
                          title: Text(
                            'Fortnightly',
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              fontSize: 14,
                            ),
                          ),
                          contentPadding: EdgeInsets.zero,
                          value: 'Fortnightly',
                          groupValue: _recurrencePattern,
                          activeColor: AppColors.primaryButton,
                          onChanged: (String? value) {
                            setState(() {
                              _recurrencePattern = value!;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: RadioListTile(
                          title: Text(
                            'Monthly',
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              fontSize: 14,
                            ),
                          ),
                          contentPadding: EdgeInsets.zero,
                          value: 'Monthly',
                          groupValue: _recurrencePattern,
                          activeColor: AppColors.primaryButton,
                          onChanged: (String? value) {
                            setState(() {
                              _recurrencePattern = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_recurrencePattern.isNotEmpty) ...[
                    SizedBox(height: screenHeight * 0.015),
                    Text(
                      "End Condition",
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 16,
                        fontFamily: 'Unbounded-Medium',
                      ),
                    ),
                    RadioListTile(
                      title: Text(
                        'End by Date',
                        style: TextStyle(fontFamily: 'Outfit-Medium'),
                      ),
                      value: 'Date',
                      groupValue: _endCondition,
                      activeColor: AppColors.primaryButton,
                      onChanged: (String? value) {
                        setState(() {
                          _endCondition = value!;
                        });
                      },
                    ),
                    if (_endCondition == 'Date')
                      ListTile(
                        title: Text(
                          _selectedEndDate == null
                              ? 'Select End Date'
                              : 'End Date: ${DateFormat('MMM d, yyyy').format(_selectedEndDate!)}',
                          style: TextStyle(fontFamily: 'Outfit-Medium'),
                        ),
                        trailing: Icon(
                          Icons.calendar_today,
                          color: AppColors.darkGreen,
                        ),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              _selectedEndDate = picked;
                            });
                          }
                        },
                      ),
                    RadioListTile(
                      title: Text(
                        'End after number of occurrences',
                        style: TextStyle(fontFamily: 'Outfit-Medium'),
                      ),
                      value: 'Occurrences',
                      groupValue: _endCondition,
                      activeColor: AppColors.primaryButton,
                      onChanged: (String? value) {
                        setState(() {
                          _endCondition = value!;
                        });
                      },
                    ),
                    if (_endCondition == 'Occurrences')
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.05,
                        ),
                        child: TextField(
                          keyboardType: TextInputType.number,
                          style: TextStyle(
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.darkGray,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Number of Occurrences',
                            hintStyle: TextStyle(fontFamily: 'Outfit-Medium'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _occurrenceCount = int.tryParse(value);
                            });
                          },
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
