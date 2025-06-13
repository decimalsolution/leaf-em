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

  @override
  void initState() {
    super.initState();
    _initializeDateTime();
  }

  void _initializeDateTime() {
    try {
      // Parse the initial appointment date
      _selectedDate = _parseDateString(widget.appointmentDate);

      // Parse the time range (e.g., "12:00 PM - 11:00 PM")
      final timeRange = widget.appointmentTime;
      final times = timeRange.split(' - ');

      if (times.length == 2) {
        _startTime = _parseTimeString(times[0].trim());
        _endTime = _parseTimeString(times[1].trim());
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
      // Handle 12-hour format (e.g., "2:30 PM")
      if (timeString.toUpperCase().contains('AM') ||
          timeString.toUpperCase().contains('PM')) {
        final format = DateFormat('h:mm a');
        final dateTime = format.parse(timeString.toUpperCase());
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

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _selectedDate ?? DateTime.now(),
      helpText: 'Select new appointment date',
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _errorMessage = null;
      });
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
      helpText: 'Select start time',
    );

    if (picked != null) {
      setState(() {
        _startTime = picked;
        _errorMessage = null;

        // Auto-adjust end time if it's now before start time
        if (_endTime != null && !_isEndTimeValid(_endTime!)) {
          _endTime = TimeOfDay(hour: picked.hour + 1, minute: picked.minute);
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
      helpText: 'Select end time',
    );

    if (picked != null) {
      if (_isEndTimeValid(picked)) {
        setState(() {
          _endTime = picked;
          _errorMessage = null;
        });
      } else {
        _showSnackBar("End time must be after the start time.");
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
    final now = DateTime.now();
    final dateTime = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    return DateFormat('h:mm a').format(dateTime);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleReschedule() async {
    // Validation
    if (_selectedDate == null || _startTime == null || _endTime == null) {
      _showSnackBar("Please select all fields");
      return;
    }

    if (!_isEndTimeValid(_endTime!)) {
      _showSnackBar("End time must be after the start time");
      return;
    }

    // Check if the new date/time is in the future
    final now = DateTime.now();
    final appointmentDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _startTime!.hour,
      _startTime!.minute,
    );

    if (appointmentDateTime.isBefore(now)) {
      _showSnackBar("Appointment time must be in the future");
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
        title: const Text('Reschedule Appointment'),
        centerTitle: true,
        backgroundColor: AppColors.darkGreen,
        foregroundColor: AppColors.cream,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: screenHeight * 0.02),

              Text(
                'Reschedule Appointment',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),

              SizedBox(height: screenHeight * 0.02),

              // Error message display
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: EdgeInsets.only(bottom: screenHeight * 0.02),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    border: Border.all(color: Colors.red[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red[600]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red[600]),
                        ),
                      ),
                    ],
                  ),
                ),

              // Date selection
              _buildSelectionRow(
                'Date:',
                _selectedDate != null
                    ? DateFormat('MMM d, yyyy').format(_selectedDate!)
                    : 'Select Date',
                Icons.calendar_today,
                () => _selectDate(context),
              ),

              SizedBox(height: screenHeight * 0.015),

              // Start time selection
              _buildSelectionRow(
                'Start Time:',
                _startTime != null ? _formatTime(_startTime!) : 'Select Time',
                Icons.access_time,
                () => _selectStartTime(context),
              ),

              SizedBox(height: screenHeight * 0.015),

              // End time selection
              _buildSelectionRow(
                'End Time:',
                _endTime != null ? _formatTime(_endTime!) : 'Select Time',
                Icons.access_time,
                () => _selectEndTime(context),
              ),

              SizedBox(height: screenHeight * 0.04),

              // Reschedule button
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
                          ? const CircularProgressIndicator(color: Colors.white)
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
    );
  }

  Widget _buildSelectionRow(
    String label,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(icon, color: AppColors.primaryButton),
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}
