import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/services/unavailability_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/appointment_header.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom_calendar.dart';

class AppointmentDateTime extends StatefulWidget {
  final String sitterId;
  const AppointmentDateTime({super.key, required this.sitterId});

  @override
  _AppointmentDateTimeState createState() => _AppointmentDateTimeState();
}

class _AppointmentDateTimeState extends State<AppointmentDateTime>
    with TickerProviderStateMixin {
  bool _hasSelectedDate = false;
  String _dateText = 'Select a date';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _showAdvancedOptions = false;
  final UnavailabilityService _unavailabilityService = UnavailabilityService();
  bool _isCheckingAvailability = false;
  bool _isSitterAvailable = true;

  @override
  void initState() {
    super.initState();
    ServiceSelectionState().sitterId = widget.sitterId;
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Restore previously selected values
    _hasSelectedDate = ServiceSelectionState().selectedDate != null;
    _updateDateText();

    // Restore time values
    ServiceSelectionState().startTime = ServiceSelectionState().startTime;
    ServiceSelectionState().endTime = ServiceSelectionState().endTime;

    // Restore recurring appointment values
    ServiceSelectionState().isRecurring = ServiceSelectionState().isRecurring;
    ServiceSelectionState().recurrencePattern =
        ServiceSelectionState().recurrencePattern;
    ServiceSelectionState().endCondition = ServiceSelectionState().endCondition;
    ServiceSelectionState().selectedEndDate =
        ServiceSelectionState().selectedEndDate;
    ServiceSelectionState().occurrenceCount =
        ServiceSelectionState().occurrenceCount;

    // Initialize defaults if recurring is enabled and options not set
    if (ServiceSelectionState().isRecurring &&
        ServiceSelectionState().recurrencePattern != null &&
        ServiceSelectionState().recurrencePattern!.isNotEmpty) {
      _initializeDefaultsIfNeeded();
    }

    _animationController.forward();

    // Check availability for initially selected date
    if (_hasSelectedDate) {
      _checkInitialDateAvailability();
    }
  }

  Future<void> _checkInitialDateAvailability() async {
    final selectedDate = ServiceSelectionState().selectedDate;

    setState(() {
      _isCheckingAvailability = true;
    });

    try {
      final availabilityResult = await _unavailabilityService
          .checkSitterAvailability(
            sitterId: widget.sitterId,
            date: selectedDate,
          );

      setState(() {
        _isCheckingAvailability = false;
      });

      if (availabilityResult['success'] == true) {
        final isAvailable = availabilityResult['data']?['available'] ?? false;

        if (isAvailable) {
          // Sitter is available for the initially selected date
          setState(() {
            _isSitterAvailable = true;
          });
        } else {
          // Keep the selected date but mark sitter as not available
          setState(() {
            _isSitterAvailable = false;
          });

          // Show message about unavailability
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "The sitter is not available on the selected date. Please choose a different date to continue.",
                ),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                duration: Duration(seconds: 4),
              ),
            );
          });
        }
      } else {
        setState(() {
          _isCheckingAvailability = false;
          _isSitterAvailable = false; // Assume not available if check fails
        });

        // Show error message but keep the selected date
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Could not verify sitter availability. Please reselect the date to check again.",
              ),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        });
      }
    } catch (e) {
      setState(() {
        _isCheckingAvailability = false;
        _isSitterAvailable = false; // Assume not available if error occurs
      });

      // Show error message but keep the selected date
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Error checking availability. Please reselect the date to verify.",
            ),
            backgroundColor: AppColors.coral,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      });
    }
  }

  void _setSmartDefaults(String pattern) {
    final currentDay =
        ServiceSelectionState().selectedDate?.weekday ?? DateTime.now().weekday;
    final selectedDate = ServiceSelectionState().selectedDate ?? DateTime.now();

    switch (pattern) {
      case 'Weekly':
      case 'Every Other Week':
        // Set today's day as default
        ServiceSelectionState().selectedWeeklyDays = [currentDay];
        ServiceSelectionState().selectedTwiceWeeklyDays = [];
        break;

      case 'Twice a Week':
        // Set today's day and 3 days from now
        final threeDaysFromNow =
            (currentDay + 2) % 7 + 1; // +3 days, wrapping around week
        ServiceSelectionState().selectedTwiceWeeklyDays = [
          currentDay,
          threeDaysFromNow,
        ];
        ServiceSelectionState().selectedWeeklyDays = [];
        break;

      case 'Monthly':
        // Set today's date as default
        final selectedDate =
            ServiceSelectionState().selectedDate ?? DateTime.now();
        ServiceSelectionState().monthlyDate = selectedDate.day;
        ServiceSelectionState().selectedWeeklyDays = [];
        ServiceSelectionState().selectedTwiceWeeklyDays = [];
        break;

      default:
        // Clear all selections
        ServiceSelectionState().selectedWeeklyDays = [];
        ServiceSelectionState().selectedTwiceWeeklyDays = [];
        ServiceSelectionState().monthlyDate = null;
        break;
    }
  }

  void _initializeDefaultsIfNeeded() {
    final pattern = ServiceSelectionState().recurrencePattern!;

    // Check if defaults need to be set based on current state
    switch (pattern) {
      case 'Weekly':
      case 'Every Other Week':
        if (ServiceSelectionState().selectedWeeklyDays.isEmpty) {
          _setSmartDefaults(pattern);
        }
        break;

      case 'Twice a Week':
        if (ServiceSelectionState().selectedTwiceWeeklyDays.length != 2) {
          _setSmartDefaults(pattern);
        }
        break;

      case 'Monthly':
        if (ServiceSelectionState().monthlyDate == null) {
          _setSmartDefaults(pattern);
        }
        break;
    }
  }

  @override
  void dispose() {
    ServiceSelectionState().clearSelections();
    _animationController.dispose();
    super.dispose();
  }

  void _updateDateText() {
    if (!_hasSelectedDate) {
      setState(() {
        _dateText = 'Select a date';
        _isSitterAvailable =
            true; // Reset availability when no date is selected
      });
      return;
    }

    final DateFormat formatter = DateFormat('MMM d, yyyy');
    setState(() {
      _dateText = formatter.format(
        ServiceSelectionState().selectedDate ?? DateTime.now(),
      );
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(16),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 400,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with close button
                Container(
                  margin: EdgeInsets.only(bottom: 8),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.mediumGreen,
                        AppColors.mediumGreen.withOpacity(0.5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mediumGreen.withOpacity(0.3),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Select Appointment Date',
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Outfit-SemiBold',
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Custom Calendar
                Flexible(
                  child: CustomCalendar(
                    selectedDate: ServiceSelectionState().selectedDate,
                    originalAppointmentDate:
                        ServiceSelectionState().originalAppointmentDate,
                    sitterId: widget.sitterId,
                    checkAvailability: (DateTime date) async {
                      return await _unavailabilityService
                          .checkSitterAvailability(
                            sitterId: widget.sitterId,
                            date: date,
                          );
                    },
                    onDateSelected: (DateTime selectedDate) async {
                      Navigator.of(context).pop(); // Close the dialog

                      setState(() {
                        _isCheckingAvailability = true;
                      });

                      try {
                        final availabilityResult = await _unavailabilityService
                            .checkSitterAvailability(
                              sitterId: widget.sitterId,
                              date: selectedDate,
                            );

                        setState(() {
                          _isCheckingAvailability = false;
                        });

                        if (availabilityResult['success'] == true) {
                          final isAvailable =
                              availabilityResult['data']?['available'] ?? false;

                          if (isAvailable) {
                            // Sitter is available, proceed with date selection
                            setState(() {
                              ServiceSelectionState().selectedDate =
                                  selectedDate;
                              _hasSelectedDate = true;
                              _isSitterAvailable = true;
                              _updateDateText();
                            });
                          } else {
                            // Sitter is not available
                            setState(() {
                              ServiceSelectionState().selectedDate =
                                  selectedDate;
                              _hasSelectedDate = true;
                              _isSitterAvailable = false;
                              _updateDateText();
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "The sitter is not available on this date. Please try selecting another date.",
                                ),
                                backgroundColor: AppColors.coral,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                margin: EdgeInsets.all(16),
                                action: SnackBarAction(
                                  label: 'OK',
                                  textColor: Colors.white,
                                  onPressed: () {
                                    ScaffoldMessenger.of(
                                      context,
                                    ).hideCurrentSnackBar();
                                  },
                                ),
                              ),
                            );
                          }
                        } else {
                          // API call failed
                          setState(() {
                            _isCheckingAvailability = false;
                            _isSitterAvailable = false;
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                availabilityResult['message'] ??
                                    "Failed to check availability. Please try again.",
                              ),
                              backgroundColor: AppColors.coral,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              margin: EdgeInsets.all(16),
                            ),
                          );
                        }
                      } catch (e) {
                        setState(() {
                          _isCheckingAvailability = false;
                          _isSitterAvailable = false;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "An error occurred while checking availability. Please try again.",
                            ),
                            backgroundColor: AppColors.coral,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: EdgeInsets.all(16),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: ServiceSelectionState().startTime,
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
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        ServiceSelectionState().startTime = picked;
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: ServiceSelectionState().endTime,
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
        picked.hour >= ServiceSelectionState().startTime.hour &&
        (picked.hour > ServiceSelectionState().startTime.hour ||
            picked.minute >= ServiceSelectionState().startTime.minute)) {
      setState(() {
        ServiceSelectionState().endTime = picked;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("End time must be after the start time."),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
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
    if (!_isSitterAvailable) {
      return 'The selected sitter is not available on this date. Please select a different date.';
    }
    // 24-hour gap validation
    final now = DateTime.now();
    final selectedDate = ServiceSelectionState().selectedDate;
    final startTime = ServiceSelectionState().startTime;
    final selectedDateTime = DateTime(
      selectedDate!.year,
      selectedDate.month,
      selectedDate.day,
      startTime.hour,
      startTime.minute,
    );

    if (selectedDateTime.difference(now).inMinutes < 24 * 60) {
      return 'Appointment must be at least 24 hours from now.';
    }
    // Ensure appointment is at least 30 minutes
    final start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      startTime.hour,
      startTime.minute,
    );
    final end = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      ServiceSelectionState().endTime.hour,
      ServiceSelectionState().endTime.minute,
    );
    if (end.difference(start).inMinutes < 30) {
      return 'Appointment duration must be at least 30 minutes.';
    }
    // Time validation is already handled in pickers, but double-check
    if (ServiceSelectionState().endTime.hour <
            ServiceSelectionState().startTime.hour ||
        (ServiceSelectionState().endTime.hour ==
                ServiceSelectionState().startTime.hour &&
            ServiceSelectionState().endTime.minute <=
                ServiceSelectionState().startTime.minute)) {
      return 'End time must be after start time.';
    }
    if (ServiceSelectionState().isRecurring) {
      if (ServiceSelectionState().recurrencePattern?.isEmpty ?? true) {
        return 'Please select a recurrence pattern.';
      }

      // Ensure defaults are set if not already configured
      final pattern = ServiceSelectionState().recurrencePattern!;
      _initializeDefaultsIfNeeded();

      // Validate critical configurations (defaults should handle most cases)
      if (pattern == 'Weekly' || pattern == 'Every Other Week') {
        if (ServiceSelectionState().selectedWeeklyDays.isEmpty) {
          return 'Please select a day of the week for your recurring appointment.';
        }
        if (ServiceSelectionState().selectedWeeklyDays.any(
          (day) => day < 1 || day > 7,
        )) {
          return 'Invalid day selection. Please select valid days of the week.';
        }
      } else if (pattern == 'Twice a Week') {
        if (ServiceSelectionState().selectedTwiceWeeklyDays.isEmpty) {
          return 'Please select 2 days for twice-weekly appointments.';
        }
        if (ServiceSelectionState().selectedTwiceWeeklyDays.length == 1) {
          return 'Please select a second day for twice-weekly appointments.';
        }
        if (ServiceSelectionState().selectedTwiceWeeklyDays.length != 2) {
          return 'Please select exactly 2 days for twice-weekly appointments.';
        }
        if (ServiceSelectionState().selectedTwiceWeeklyDays.any(
          (day) => day < 1 || day > 7,
        )) {
          return 'Invalid day selection. Please select valid days of the week.';
        }
        // Check for duplicate days
        if (ServiceSelectionState().selectedTwiceWeeklyDays.toSet().length !=
            2) {
          return 'Please select 2 different days for twice-weekly appointments.';
        }
      } else if (pattern == 'Monthly') {
        if (ServiceSelectionState().monthlyDate == null ||
            ServiceSelectionState().monthlyDate! < 1 ||
            ServiceSelectionState().monthlyDate! > 31) {
          return 'Please select a valid date (1-31) for monthly appointments.';
        }
      }

      if (ServiceSelectionState().endCondition?.isEmpty ?? true) {
        return 'Please select an end condition for recurrence.';
      }
      if (ServiceSelectionState().endCondition == 'Date' &&
          ServiceSelectionState().selectedEndDate == null) {
        return 'Please select an end date for recurrence.';
      }
      if (ServiceSelectionState().endCondition == 'Occurrences' &&
          (ServiceSelectionState().occurrenceCount == null ||
              ServiceSelectionState().occurrenceCount! <= 0)) {
        return 'Please enter a valid number of occurrences.';
      }
    }
    return null;
  }

  Widget _buildAdvancedOptionsSection(Size size) {
    final pattern = ServiceSelectionState().recurrencePattern;

    if (pattern == null || pattern.isEmpty) return SizedBox.shrink();

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                _showAdvancedOptions = !_showAdvancedOptions;
              });
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: EdgeInsets.all(size.width * 0.04),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.lightGreen.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    color: AppColors.mediumGreen,
                    size: 20,
                  ),
                  SizedBox(width: size.width * 0.025),
                  Expanded(
                    child: Text(
                      'Advanced Options',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  Text(
                    _getDefaultSelectionText(pattern),
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Outfit',
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(width: size.width * 0.02),
                  AnimatedRotation(
                    turns: _showAdvancedOptions ? 0.5 : 0,
                    duration: Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.gray,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        AnimatedContainer(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: _showAdvancedOptions ? null : 0,
          child:
              _showAdvancedOptions
                  ? Container(
                    margin: EdgeInsets.only(top: size.height * 0.015),
                    padding: EdgeInsets.all(size.width * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.lightGreen.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: _buildDaySelectionContent(size, pattern),
                  )
                  : SizedBox.shrink(),
        ),
      ],
    );
  }

  String _getDefaultSelectionText(String pattern) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final currentDay =
        ServiceSelectionState().selectedDate?.weekday ?? DateTime.now().weekday;

    switch (pattern) {
      case 'Weekly':
      case 'Every Other Week':
        return 'Default: ${days[currentDay - 1]}';
      case 'Twice a Week':
        final threeDaysFromNow = (currentDay + 2) % 7 + 1;
        return 'Default: ${days[currentDay - 1]}, ${days[threeDaysFromNow - 1]}';
      case 'Monthly':
        final date = ServiceSelectionState().selectedDate ?? DateTime.now();
        return 'Default: ${date.day}${_getOrdinalSuffix(date.day)} of month';
      default:
        return '';
    }
  }

  String _getOrdinalSuffix(int day) {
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

  Widget _buildMonthlyDateSelector(Size size, int defaultDate) {
    final selectedDate = ServiceSelectionState().monthlyDate ?? defaultDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(size.width * 0.04),
          decoration: BoxDecoration(
            color: AppColors.lightGreen.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.lightGreen.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                color: AppColors.mediumGreen,
                size: 20,
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Repeat on the ${selectedDate}${_getOrdinalSuffix(selectedDate)} of every month',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: size.height * 0.015),
        Text(
          'Select date (1-31):',
          style: TextStyle(
            fontSize: 13,
            fontFamily: 'Outfit-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.012),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.2,
            crossAxisSpacing: size.width * 0.015,
            mainAxisSpacing: size.height * 0.01,
          ),
          itemCount: 31,
          itemBuilder: (context, index) {
            final date = index + 1;
            final isSelected = ServiceSelectionState().monthlyDate == date;
            final isDefault = date == defaultDate;

            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  setState(() {
                    ServiceSelectionState().monthlyDate = date;
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color:
                        isSelected
                            ? AppColors.mediumGreen
                            : isDefault && !isSelected
                            ? AppColors.lightGreen.withOpacity(0.3)
                            : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          isSelected
                              ? AppColors.mediumGreen
                              : isDefault
                              ? AppColors.lightGreen
                              : AppColors.gray.withOpacity(0.3),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      date.toString(),
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily:
                            isSelected ? 'Outfit-SemiBold' : 'Outfit-Medium',
                        color:
                            isSelected
                                ? Colors.white
                                : isDefault && !isSelected
                                ? AppColors.mediumGreen
                                : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    if (ServiceSelectionState().selectedDate != null && !_hasSelectedDate) {
      _hasSelectedDate = true;
      _updateDateText();
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: size.width * 0.04),
                child: AppointmentHeader(
                  title: 'DATE AND TIME',
                  currentStep: 2,
                  totalSteps: 6,
                  screenHeight: size.height,
                  icon: Icons.calendar_today_rounded,
                  onBackPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),

            // Content Section
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(size.width * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Instructions Card
                      _buildInstructionsCard(size),
                      SizedBox(height: size.height * 0.02),

                      // Date Selection Card
                      _buildDateSelectionCard(size),
                      SizedBox(height: size.height * 0.02),

                      // Time Selection Card
                      _buildTimeSelectionCard(size),
                      SizedBox(height: size.height * 0.02),

                      // Additional Info Card
                      _buildAdditionalInfoCard(size),
                      SizedBox(height: size.height * 0.02),

                      // Recurring Appointment Card
                      _buildRecurringAppointmentCard(size),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Section with Continue Button
            Container(
              color: Colors.white,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(size.width * 0.03),
                  child: CustomButton(
                    text:
                        _isCheckingAvailability
                            ? 'CHECKING AVAILABILITY...'
                            : !_isSitterAvailable && _hasSelectedDate
                            ? 'SITTER NOT AVAILABLE'
                            : 'CONTINUE',
                    onPressed:
                        _isCheckingAvailability ||
                                (!_isSitterAvailable && _hasSelectedDate)
                            ? null
                            : () {
                              final error = _validateAppointment();
                              if (error != null) {
                                // Show dialog for 24-hour validation error
                                if (error.contains('24 hours from now')) {
                                  _show24HourValidationDialog(context);
                                } else {
                                  // Show snackbar for other validation errors
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(error),
                                      backgroundColor: AppColors.coral,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  );
                                }
                                return;
                              }
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const RequestServices(),
                                ),
                              );
                            },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionsCard(Size size) {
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
                  'Schedule Your Appointment',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.01),
          Text(
            'Choose when you need a plant sitter. Select your preferred date and time window for the appointment.',
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit',
              color: AppColors.gray,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelectionCard(Size size) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.mediumGreen.withOpacity(0.03),
            blurRadius: 24,
            offset: const Offset(0, 0),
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
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Text(
                "Appointment Date",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.015),
          Text(
            "Tap to open the calendar and select your preferred date",
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit',
              color: AppColors.gray,
              height: 1.3,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap:
                  _isCheckingAvailability ? null : () => _selectDate(context),
              borderRadius: BorderRadius.circular(16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient:
                      _hasSelectedDate
                          ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.mediumGreen.withOpacity(0.08),
                              AppColors.lightGreen.withOpacity(0.05),
                            ],
                          )
                          : null,
                  color:
                      _hasSelectedDate
                          ? null
                          : AppColors.cream.withOpacity(0.4),
                  border: Border.all(
                    color:
                        _hasSelectedDate
                            ? AppColors.mediumGreen.withOpacity(0.6)
                            : AppColors.gray.withOpacity(0.3),
                    width: _hasSelectedDate ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(size.width * 0.045),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              _hasSelectedDate
                                  ? AppColors.mediumGreen
                                  : AppColors.gray.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow:
                              _hasSelectedDate
                                  ? [
                                    BoxShadow(
                                      color: AppColors.mediumGreen.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                  : [],
                        ),
                        child: Icon(
                          _hasSelectedDate && !_isSitterAvailable
                              ? Icons.warning_rounded
                              : Icons.calendar_today_rounded,
                          size: 22,
                          color:
                              _hasSelectedDate ? Colors.white : AppColors.gray,
                        ),
                      ),
                      SizedBox(width: size.width * 0.04),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                fontSize: 16,
                                color:
                                    _isCheckingAvailability
                                        ? AppColors.gray
                                        : _hasSelectedDate
                                        ? AppColors.darkGreen
                                        : AppColors.gray,
                                fontFamily:
                                    _hasSelectedDate
                                        ? 'Outfit-SemiBold'
                                        : 'Outfit-Medium',
                              ),
                              child: Text(
                                _isCheckingAvailability
                                    ? 'Checking availability...'
                                    : _dateText,
                              ),
                            ),
                            if (_hasSelectedDate && !_isCheckingAvailability)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color:
                                            _isSitterAvailable
                                                ? AppColors.mediumGreen
                                                : AppColors.coral,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      _isSitterAvailable
                                          ? 'Sitter available'
                                          : 'Sitter not available',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'Outfit-Medium',
                                        color:
                                            _isSitterAvailable
                                                ? AppColors.mediumGreen
                                                : AppColors.coral,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        child:
                            _isCheckingAvailability
                                ? Container(
                                  width: 20,
                                  height: 20,
                                  margin: EdgeInsets.only(right: 4),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.mediumGreen,
                                    ),
                                  ),
                                )
                                : Container(
                                  padding: EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.calendar_view_month_rounded,
                                    size: 18,
                                    color: AppColors.mediumGreen,
                                  ),
                                ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSelectionCard(Size size) {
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
          Text(
            "Preferred Time Window",
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: size.height * 0.01),
          Text(
            "Select your preferred window for the sitter to arrive. If you don't have a preference, just select the entire day.",
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit',
              color: AppColors.gray,
              height: 1.3,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          Row(
            children: [
              Expanded(child: _buildTimeSelector(size, true)),
              SizedBox(width: size.width * 0.03),
              Expanded(child: _buildTimeSelector(size, false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSelector(Size size, bool isStartTime) {
    final time =
        isStartTime
            ? ServiceSelectionState().startTime
            : ServiceSelectionState().endTime;
    final label = isStartTime ? "Start Time" : "End Time";
    final icon = isStartTime ? Icons.access_time : Icons.access_time_filled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.01),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap:
                () =>
                    isStartTime
                        ? _selectStartTime(context)
                        : _selectEndTime(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(size.width * 0.035),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.gray.withOpacity(0.3),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
                color: AppColors.cream.withOpacity(0.3),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: AppColors.mediumGreen),
                  SizedBox(width: size.width * 0.02),
                  Expanded(
                    child: Text(
                      _formatTime(time),
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Outfit-Medium',
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.gray,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalInfoCard(Size size) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.info_outline_rounded,
              color: AppColors.mediumGreen,
              size: 16,
            ),
          ),
          SizedBox(width: size.width * 0.025),
          Expanded(
            child: Text(
              "Date range and time slots are only a request and are not guaranteed unless confirmed directly with the sitter.",
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Outfit',
                color: AppColors.gray,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecurringAppointmentCard(Size size) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      Icons.repeat_rounded,
                      color: AppColors.mediumGreen,
                      size: 18,
                    ),
                  ),
                  SizedBox(width: size.width * 0.025),
                  Text(
                    "Recurring Appointment",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-SemiBold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
              Switch(
                value: ServiceSelectionState().isRecurring,
                onChanged: (bool value) {
                  setState(() {
                    ServiceSelectionState().isRecurring = value;
                    if (!value) {
                      ServiceSelectionState().recurrencePattern = null;
                      ServiceSelectionState().endCondition = null;
                      ServiceSelectionState().selectedEndDate = null;
                      ServiceSelectionState().occurrenceCount = null;
                    }
                  });
                },
                activeColor: Colors.white,
                activeTrackColor: AppColors.mediumGreen,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: AppColors.gray.withOpacity(0.3),
              ),
            ],
          ),
          if (ServiceSelectionState().isRecurring) ...[
            SizedBox(height: size.height * 0.015),
            Text(
              "Set up recurring appointments with the same sitter for regular plant care.",
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit',
                color: AppColors.gray,
                height: 1.3,
              ),
            ),
            SizedBox(height: size.height * 0.02),
            _buildRecurrencePatternSection(size),
            if (ServiceSelectionState().recurrencePattern != null &&
                ServiceSelectionState().recurrencePattern!.isNotEmpty) ...[
              SizedBox(height: size.height * 0.02),
              _buildEndConditionSection(size),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildRecurrencePatternSection(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Recurrence Pattern",
          style: TextStyle(
            fontSize: 15,
            fontFamily: 'Outfit-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildPatternOption(size, 'Weekly')),
                SizedBox(width: size.width * 0.025),
                Expanded(child: _buildPatternOption(size, 'Twice a Week')),
              ],
            ),
            SizedBox(height: size.height * 0.012),
            Row(
              children: [
                Expanded(child: _buildPatternOption(size, 'Every Other Week')),
                SizedBox(width: size.width * 0.025),
                Expanded(child: _buildPatternOption(size, 'Monthly')),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPatternOption(Size size, String pattern) {
    final isSelected = ServiceSelectionState().recurrencePattern == pattern;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            ServiceSelectionState().recurrencePattern = pattern;
            ServiceSelectionState().endCondition = null;
            ServiceSelectionState().selectedEndDate = null;
            ServiceSelectionState().occurrenceCount = null;

            // Set smart defaults based on pattern
            _setSmartDefaults(pattern);
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            vertical: size.height * 0.015,
            horizontal: size.width * 0.025,
          ),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.mediumGreen
                    : AppColors.cream.withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  isSelected
                      ? AppColors.mediumGreen
                      : AppColors.gray.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: AppColors.mediumGreen.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSelected)
                Container(
                  margin: EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              Flexible(
                child: Text(
                  pattern,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily:
                        isSelected ? 'Outfit-SemiBold' : 'Outfit-Medium',
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDaySelectionSection(Size size) {
    final pattern = ServiceSelectionState().recurrencePattern;

    if (pattern == null || pattern.isEmpty) return SizedBox.shrink();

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
                  Icons.today_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Text(
                _getDaySelectionTitle(pattern),
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.015),
          Text(
            _getDaySelectionDescription(pattern),
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit',
              color: AppColors.gray,
              // height: 1.3,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          _buildDaySelectionContent(size, pattern),
        ],
      ),
    );
  }

  String _getDaySelectionTitle(String pattern) {
    switch (pattern) {
      case 'Weekly':
        return 'Select Day of Week';
      case 'Twice a Week':
        return 'Select Two Days';
      case 'Every Other Week':
        return 'Select Day of Week';
      case 'Monthly':
        return 'Monthly Schedule';
      default:
        return 'Day Selection';
    }
  }

  String _getDaySelectionDescription(String pattern) {
    switch (pattern) {
      case 'Weekly':
        return 'Choose which day of the week you want the appointment.';
      case 'Twice a Week':
        return 'Choose two days of the week for your appointments.';
      case 'Every Other Week':
        return 'Choose which day of the week for the bi-weekly appointment.';
      case 'Monthly':
        return 'Choose how you want the monthly appointment scheduled.';
      default:
        return 'Select your preferred days.';
    }
  }

  Widget _buildDaySelectionContent(Size size, String pattern) {
    switch (pattern) {
      case 'Weekly':
      case 'Every Other Week':
        return _buildWeeklyDaySelection(size);
      case 'Twice a Week':
        return _buildTwiceWeeklyDaySelection(size);
      case 'Monthly':
        return _buildMonthlyDaySelection(size);
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildWeeklyDaySelection(Size size) {
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final currentDay =
        ServiceSelectionState().selectedDate?.weekday ?? DateTime.now().weekday;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose your preferred day:',
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 3.5,
            crossAxisSpacing: size.width * 0.025,
            mainAxisSpacing: size.height * 0.012,
          ),
          itemCount: 7,
          itemBuilder: (context, index) {
            final dayIndex = index + 1;
            final isCurrentDay = dayIndex == currentDay;
            final isSelected = ServiceSelectionState().selectedWeeklyDays
                .contains(dayIndex);

            return _buildImprovedDayChip(
              size,
              days[index],
              dayIndex,
              isSelected,
              isCurrentDay,
            );
          },
        ),
      ],
    );
  }

  Widget _buildTwiceWeeklyDaySelection(Size size) {
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final selectedCount =
        ServiceSelectionState().selectedTwiceWeeklyDays.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Select 2 days for your appointments:',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
            Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:
                    selectedCount == 2
                        ? AppColors.mediumGreen
                        : AppColors.gray.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$selectedCount/2',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit-SemiBold',
                  color: selectedCount == 2 ? Colors.white : AppColors.gray,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: size.height * 0.015),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 3.5,
            crossAxisSpacing: size.width * 0.025,
            mainAxisSpacing: size.height * 0.012,
          ),
          itemCount: 7,
          itemBuilder: (context, index) {
            final dayIndex = index + 1;
            final isSelected = ServiceSelectionState().selectedTwiceWeeklyDays
                .contains(dayIndex);

            return _buildTwiceWeeklyImprovedChip(
              size,
              days[index],
              dayIndex,
              isSelected,
            );
          },
        ),
      ],
    );
  }

  Widget _buildMonthlyDaySelection(Size size) {
    final selectedDate = ServiceSelectionState().selectedDate ?? DateTime.now();
    final defaultDate = selectedDate.day;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Monthly Date Selection',
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.01),
        Text(
          'Choose which date of the month your appointment should repeat on.',
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Outfit',
            color: AppColors.gray,
            height: 1.3,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        _buildMonthlyDateSelector(size, defaultDate),
      ],
    );
  }

  Widget _buildImprovedDayChip(
    Size size,
    String day,
    int dayIndex,
    bool isSelected,
    bool isCurrentDay,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            ServiceSelectionState().selectedWeeklyDays = [dayIndex];
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          // height: size.height * 0.055, // Fixed height to prevent text clipping
          padding: EdgeInsets.symmetric(
            vertical: size.height * 0.012,
            horizontal: size.width * 0.02,
          ),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.mediumGreen
                    : AppColors.cream.withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  isSelected
                      ? AppColors.mediumGreen
                      : AppColors.gray.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: AppColors.mediumGreen.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSelected)
                Container(
                  margin: EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              Flexible(
                child: Text(
                  day,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily:
                        isSelected ? 'Outfit-SemiBold' : 'Outfit-Medium',
                    color: isSelected ? Colors.white : Colors.black87,
                    // height: 1.2, // Consistent line height
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isCurrentDay && !isSelected)
                Container(
                  margin: EdgeInsets.only(left: 4),
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 9,
                      fontFamily: 'Outfit-SemiBold',
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTwiceWeeklyImprovedChip(
    Size size,
    String day,
    int dayIndex,
    bool isSelected,
  ) {
    final selectedCount =
        ServiceSelectionState().selectedTwiceWeeklyDays.length;
    final canSelect = selectedCount < 2 || isSelected;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap:
            canSelect
                ? () {
                  setState(() {
                    if (isSelected) {
                      ServiceSelectionState().selectedTwiceWeeklyDays.remove(
                        dayIndex,
                      );
                    } else {
                      ServiceSelectionState().selectedTwiceWeeklyDays.add(
                        dayIndex,
                      );
                    }
                  });
                }
                : null,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          // height: size.height * 0.055, // Fixed height to prevent text clipping
          padding: EdgeInsets.symmetric(
            vertical: size.height * 0.012,
            horizontal: size.width * 0.02,
          ),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.mediumGreen
                    : canSelect
                    ? AppColors.cream.withOpacity(0.5)
                    : AppColors.gray.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  isSelected
                      ? AppColors.mediumGreen
                      : canSelect
                      ? AppColors.gray.withOpacity(0.3)
                      : AppColors.gray.withOpacity(0.2),
              width: isSelected ? 2 : 1,
            ),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: AppColors.mediumGreen.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSelected)
                Container(
                  margin: EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              Flexible(
                child: Text(
                  day,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily:
                        isSelected ? 'Outfit-SemiBold' : 'Outfit-Medium',
                    color:
                        isSelected
                            ? Colors.white
                            : canSelect
                            ? Colors.black87
                            : AppColors.gray,
                    // height: 1.2, // Consistent line height
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEndConditionSection(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "End Condition",
          style: TextStyle(
            fontSize: 15,
            fontFamily: 'Outfit-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.015),
        _buildEndConditionOption(size, 'Date', 'End by Date'),
        SizedBox(height: size.height * 0.01),
        if (ServiceSelectionState().endCondition == 'Date')
          _buildEndDateSelector(size),
        SizedBox(height: size.height * 0.01),
        _buildEndConditionOption(
          size,
          'Occurrences',
          'End after number of occurrences',
        ),
        if (ServiceSelectionState().endCondition == 'Occurrences') ...[
          SizedBox(height: size.height * 0.015),
          _buildOccurrenceInput(size),
        ],

        // Advanced Options Section
        SizedBox(height: size.height * 0.025),
        _buildAdvancedOptionsSection(size),
      ],
    );
  }

  Widget _buildEndConditionOption(Size size, String value, String title) {
    final isSelected = ServiceSelectionState().endCondition == value;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            ServiceSelectionState().endCondition = value;
            if (value == 'Date') {
              ServiceSelectionState().occurrenceCount = null;
            } else {
              ServiceSelectionState().selectedEndDate = null;
            }
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: size.height * 0.012,
            horizontal: size.width * 0.03,
          ),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.lightGreen.withOpacity(0.1)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:
                  isSelected
                      ? AppColors.mediumGreen
                      : AppColors.gray.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      isSelected ? AppColors.mediumGreen : Colors.transparent,
                  border: Border.all(
                    color:
                        isSelected
                            ? AppColors.mediumGreen
                            : AppColors.gray.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child:
                    isSelected
                        ? Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                    color: isSelected ? AppColors.darkGreen : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEndDateSelector(Size size) {
    return Padding(
      padding: EdgeInsets.only(left: size.width * 0.08),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            if (ServiceSelectionState().selectedDate == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Please select an appointment date first"),
                  backgroundColor: AppColors.coral,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
              return;
            }
            DateTime? firstDate;
            DateTime? lastDate;
            switch (ServiceSelectionState().recurrencePattern) {
              case 'Weekly':
                firstDate = ServiceSelectionState().selectedDate!.add(
                  const Duration(days: 7),
                );
                lastDate = ServiceSelectionState().selectedDate!.add(
                  const Duration(days: 365),
                );
                break;
              case 'Fortnightly':
                firstDate = ServiceSelectionState().selectedDate!.add(
                  const Duration(days: 14),
                );
                lastDate = ServiceSelectionState().selectedDate!.add(
                  const Duration(days: 730),
                );
                break;
              case 'Monthly':
                firstDate = DateTime(
                  ServiceSelectionState().selectedDate!.year,
                  ServiceSelectionState().selectedDate!.month + 1,
                  ServiceSelectionState().selectedDate!.day,
                );
                lastDate = DateTime(
                  ServiceSelectionState().selectedDate!.year + 3,
                  ServiceSelectionState().selectedDate!.month,
                  ServiceSelectionState().selectedDate!.day,
                );
                break;
              default:
                firstDate = ServiceSelectionState().selectedDate!.add(
                  const Duration(days: 1),
                );
                lastDate = DateTime(2100);
            }

            final picked = await showDatePicker(
              context: context,
              initialDate: ServiceSelectionState().selectedEndDate ?? firstDate,
              firstDate: firstDate,
              lastDate: lastDate,
              initialEntryMode: DatePickerEntryMode.calendarOnly,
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
                ServiceSelectionState().selectedEndDate = picked;
              });
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.all(size.width * 0.035),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.gray.withOpacity(0.3),
                width: 1,
              ),
              color: AppColors.cream.withOpacity(0.3),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppColors.mediumGreen,
                ),
                SizedBox(width: size.width * 0.025),
                Expanded(
                  child: Text(
                    ServiceSelectionState().selectedEndDate == null
                        ? 'Select End Date'
                        : 'End Date: ${DateFormat('MMM d, yyyy').format(ServiceSelectionState().selectedEndDate!)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-Medium',
                      color:
                          ServiceSelectionState().selectedEndDate == null
                              ? AppColors.gray
                              : Colors.black87,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.gray,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOccurrenceInput(Size size) {
    return Padding(
      padding: EdgeInsets.only(left: size.width * 0.08),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          keyboardType: TextInputType.number,
          controller: TextEditingController(
            text: ServiceSelectionState().occurrenceCount?.toString() ?? '',
          ),
          style: TextStyle(fontFamily: 'Outfit-Medium', color: Colors.black87),
          decoration: InputDecoration(
            hintText: 'Number of Occurrences',
            hintStyle: TextStyle(
              fontFamily: 'Outfit',
              color: AppColors.gray.withOpacity(0.7),
            ),
            filled: true,
            fillColor: AppColors.cream.withOpacity(0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.gray.withOpacity(0.3),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.mediumGreen, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.coral, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.coral, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: size.width * 0.04,
              vertical: size.height * 0.015,
            ),
            errorText: _validateOccurrences(),
            errorStyle: TextStyle(
              fontFamily: 'Outfit',
              color: AppColors.coral,
              fontSize: 12,
            ),
            prefixIcon: Container(
              margin: EdgeInsets.all(8),
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                Icons.repeat_rounded,
                color: AppColors.mediumGreen,
                size: 16,
              ),
            ),
          ),
          onChanged: (value) {
            setState(() {
              ServiceSelectionState().occurrenceCount = int.tryParse(value);
            });
          },
        ),
      ),
    );
  }

  String? _validateOccurrences() {
    if (ServiceSelectionState().endCondition == 'Occurrences') {
      if (ServiceSelectionState().occurrenceCount == null) {
        return 'Please enter number of occurrences';
      }
      if (ServiceSelectionState().occurrenceCount! <= 0) {
        return 'Number of occurrences must be greater than 0';
      }
      if (ServiceSelectionState().occurrenceCount! > 100) {
        return 'Maximum 100 occurrences allowed';
      }
    }
    return null;
  }

  void _show24HourValidationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(16),
          child: Container(
            constraints: BoxConstraints(maxWidth: 350),
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.coral.withOpacity(0.3),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.coral.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.schedule_rounded,
                    size: 40,
                    color: AppColors.coral,
                  ),
                ),
                SizedBox(height: 20),

                // Title
                Text(
                  '24-Hour Advance Notice Required',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12),

                // Message
                Text(
                  'Appointments must be scheduled at least 24 hours in advance to give your sitter adequate time to prepare.',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit',
                    color: AppColors.gray,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),

                // Current selection info
                if (ServiceSelectionState().selectedDate != null) ...[
                  Container(
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.coral.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Current Selection:',
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Outfit-SemiBold',
                            color: AppColors.gray,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${DateFormat('MMM d, yyyy').format(ServiceSelectionState().selectedDate!)} at ${_formatTime(ServiceSelectionState().startTime)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.coral,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: 20),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.gray.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.gray.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'OK',
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit-SemiBold',
                                color: AppColors.gray,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            _selectDate(context);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.mediumGreen,
                                  AppColors.lightGreen,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.mediumGreen.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              'Choose Date',
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit-SemiBold',
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
