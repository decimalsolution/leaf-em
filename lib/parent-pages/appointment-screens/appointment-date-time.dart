import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/summary.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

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
    // Restore previously selected values
    _hasSelectedDate = _state.selectedDate != null;
    _updateDateText();

    // Restore time values
    _state.startTime = _state.startTime;
    _state.endTime = _state.endTime;

    // Restore recurring appointment values
    _state.isRecurring = _state.isRecurring;
    _state.recurrencePattern = _state.recurrencePattern;
    _state.endCondition = _state.endCondition;
    _state.selectedEndDate = _state.selectedEndDate;
    _state.occurrenceCount = _state.occurrenceCount;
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
      _dateText = formatter.format(_state.selectedDate ?? DateTime.now());
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _state.selectedDate ?? DateTime.now(),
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
      // Check if this is a rescheduling attempt
      if (_state.originalAppointmentDate != null) {
        // Compare the picked date with the original appointment date
        final originalDate = _state.originalAppointmentDate!;
        if (picked.year == originalDate.year &&
            picked.month == originalDate.month &&
            picked.day == originalDate.day) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Cannot reschedule to the same date. Please select a different date.",
              ),
            ),
          );
          return;
        }
      }

      setState(() {
        _state.selectedDate = picked;
        _hasSelectedDate = true;
        _updateDateText();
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
        _state.startTime = picked;
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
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
        picked.hour >= _state.startTime.hour &&
        (picked.hour > _state.startTime.hour ||
            picked.minute >= _state.startTime.minute)) {
      setState(() {
        _state.endTime = picked;
      });
    } else {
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
    if (_state.selectedDate != null && !_hasSelectedDate) {
      _hasSelectedDate = true;
      _updateDateText();
    }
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
                  onTap: () => _selectDate(context),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                      border: Border.all(
                        color: AppColors.darkGreen,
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
                                vertical: screenHeight * 0.012,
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
                                    _formatTime(_state.startTime),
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
                                vertical: screenHeight * 0.012,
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
                                    _formatTime(_state.endTime),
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
                      value: _state.isRecurring,
                      onChanged: (bool value) {
                        setState(() {
                          _state.isRecurring = value;
                          if (!value) {
                            _state.recurrencePattern = null;
                            _state.endCondition = null;
                            _state.selectedEndDate = null;
                            _state.occurrenceCount = null;
                          }
                        });
                      },
                      activeColor: AppColors.neutralBeige,
                      activeTrackColor: AppColors.primaryButton,
                      inactiveThumbColor: AppColors.neutralBeige,
                      inactiveTrackColor: AppColors.neutralGray,
                    ),
                  ],
                ),
                if (_state.isRecurring) ...[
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
                          groupValue: _state.recurrencePattern,
                          activeColor: AppColors.primaryButton,
                          onChanged: (String? value) {
                            if (value != null) {
                              setState(() {
                                _state.recurrencePattern = value;
                                _state.endCondition = null;
                                _state.selectedEndDate = null;
                                _state.occurrenceCount = null;
                              });
                            }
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
                          groupValue: _state.recurrencePattern,
                          activeColor: AppColors.primaryButton,
                          onChanged: (String? value) {
                            if (value != null) {
                              setState(() {
                                _state.recurrencePattern = value;
                                _state.endCondition = null;
                                _state.selectedEndDate = null;
                                _state.occurrenceCount = null;
                              });
                            }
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
                          groupValue: _state.recurrencePattern,
                          activeColor: AppColors.primaryButton,
                          onChanged: (String? value) {
                            if (value != null) {
                              setState(() {
                                _state.recurrencePattern = value;
                                _state.endCondition = null;
                                _state.selectedEndDate = null;
                                _state.occurrenceCount = null;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_state.recurrencePattern != null &&
                      _state.recurrencePattern!.isNotEmpty) ...[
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
                      groupValue: _state.endCondition,
                      activeColor: AppColors.primaryButton,
                      onChanged: (String? value) {
                        setState(() {
                          _state.endCondition = value!;
                          _state.occurrenceCount = null;
                        });
                      },
                    ),
                    if (_state.endCondition == 'Date')
                      ListTile(
                        title: Text(
                          _state.selectedEndDate == null
                              ? 'Select End Date'
                              : 'End Date: ${DateFormat('MMM d, yyyy').format(_state.selectedEndDate!)}',
                          style: TextStyle(fontFamily: 'Outfit-Medium'),
                        ),
                        trailing: Icon(
                          Icons.calendar_today,
                          color: AppColors.darkGreen,
                        ),
                        onTap: () async {
                          if (_state.selectedDate == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Please select an appointment date first",
                                ),
                              ),
                            );
                            return;
                          }
                          DateTime? firstDate;
                          DateTime? lastDate;
                          switch (_state.recurrencePattern) {
                            case 'Weekly':
                              firstDate = _state.selectedDate!.add(
                                const Duration(days: 7),
                              );
                              lastDate = _state.selectedDate!.add(
                                const Duration(days: 365),
                              );
                              break;
                            case 'Fortnightly':
                              firstDate = _state.selectedDate!.add(
                                const Duration(days: 14),
                              );
                              lastDate = _state.selectedDate!.add(
                                const Duration(days: 730),
                              );
                              break;
                            case 'Monthly':
                              firstDate = DateTime(
                                _state.selectedDate!.year,
                                _state.selectedDate!.month + 1,
                                _state.selectedDate!.day,
                              );
                              lastDate = DateTime(
                                _state.selectedDate!.year + 3,
                                _state.selectedDate!.month,
                                _state.selectedDate!.day,
                              );
                              break;
                            default:
                              firstDate = _state.selectedDate!.add(
                                const Duration(days: 1),
                              );
                              lastDate = DateTime(2100);
                          }

                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _state.selectedEndDate ?? firstDate,
                            firstDate: firstDate,
                            lastDate: lastDate,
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
                                  dialogTheme: DialogThemeData(
                                    backgroundColor: AppColors.cream,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setState(() {
                              _state.selectedEndDate = picked;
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
                      groupValue: _state.endCondition,
                      activeColor: AppColors.primaryButton,
                      onChanged: (String? value) {
                        setState(() {
                          _state.endCondition = value!;
                          _state.selectedEndDate = null;
                        });
                      },
                    ),
                    if (_state.endCondition == 'Occurrences')
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.05,
                        ),
                        child: TextField(
                          keyboardType: TextInputType.number,
                          controller: TextEditingController(
                            text: _state.occurrenceCount?.toString() ?? '',
                          ),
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
                            errorText: _validateOccurrences(),
                            errorStyle: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.coral,
                              fontSize: 12,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _state.occurrenceCount = int.tryParse(value);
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

  String? _validateOccurrences() {
    if (_state.endCondition == 'Occurrences') {
      if (_state.occurrenceCount == null) {
        return 'Please enter number of occurrences';
      }
      if (_state.occurrenceCount! <= 0) {
        return 'Number of occurrences must be greater than 0';
      }
      if (_state.occurrenceCount! > 100) {
        return 'Maximum 100 occurrences allowed';
      }
    }
    return null;
  }
}
