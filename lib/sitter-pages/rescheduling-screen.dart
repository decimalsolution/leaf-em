import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-payment-method.dart';
import 'package:leaf_em/services/unavailability_service.dart';
import 'package:leaf_em/utils/app_config.dart';
import 'package:leaf_em/widgets/custom_calendar.dart';

class ReschedulingScreen extends StatefulWidget {
  final String appointmentId;
  final String appointmentDate;
  final String appointmentStartTime;
  final String appointmentEndTime;
  final String sitterId;

  const ReschedulingScreen({
    super.key,
    required this.appointmentId,
    required this.appointmentDate,
    required this.appointmentStartTime,
    required this.appointmentEndTime,
    required this.sitterId,
  });

  @override
  _ReschedulingScreenState createState() => _ReschedulingScreenState();
}

class _ReschedulingScreenState extends State<ReschedulingScreen>
    with TickerProviderStateMixin {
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

  // Sitter availability state
  bool _isCheckingAvailability = false;
  bool _isSitterAvailable = true;

  // Payment card information
  dynamic _selectedCard;
  double? _paymentAmount;

  // Animation controllers for enhanced UX
  late AnimationController _errorAnimationController;
  late AnimationController _successAnimationController;
  late Animation<double> _errorAnimation;
  late Animation<double> _successAnimation;

  // Rescheduling charges
  double? _reschedulingCharges;
  bool _isLoadingCharges = false;
  String? _chargesError;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeDateTime();
    _fetchReschedulingCharges();
    _refreshAppConfig();
  }

  Future<void> _refreshAppConfig() async {
    try {
      await AppConfig().refresh();
      if (mounted) {
        setState(() {
          // Trigger rebuild to reflect latest config values
        });
      }
    } catch (e) {
      print('Error refreshing app config: $e');
    }
  }

  void _setupAnimations() {
    _errorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _successAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _errorAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _errorAnimationController,
        curve: Curves.elasticOut,
      ),
    );
    _successAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _successAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _errorAnimationController.dispose();
    _successAnimationController.dispose();
    super.dispose();
  }

  void _initializeDateTime() {
    try {
      // Parse the initial appointment date
      _selectedDate = _parseDateString(widget.appointmentDate);
      _originalDate = _selectedDate;
      _hasSelectedDate = true;
      _updateDateText();

      // Parse the time range (e.g., "12:00 am - 11:00 pm")
      final startTime = widget.appointmentStartTime;
      final endTime = widget.appointmentEndTime;

      _startTime = _parseTimeString(startTime);
      _endTime = _parseTimeString(endTime);
      _originalStartTime = _startTime;
      _originalEndTime = _endTime;
    } catch (e) {
      setState(() {
        _errorMessage = 'Error parsing appointment data: ${e.toString()}';
      });
      _errorAnimationController.forward();
      // Set default values as fallback
      _selectedDate = DateTime.now();
      _startTime = TimeOfDay.now();
      _endTime = TimeOfDay(
        hour:
            ((TimeOfDay.now().hour + 1) > 23 ? 23 : (TimeOfDay.now().hour + 1)),
        minute: TimeOfDay.now().minute,
      );
    }
  }

  void _updateDateText() {
    if (!_hasSelectedDate) {
      setState(() {
        _dateText = 'Select a date';
        _isSitterAvailable = true;
      });
      return;
    }

    final DateFormat formatter = DateFormat('MMM d, yyyy');
    setState(() {
      _dateText = formatter.format(_selectedDate ?? DateTime.now());
    });
  }

  DateTime _parseDateString(String dateString) {
    // First try parsing as ISO 8601 datetime string
    if (dateString.contains('T') ||
        dateString.contains('Z') ||
        dateString.contains('-')) {
      try {
        return DateTime.parse(dateString);
      } catch (e) {
        print('Failed to parse as ISO datetime: $e');
        // Fall through to try other formats
      }
    }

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
      print('timeString: $timeString');

      // Check if it's an ISO 8601 datetime string
      if (timeString.contains('T') ||
          timeString.contains('Z') ||
          timeString.contains('-')) {
        try {
          final dateTime = DateTime.parse(timeString);
          // Convert to local time to handle timezone offset properly
          final localDateTime = dateTime.toLocal();
          int hour = localDateTime.hour;
          int minute = localDateTime.minute;
          // Clamp hour and minute to valid TimeOfDay ranges
          if (hour < 0) hour = 0;
          if (hour > 23) hour = 23;
          if (minute < 0) minute = 0;
          if (minute > 59) minute = 59;
          print('ISO parsed (local time) - hour: $hour, minute: $minute');
          return TimeOfDay(hour: hour, minute: minute);
        } catch (e) {
          print('Failed to parse as ISO datetime: $e');
          // Fall through to try other formats
        }
      }

      // Try parsing as regular time format (h:mm a)
      final format = DateFormat('h:mm a');
      final cleaned = timeString.trim().replaceAll('.', '').toUpperCase();
      final dateTime = format.parse(cleaned);
      int hour = dateTime.hour;
      int minute = dateTime.minute;
      // Clamp hour and minute to valid TimeOfDay ranges
      if (hour < 0) hour = 0;
      if (hour > 23) hour = 23;
      if (minute < 0) minute = 0;
      if (minute > 59) minute = 59;
      print('Regular format parsed - hour: $hour, minute: $minute');
      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      throw FormatException('Unable to parse time: $timeString');
    }
  }

  void _validateDate() {
    if (_selectedDate == null) {
      setState(() {
        _dateError = 'Please select a date';
      });
      _errorAnimationController.forward().then((_) {
        _errorAnimationController.reverse();
      });
      return;
    }

    // Allow same date if time is different
    // Only check for exact same date + time combination
    if (_originalDate != null &&
        _selectedDate!.year == _originalDate!.year &&
        _selectedDate!.month == _originalDate!.month &&
        _selectedDate!.day == _originalDate!.day &&
        _startTime != null &&
        _endTime != null &&
        _originalStartTime != null &&
        _originalEndTime != null &&
        _startTime!.hour == _originalStartTime!.hour &&
        _startTime!.minute == _originalStartTime!.minute &&
        _endTime!.hour == _originalEndTime!.hour &&
        _endTime!.minute == _originalEndTime!.minute) {
      setState(() {
        _dateError = 'Please select a different date or time';
      });
      _errorAnimationController.forward().then((_) {
        _errorAnimationController.reverse();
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
      _errorAnimationController.forward().then((_) {
        _errorAnimationController.reverse();
      });
      return;
    }

    setState(() {
      _startTimeError = null;
    });

    // Revalidate date to check complete date+time combination
    _validateDate();
  }

  void _validateEndTime() {
    if (_endTime == null) {
      setState(() {
        _endTimeError = 'Please select an end time';
      });
      _errorAnimationController.forward().then((_) {
        _errorAnimationController.reverse();
      });
      return;
    }

    if (_startTime != null && !_isEndTimeValid(_endTime!)) {
      setState(() {
        _endTimeError = 'End time must be after start time';
      });
      _errorAnimationController.forward().then((_) {
        _errorAnimationController.reverse();
      });
      return;
    }

    setState(() {
      _endTimeError = null;
    });

    // Revalidate date to check complete date+time combination
    _validateDate();
  }

  bool _validateAllFields() {
    _validateDate();
    _validateStartTime();
    _validateEndTime();

    return _dateError == null &&
        _startTimeError == null &&
        _endTimeError == null;
  }

  bool _isAtLeast12HoursAhead(DateTime selectedDate, TimeOfDay startTime) {
    final now = DateTime.now();
    final selectedDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      startTime.hour,
      startTime.minute,
    );
    return selectedDateTime.isAfter(now.add(Duration(hours: 12)));
  }

  Future<void> _checkSitterAvailability(DateTime date) async {
    setState(() {
      _isCheckingAvailability = true;
    });
    try {
      final result = await UnavailabilityService().checkSitterAvailability(
        sitterId: widget.sitterId,
        date: date,
      );
      setState(() {
        _isCheckingAvailability = false;
        _isSitterAvailable =
            result['success'] == true &&
            (result['data']?['available'] ?? false);
      });
      if (!_isSitterAvailable) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'The sitter is not available on the selected date. Please choose a different date.',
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
    } catch (e) {
      setState(() {
        _isCheckingAvailability = false;
        _isSitterAvailable = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error checking availability. Please reselect the date to verify.',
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
                Flexible(
                  child: CustomCalendar(
                    selectedDate: _selectedDate,
                    originalAppointmentDate: _originalDate,
                    sitterId: widget.sitterId,
                    checkAvailability: (DateTime date) async {
                      return await UnavailabilityService()
                          .checkSitterAvailability(
                            sitterId: widget.sitterId,
                            date: date,
                          );
                    },
                    onDateSelected: (DateTime selectedDate) async {
                      Navigator.of(context).pop();
                      setState(() {
                        _selectedDate = selectedDate;
                        _hasSelectedDate = true;
                        _updateDateText();
                      });
                      await _checkSitterAvailability(selectedDate);
                      _validateDate();
                      if (_dateError == null && _isSitterAvailable) {
                        _successAnimationController.forward().then((_) {
                          _successAnimationController.reverse();
                        });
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
      initialTime: _startTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.lightGreen,
              onPrimary: Colors.white,
              surface: AppColors.cream,
              onSurface: AppColors.darkGray,
              secondary: AppColors.lightGreen,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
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
          int nextHour = picked.hour + 1;
          if (nextHour > 23) nextHour = 23;
          _endTime = TimeOfDay(hour: nextHour, minute: picked.minute);
          _validateEndTime();
        }
      });

      // Provide visual feedback for successful selection
      if (_startTimeError == null) {
        _successAnimationController.forward().then((_) {
          _successAnimationController.reverse();
        });
      }
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          _endTime ??
          TimeOfDay(
            hour:
                ((_startTime?.hour ?? 0) + 1) > 23
                    ? 23
                    : ((_startTime?.hour ?? 0) + 1),
            minute: _startTime?.minute ?? 0,
          ),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.lightGreen,
              onPrimary: Colors.white,
              surface: AppColors.cream,
              onSurface: AppColors.darkGray,
              secondary: AppColors.lightGreen,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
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

      // Provide visual feedback for successful selection
      if (_endTimeError == null) {
        _successAnimationController.forward().then((_) {
          _successAnimationController.reverse();
        });
      }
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

  String _toIso8601WithOffset(DateTime dateTime) {
    final offset = dateTime.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return '${dateTime.toIso8601String()}$sign$hours:$minutes';
  }

  // Helper methods for user-specific content
  String get _appBarTitle {
    return 'Reschedule Appointment';
  }

  String get _headerTitle {
    return BlocProvider.of<UserTypeBloc>(context).state.isPlantSitter
        ? 'When are you available?'
        : 'When do you need a sitter?';
  }

  String get _headerDescription {
    return BlocProvider.of<UserTypeBloc>(context).state.isPlantSitter
        ? 'Select your preferred date and time window when you\'ll be available for the rescheduled appointment.'
        : 'Select your preferred date and time window for the rescheduled appointment.';
  }

  String get _timeWindowTitle {
    return BlocProvider.of<UserTypeBloc>(context).state.isPlantSitter
        ? 'Available Time Window'
        : 'Preferred Time Window';
  }

  String get _timeWindowDescription {
    return BlocProvider.of<UserTypeBloc>(context).state.isPlantSitter
        ? 'Select the time window when you\'ll be available to provide sitting services. You can select the entire day if you\'re flexible.'
        : 'Select your preferred window when you\'d like your sitter to arrive. If you don\'t have a preference, just select the entire day.';
  }

  String get _buttonText {
    if (_selectedCard != null) {
      return 'Confirm & Reschedule';
    }
    return 'Reschedule Appointment';
  }

  String get _loadingText {
    return 'Rescheduling...';
  }

  IconData get _headerIcon {
    return BlocProvider.of<UserTypeBloc>(context).state.isPlantSitter
        ? Icons.event_available
        : Icons.schedule;
  }

  Future<void> _handleReschedule() async {
    if (!_validateAllFields()) {
      return;
    }

    // Add 12-hour ahead validation
    if (_selectedDate != null && _startTime != null) {
      if (!_isAtLeast12HoursAhead(_selectedDate!, _startTime!)) {
        setState(() {
          _errorMessage =
              'Rescheduled appointment must be at least 12 hours ahead of the current time.';
        });
        _errorAnimationController.forward().then((_) {
          _errorAnimationController.reverse();
        });
        return;
      }
    }

    // Check if rescheduling is within 48 hours of the original start time
    if (_originalDate != null && _originalStartTime != null) {
      final originalStartDateTime = DateTime(
        _originalDate!.year,
        _originalDate!.month,
        _originalDate!.day,
        _originalStartTime!.hour,
        _originalStartTime!.minute,
      );
      final now = DateTime.now();
      final isWithinTheGivenTime =
          originalStartDateTime.difference(now).inHours <=
          AppConfig().appointmentReschedulePeriod;

      print("Difference: ${originalStartDateTime.difference(now).inHours}");
      print(
        "AppConfig().appointmentReschedulePeriod: ${AppConfig().appointmentReschedulePeriod}",
      );

      final isPlantSitter =
          BlocProvider.of<UserTypeBloc>(context).state.isPlantSitter;

      print('isPlantSitter: $isPlantSitter');

      // Only require payment selection for parents, not sitters
      if (isWithinTheGivenTime && !isPlantSitter) {
        final totalAmount = _reschedulingCharges ?? 0.0; // Example: $10 fee
        final paymentResult = await Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => SelectPaymentMethod(
                  appointmentId: widget.appointmentId,
                  totalAmount: totalAmount,
                  isRescheduling: true,
                ),
          ),
        );
        // If no card was selected, do not proceed
        if (paymentResult == null || paymentResult['selectedCard'] == null) {
          setState(() {
            _isLoading = false;
            _errorMessage =
                "Payment method required to reschedule within ${AppConfig().appointmentReschedulePeriod} hours.";
          });
          _errorAnimationController.forward().then((_) {
            _errorAnimationController.reverse();
          });
          return;
        }

        // Store the selected card data
        setState(() {
          _selectedCard = paymentResult['selectedCard'];
          _paymentAmount = paymentResult['amount'];
        });
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Proceed with rescheduling after successful payment (if required)
      // Compose ISO8601 start and end datetime strings
      final startDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _startTime!.hour,
        _startTime!.minute,
      );
      final endDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _endTime!.hour,
        _endTime!.minute,
      );
      final body = {
        'start_date': _toIso8601WithOffset(startDateTime),
        'end_date': _toIso8601WithOffset(endDateTime),
        if (_selectedCard != null) 'card_id': _selectedCard?.id,
        if (_paymentAmount != null) 'amount': _paymentAmount,
        if (_paymentAmount != null) 'currency': 'usd',
      };
      final service = AppointmentService();
      final isPlantSitter =
          BlocProvider.of<UserTypeBloc>(context).state.isPlantSitter;
      final userTypeString = isPlantSitter ? 'sitter' : 'parent';
      final result = await service.rescheduleAppointment(
        widget.appointmentId,
        body: body,
        userType: userTypeString,
      );
      if (result['success'] == true) {
        if (mounted) {
          _successAnimationController.forward();
          await Future.delayed(const Duration(milliseconds: 300));
          Navigator.of(context).pop({
            'date': DateFormat('MM/dd/yyyy').format(_selectedDate!),
            'time': '${_formatTime(_startTime!)} - ${_formatTime(_endTime!)}',
          });
        }
      } else {
        setState(() {
          _errorMessage =
              result['message'] ??
              'Failed to reschedule appointment. Please try again.';
        });
        _errorAnimationController.forward().then((_) {
          _errorAnimationController.reverse();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to reschedule appointment. Please try again.';
        });
        _errorAnimationController.forward().then((_) {
          _errorAnimationController.reverse();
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

  Future<void> _fetchReschedulingCharges() async {
    setState(() {
      _isLoadingCharges = true;
      _chargesError = null;
    });

    try {
      final service = AppointmentService();
      final result = await service.fetchReschedulingCharges(
        widget.appointmentId,
      );

      if (result['success'] == true) {
        print(result);
        setState(() {
          _reschedulingCharges =
              (result['data']['charges'] as num?)?.toDouble() ?? 0.0;
          _isLoadingCharges = false;
        });
      } else {
        setState(() {
          _chargesError =
              result['message'] ?? 'Failed to fetch rescheduling charges';
          _isLoadingCharges = false;
        });
      }
    } catch (e) {
      setState(() {
        _chargesError = 'Error fetching rescheduling charges: ${e.toString()}';
        _isLoadingCharges = false;
      });
    }
  }

  Widget _buildAnimatedContainer({
    required Widget child,
    bool hasError = false,
    bool hasSuccess = false,
  }) {
    return AnimatedBuilder(
      animation: _errorAnimationController,
      builder: (context, _) {
        return Transform.scale(
          scale: hasError ? 1 + (_errorAnimation.value * 0.02) : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow:
                  hasError
                      ? [
                        BoxShadow(
                          color: AppColors.coral.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                      : hasSuccess
                      ? [
                        BoxShadow(
                          color: AppColors.lightGreen.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                      : null,
            ),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return BlocBuilder<UserTypeBloc, UserTypeState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.cream,
          appBar: AppBar(
            backgroundColor: AppColors.darkGreen,
            elevation: 0,
            title: Text(
              _appBarTitle,
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Unbounded-Bold',
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            centerTitle: true,
            leading: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.cream,
                    AppColors.neutralBeige.withOpacity(0.3),
                  ],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: screenHeight * 0.03),

                      // Header section with improved styling
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.05),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white,
                              AppColors.cream.withOpacity(0.5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGreen.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                          border: Border.all(
                            color: AppColors.lightGreen.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.lightGreen,
                                        AppColors.mediumGreen,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.lightGreen.withOpacity(
                                          0.3,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _headerIcon,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                SizedBox(width: screenWidth * 0.03),
                                Expanded(
                                  child: Text(
                                    _headerTitle,
                                    style: TextStyle(
                                      color: AppColors.darkGreen,
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Bold',
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            Text(
                              _headerDescription,
                              style: TextStyle(
                                color: AppColors.darkGray,
                                fontSize: 14,
                                fontFamily: 'Outfit-Regular',
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.03),

                      // Fee information section
                      if (_isLoadingCharges)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          margin: EdgeInsets.only(bottom: screenHeight * 0.03),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.blue[700]!,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "Loading rescheduling charges...",
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 14,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (_chargesError != null)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          margin: EdgeInsets.only(bottom: screenHeight * 0.03),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red[700],
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Error loading charges",
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Bold',
                                        fontSize: 14,
                                        color: Colors.red[700],
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      _chargesError!,
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Regular',
                                        fontSize: 12,
                                        color: Colors.red[600],
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: _fetchReschedulingCharges,
                                icon: Icon(
                                  Icons.refresh,
                                  color: Colors.red[700],
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (_reschedulingCharges != null &&
                          _reschedulingCharges! > 0)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          margin: EdgeInsets.only(bottom: screenHeight * 0.03),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.warning_amber_outlined,
                                color: Colors.orange[700],
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Platform fee applies",
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Bold',
                                        fontSize: 14,
                                        color: Colors.orange[700],
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    RichText(
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontFamily: 'Outfit-Regular',
                                          fontSize: 12,
                                          color: Colors.orange[600],
                                          height: 1.4,
                                        ),
                                        children: [
                                          TextSpan(
                                            text:
                                                "Rescheduling within ${AppConfig().appointmentReschedulePeriod} hours will incur a platform fee of ",
                                          ),
                                          TextSpan(
                                            text:
                                                "\$${_reschedulingCharges!.toStringAsFixed(2)}",
                                            style: TextStyle(
                                              fontFamily: 'Outfit-Bold',
                                              fontWeight: FontWeight.w700,
                                              color: Colors.orange[700],
                                              fontSize: 13,
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                                " (${AppConfig().appointmentRescheduleCharges}% of the service charges).",
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Selected payment card section
                      if (_selectedCard != null)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          margin: EdgeInsets.only(bottom: screenHeight * 0.03),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.credit_card,
                                color: Colors.green[700],
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Payment Method Selected",
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Bold',
                                        fontSize: 14,
                                        color: Colors.green[700],
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "${_selectedCard.maskedCardNumber} - ${_selectedCard.cardHolderName}",
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Medium',
                                        fontSize: 13,
                                        color: Colors.green[600],
                                      ),
                                    ),
                                    if (_paymentAmount != null) ...[
                                      SizedBox(height: 4),
                                      Text(
                                        "Amount: \$${_paymentAmount!.toStringAsFixed(2)}",
                                        style: TextStyle(
                                          fontFamily: 'Outfit-Bold',
                                          fontSize: 13,
                                          color: Colors.green[700],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedCard = null;
                                    _paymentAmount = null;
                                  });
                                },
                                icon: Icon(
                                  Icons.close,
                                  color: Colors.green[700],
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Date selection section
                      Text(
                        "Appointment Date",
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 16,
                          fontFamily: 'Outfit-SemiBold',
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      _buildAnimatedContainer(
                        hasError: _dateError != null,
                        hasSuccess: _hasSelectedDate && _dateError == null,
                        child: InkWell(
                          onTap: () => _selectDate(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white,
                              border: Border.all(
                                color:
                                    _dateError != null
                                        ? AppColors.coral
                                        : _hasSelectedDate && _dateError == null
                                        ? AppColors.lightGreen
                                        : AppColors.darkGreen.withOpacity(0.5),
                                width: _dateError != null ? 2 : 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      _dateError != null
                                          ? AppColors.coral.withOpacity(0.1)
                                          : _hasSelectedDate &&
                                              _dateError == null
                                          ? AppColors.lightGreen.withOpacity(
                                            0.1,
                                          )
                                          : Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.05,
                                vertical: screenHeight * 0.018,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _dateText,
                                      style: TextStyle(
                                        fontSize: 17,
                                        color:
                                            _hasSelectedDate
                                                ? AppColors.darkGreen
                                                : AppColors.gray,
                                        fontFamily:
                                            _hasSelectedDate
                                                ? 'Outfit-SemiBold'
                                                : 'Outfit-Medium',
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: (_dateError != null
                                              ? AppColors.coral
                                              : _hasSelectedDate &&
                                                  _dateError == null
                                              ? AppColors.lightGreen
                                              : AppColors.darkGreen)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Icon(
                                      Icons.calendar_today_outlined,
                                      size: 18,
                                      color:
                                          _dateError != null
                                              ? AppColors.coral
                                              : _hasSelectedDate &&
                                                  _dateError == null
                                              ? AppColors.lightGreen
                                              : AppColors.darkGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Sitter availability feedback
                      if (_hasSelectedDate && !_isCheckingAvailability)
                        Padding(
                          padding: EdgeInsets.only(
                            left: screenWidth * 0.02,
                            top: screenHeight * 0.005,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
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
                      if (_isCheckingAvailability)
                        Padding(
                          padding: EdgeInsets.only(
                            left: screenWidth * 0.02,
                            top: screenHeight * 0.005,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.mediumGreen,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Checking availability...',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_dateError != null)
                        AnimatedBuilder(
                          animation: _errorAnimation,
                          builder: (context, child) {
                            return Padding(
                              padding: EdgeInsets.only(
                                left: screenWidth * 0.02,
                                top: screenHeight * 0.005,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    size: 16,
                                    color: AppColors.coral,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    _dateError!,
                                    style: TextStyle(
                                      color: AppColors.coral,
                                      fontSize: 13,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                      SizedBox(height: screenHeight * 0.03),

                      // Time window section
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.05),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.lightGreen.withOpacity(0.08),
                              AppColors.mediumGreen.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.lightGreen.withOpacity(0.4),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.lightGreen.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppColors.darkGreen,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _timeWindowTitle,
                                    style: TextStyle(
                                      color: AppColors.darkGreen,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-SemiBold',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              _timeWindowDescription,
                              style: TextStyle(
                                color: AppColors.darkGray,
                                fontSize: 14,
                                fontFamily: 'Outfit-Regular',
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.02),

                      // Time selection row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Start Time",
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-SemiBold',
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                _buildAnimatedContainer(
                                  hasError: _startTimeError != null,
                                  hasSuccess:
                                      _startTime != null &&
                                      _startTimeError == null,
                                  child: GestureDetector(
                                    onTap: () => _selectStartTime(context),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: screenWidth * 0.04,
                                        vertical: screenHeight * 0.018,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(
                                          color:
                                              _startTimeError != null
                                                  ? AppColors.coral
                                                  : _startTime != null &&
                                                      _startTimeError == null
                                                  ? AppColors.mediumGreen
                                                  : AppColors.darkGreen
                                                      .withOpacity(0.5),
                                          width:
                                              _startTimeError != null ? 2 : 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                _startTimeError != null
                                                    ? AppColors.coral
                                                        .withOpacity(0.1)
                                                    : _startTime != null &&
                                                        _startTimeError == null
                                                    ? AppColors.mediumGreen
                                                        .withOpacity(0.1)
                                                    : Colors.black.withOpacity(
                                                      0.05,
                                                    ),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _startTime != null
                                                ? _formatTime(_startTime!)
                                                : 'Select Time',
                                            style: TextStyle(
                                              color:
                                                  _startTime != null
                                                      ? AppColors.darkGray
                                                      : AppColors.gray,
                                              fontSize: 16,
                                              fontFamily: 'Outfit-Regular',
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Icon(
                                            Icons.access_time,
                                            color:
                                                _startTimeError != null
                                                    ? AppColors.coral
                                                    : _startTime != null &&
                                                        _startTimeError == null
                                                    ? AppColors.lightGreen
                                                    : AppColors.darkGray,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                if (_startTimeError != null)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      top: screenHeight * 0.005,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          size: 14,
                                          color: AppColors.coral,
                                        ),
                                        SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            _startTimeError!,
                                            style: TextStyle(
                                              color: AppColors.coral,
                                              fontSize: 12,
                                              fontFamily: 'Outfit-Medium',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.04),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "End Time",
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-SemiBold',
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                _buildAnimatedContainer(
                                  hasError: _endTimeError != null,
                                  hasSuccess:
                                      _endTime != null && _endTimeError == null,
                                  child: GestureDetector(
                                    onTap: () => _selectEndTime(context),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: screenWidth * 0.04,
                                        vertical: screenHeight * 0.018,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(
                                          color:
                                              _endTimeError != null
                                                  ? AppColors.coral
                                                  : _endTime != null &&
                                                      _endTimeError == null
                                                  ? AppColors.sage
                                                  : AppColors.darkGreen
                                                      .withOpacity(0.5),
                                          width:
                                              _endTimeError != null ? 2 : 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                _endTimeError != null
                                                    ? AppColors.coral
                                                        .withOpacity(0.1)
                                                    : _endTime != null &&
                                                        _endTimeError == null
                                                    ? AppColors.sage
                                                        .withOpacity(0.1)
                                                    : Colors.black.withOpacity(
                                                      0.05,
                                                    ),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _endTime != null
                                                ? _formatTime(_endTime!)
                                                : 'Select Time',
                                            style: TextStyle(
                                              color:
                                                  _endTime != null
                                                      ? AppColors.darkGray
                                                      : AppColors.gray,
                                              fontSize: 16,
                                              fontFamily: 'Outfit-Regular',
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Icon(
                                            Icons.access_time,
                                            color:
                                                _endTimeError != null
                                                    ? AppColors.coral
                                                    : _endTime != null &&
                                                        _endTimeError == null
                                                    ? AppColors.lightGreen
                                                    : AppColors.darkGray,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                if (_endTimeError != null)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      top: screenHeight * 0.005,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          size: 14,
                                          color: AppColors.coral,
                                        ),
                                        SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            _endTimeError!,
                                            style: TextStyle(
                                              color: AppColors.coral,
                                              fontSize: 12,
                                              fontFamily: 'Outfit-Medium',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: screenHeight * 0.025),
                      // Reschedule note
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenHeight * 0.02,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.neutralBeige.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.gray.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.darkGray,
                              size: 16,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                BlocProvider.of<UserTypeBloc>(
                                      context,
                                    ).state.isPlantSitter
                                    ? 'This reschedule request will be sent to the parent. The appointment will only be rescheduled upon their acceptance.'
                                    : 'This reschedule request will be sent to the sitter. The appointment will only be rescheduled upon their acceptance.',
                                style: TextStyle(
                                  color: AppColors.darkGray,
                                  fontSize: 13,
                                  fontFamily: 'Outfit-Medium',
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Disclaimer section

                      // Error message display
                      if (_errorMessage != null) ...[
                        SizedBox(height: screenHeight * 0.03),
                        AnimatedBuilder(
                          animation: _errorAnimation,
                          builder: (context, child) {
                            return Container(
                              margin: EdgeInsets.only(top: screenHeight * 0.02),
                              padding: EdgeInsets.all(screenWidth * 0.04),
                              decoration: BoxDecoration(
                                color: AppColors.coral.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.coral.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: AppColors.coral,
                                    size: 20,
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: TextStyle(
                                        color: AppColors.coral,
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Medium',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],

                      SizedBox(height: screenHeight * 0.04),

                      // Enhanced CTA button
                      AnimatedBuilder(
                        animation: _successAnimation,
                        builder: (context, child) {
                          return Container(
                            width: double.infinity,
                            height: 58,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient:
                                  _isLoading
                                      ? null
                                      : LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          AppColors.primaryButton,
                                          AppColors.primaryButton.withOpacity(
                                            0.85,
                                          ),
                                        ],
                                      ),
                              boxShadow:
                                  _isLoading
                                      ? []
                                      : [
                                        BoxShadow(
                                          color: AppColors.primaryButton
                                              .withOpacity(0.2),
                                          blurRadius: 10,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                            ),
                            child: ElevatedButton(
                              onPressed:
                                  _isLoading || !_isSitterAvailable
                                      ? null
                                      : _handleReschedule,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    _isLoading
                                        ? AppColors.gray.withOpacity(0.6)
                                        : Colors.transparent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child:
                                  _isLoading
                                      ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Colors.white,
                                                  ),
                                            ),
                                          ),
                                          SizedBox(width: 14),
                                          Text(
                                            _loadingText,
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontFamily: 'Outfit-Bold',
                                              color: Colors.white,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      )
                                      : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(
                                                0.2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Icon(
                                              _headerIcon,
                                              size: 18,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            _buttonText,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontFamily: 'Outfit-Bold',
                                              color: Colors.white,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                        ],
                                      ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: screenHeight * 0.03),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
