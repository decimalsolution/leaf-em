import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/summary.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/appointment_header.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class AppointmentDateTime extends StatefulWidget {
  const AppointmentDateTime({super.key});

  @override
  _AppointmentDateTimeState createState() => _AppointmentDateTimeState();
}

class _AppointmentDateTimeState extends State<AppointmentDateTime>
    with TickerProviderStateMixin {
  bool _hasSelectedDate = false;
  String _dateText = 'Select a date';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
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

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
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
      _dateText = formatter.format(
        ServiceSelectionState().selectedDate ?? DateTime.now(),
      );
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: ServiceSelectionState().selectedDate ?? DateTime.now(),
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
      if (ServiceSelectionState().originalAppointmentDate != null) {
        // Compare the picked date with the original appointment date
        final originalDate = ServiceSelectionState().originalAppointmentDate!;
        if (picked.year == originalDate.year &&
            picked.month == originalDate.month &&
            picked.day == originalDate.day) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Cannot reschedule to the same date. Please select a different date.",
              ),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
          return;
        }
      }

      setState(() {
        ServiceSelectionState().selectedDate = picked;
        _hasSelectedDate = true;
        _updateDateText();
      });
    }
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
    // 12-hour gap validation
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

    if (selectedDateTime.difference(now).inMinutes < 12 * 60) {
      return 'Appointment must be at least 12 hours from now.';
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
                padding: EdgeInsets.all(size.width * 0.03),
                child: AppointmentHeader(
                  title: 'DATE AND TIME',
                  currentStep: 5,
                  totalSteps: 6,
                  screenHeight: size.height,
                  icon: Icons.calendar_today_rounded,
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
                    text: 'CONTINUE',
                    onPressed: () {
                      final error = _validateAppointment();
                      if (error != null) {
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
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const Summary(),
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
            "Appointment Date",
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: size.height * 0.015),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _selectDate(context),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        _hasSelectedDate
                            ? AppColors.mediumGreen
                            : AppColors.gray.withOpacity(0.3),
                    width: _hasSelectedDate ? 2 : 1,
                  ),
                  color:
                      _hasSelectedDate
                          ? AppColors.lightGreen.withOpacity(0.05)
                          : AppColors.cream.withOpacity(0.3),
                ),
                child: Padding(
                  padding: EdgeInsets.all(size.width * 0.04),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                              _hasSelectedDate
                                  ? AppColors.mediumGreen.withOpacity(0.1)
                                  : AppColors.gray.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.calendar_today_outlined,
                          size: 20,
                          color:
                              _hasSelectedDate
                                  ? AppColors.mediumGreen
                                  : AppColors.gray,
                        ),
                      ),
                      SizedBox(width: size.width * 0.03),
                      Expanded(
                        child: Text(
                          _dateText,
                          style: TextStyle(
                            fontSize: 16,
                            color:
                                _hasSelectedDate
                                    ? AppColors.darkGreen
                                    : AppColors.gray,
                            fontFamily:
                                _hasSelectedDate ? 'Outfit-Medium' : 'Outfit',
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: AppColors.gray,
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
        Row(
          children: [
            _buildPatternOption(size, 'Weekly'),
            SizedBox(width: size.width * 0.02),
            _buildPatternOption(size, 'Fortnightly'),
            SizedBox(width: size.width * 0.02),
            _buildPatternOption(size, 'Monthly'),
          ],
        ),
      ],
    );
  }

  Widget _buildPatternOption(Size size, String pattern) {
    final isSelected = ServiceSelectionState().recurrencePattern == pattern;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              ServiceSelectionState().recurrencePattern = pattern;
              ServiceSelectionState().endCondition = null;
              ServiceSelectionState().selectedEndDate = null;
              ServiceSelectionState().occurrenceCount = null;
            });
          },
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              vertical: size.height * 0.012,
              horizontal: size.width * 0.02,
            ),
            decoration: BoxDecoration(
              color:
                  isSelected
                      ? AppColors.mediumGreen
                      : AppColors.cream.withOpacity(0.5),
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected)
                  Container(
                    margin: EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                Flexible(
                  child: Text(
                    pattern,
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Outfit-Medium',
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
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
}
