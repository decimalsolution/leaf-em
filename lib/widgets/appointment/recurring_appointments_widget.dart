import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';

class RecurringAppointmentsWidget extends StatefulWidget {
  final Map<String, dynamic>? appointmentData;
  final List<Map<String, dynamic>>? recurringAppointments;
  final bool isLoadingRecurring;
  final String? recurringError;

  const RecurringAppointmentsWidget({
    super.key,
    required this.appointmentData,
    this.recurringAppointments,
    required this.isLoadingRecurring,
    this.recurringError,
  });

  @override
  State<RecurringAppointmentsWidget> createState() =>
      _RecurringAppointmentsWidgetState();
}

class _RecurringAppointmentsWidgetState
    extends State<RecurringAppointmentsWidget> {
  bool _isRecurringExpanded = false;

  @override
  Widget build(BuildContext context) {
    // Check if current appointment is recurring and has recurring appointments
    final isRecurring = widget.appointmentData?['isRecurring'] == true;
    final hasRecurringAppointments =
        widget.recurringAppointments != null &&
        widget.recurringAppointments!.isNotEmpty;

    // Return empty widget if not recurring or no recurring appointments
    if (!isRecurring || !hasRecurringAppointments) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildHeader(), _buildExpandableContent()],
    );
  }

  Widget _buildHeader() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isRecurringExpanded = !_isRecurringExpanded;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.repeat_rounded,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recurring Appointments Timeline',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Unbounded-Medium',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  if (!_isRecurringExpanded &&
                      widget.recurringAppointments != null)
                    Text(
                      '${widget.recurringAppointments!.length} appointments in this series',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit',
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
            AnimatedRotation(
              turns: _isRecurringExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.mediumGreen,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableContent() {
    return ClipRect(
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        heightFactor: _isRecurringExpanded ? 1.0 : 0.0,
        child: Container(
          margin: const EdgeInsets.only(top: 12),
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildRecurringAppointmentsContent(),
        ),
      ),
    );
  }

  Widget _buildRecurringAppointmentsContent() {
    if (widget.isLoadingRecurring) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (widget.recurringError != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[600], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.recurringError!,
                style: TextStyle(
                  color: Colors.red[600],
                  fontSize: 14,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (widget.recurringAppointments == null ||
        widget.recurringAppointments!.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No recurring appointments found',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Sort appointments by date
    final sortedAppointments = List<Map<String, dynamic>>.from(
      widget.recurringAppointments!,
    )..sort((a, b) {
      final aDate = DateTime.parse(a['start_date']).toLocal();
      final bDate = DateTime.parse(b['start_date']).toLocal();
      return aDate.compareTo(bDate);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              color: AppColors.mediumGreen,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'All Recurring Appointments (${sortedAppointments.length})',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.mediumGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Timeline
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sortedAppointments.length,
          itemBuilder: (context, index) {
            final appointment = sortedAppointments[index];
            return _buildRecurringAppointmentItem(
              appointment,
              index,
              sortedAppointments.length,
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecurringAppointmentItem(
    Map<String, dynamic> appointment,
    int index,
    int totalCount,
  ) {
    // Convert UTC dates to local timezone
    final startDate = DateTime.parse(appointment['start_date']).toLocal();
    final endDate = DateTime.parse(appointment['end_date']).toLocal();

    // Check if this is the current appointment by comparing dates
    bool isCurrentAppointment = false;
    if (widget.appointmentData != null) {
      final currentStartDate = widget.appointmentData!['schedule']['startDate'];
      final currentEndDate = widget.appointmentData!['schedule']['endDate'];

      if (currentStartDate != null && currentEndDate != null) {
        final currentStart = DateTime.parse(currentStartDate).toLocal();
        final currentEnd = DateTime.parse(currentEndDate).toLocal();
        final appointmentStart =
            DateTime.parse(appointment['start_date']).toLocal();
        final appointmentEnd =
            DateTime.parse(appointment['end_date']).toLocal();

        isCurrentAppointment =
            currentStart.isAtSameMomentAs(appointmentStart) &&
            currentEnd.isAtSameMomentAs(appointmentEnd);
      }
    }

    // Since we don't have detailed status info, we'll determine based on date and current appointment
    final now = DateTime.now();
    final isPast = startDate.isBefore(now);
    final isToday =
        startDate.day == now.day &&
        startDate.month == now.month &&
        startDate.year == now.year;

    Color statusColor = AppColors.mediumGreen;
    IconData statusIcon = Icons.schedule_rounded;
    String statusText = 'Scheduled';

    // Determine status based on date and current appointment
    if (isCurrentAppointment) {
      statusColor = AppColors.primaryButton;
      statusIcon = Icons.play_circle_outline;
      statusText = 'Current';
    } else if (isPast) {
      statusColor = Colors.grey;
      statusIcon = Icons.history_rounded;
      statusText = 'Past';
    } else if (isToday) {
      statusColor = Colors.orange;
      statusIcon = Icons.today_rounded;
      statusText = 'Today';
    } else {
      statusColor = AppColors.mediumGreen;
      statusIcon = Icons.schedule_rounded;
      statusText = 'Upcoming';
    }

    return Container(
      margin: EdgeInsets.only(bottom: index < totalCount - 1 ? 16 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color:
                      isCurrentAppointment
                          ? AppColors.primaryButton
                          : statusColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: (isCurrentAppointment
                              ? AppColors.primaryButton
                              : statusColor)
                          .withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isCurrentAppointment ? Icons.location_on : statusIcon,
                  size: 12,
                  color: Colors.white,
                ),
              ),
              if (index < totalCount - 1)
                Container(width: 2, height: 40, color: Colors.grey[300]),
            ],
          ),
          const SizedBox(width: 16),

          // Appointment details
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color:
                    isCurrentAppointment
                        ? AppColors.primaryButton.withOpacity(0.1)
                        : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isCurrentAppointment
                          ? AppColors.primaryButton.withOpacity(0.3)
                          : Colors.grey[200]!,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date and time
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color:
                            isCurrentAppointment
                                ? AppColors.primaryButton
                                : Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        DateFormat('MMM d, yyyy').format(startDate),
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-SemiBold',
                          color:
                              isCurrentAppointment
                                  ? AppColors.primaryButton
                                  : Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      if (isCurrentAppointment)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryButton,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Current',
                            style: TextStyle(
                              fontSize: 10,
                              fontFamily: 'Outfit-Bold',
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_outlined,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${DateFormat('h:mm a').format(startDate)} - ${DateFormat('h:mm a').format(endDate)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Outfit',
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Status
                  Row(
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 6),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Outfit-Medium',
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
