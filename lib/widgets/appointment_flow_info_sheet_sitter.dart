import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class AppointmentFlowInfoSheetSitter {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AppointmentFlowBottomSheetSitter(),
    );
  }
}

class _AppointmentFlowBottomSheetSitter extends StatelessWidget {
  const _AppointmentFlowBottomSheetSitter();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder:
          (context, scrollController) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                _buildHeader(context),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Flow Diagram
                        _buildFlowDiagram(),

                        const SizedBox(height: 32),

                        // Status Explanations
                        _buildStatusExplanations(),

                        const SizedBox(height: 32),

                        // Tips Section
                        _buildTipsSection(),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.darkGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.timeline_rounded,
              color: AppColors.darkGreen,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sitter Appointment Guide',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 22,
                    fontFamily: 'Unbounded-Bold',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Understanding your sitter workflow',
                  style: TextStyle(
                    color: AppColors.gray,
                    fontSize: 14,
                    fontFamily: 'Outfit-Regular',
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.close_rounded,
                color: Colors.grey[600],
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowDiagram() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.darkGreen.withOpacity(0.05),
            AppColors.lightGreen.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.darkGreen.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Typical Sitter Workflow',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 18,
              fontFamily: 'Outfit-SemiBold',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),

          // Flow steps
          _buildFlowStep(
            '1',
            'Requested',
            'New request from parent - review and respond',
            AppColors.yellow,
            Icons.notification_important_rounded,
          ),
          _buildFlowArrow(),
          _buildFlowStep(
            '2',
            'Pending',
            'You responded - awaiting parent payment',
            Color(0xFF4A6A7C),
            Icons.schedule_rounded,
          ),
          _buildFlowArrow(),
          _buildFlowStep(
            '3',
            'Confirmed',
            'Payment received - appointment confirmed',
            AppColors.lightGreen,
            Icons.check_circle_outline_rounded,
          ),
          _buildFlowArrow(),
          _buildFlowStep(
            '4',
            'Upcoming',
            'Appointment approaching - prepare for service',
            AppColors.yellow,
            Icons.schedule_rounded,
          ),
          _buildFlowArrow(),
          _buildFlowStep(
            '5',
            'In Progress',
            'Currently providing plant care service',
            AppColors.teal,
            Icons.play_circle_outline_rounded,
          ),
          _buildFlowArrow(),
          _buildFlowStep(
            '6',
            'Completed',
            'Service finished - awaiting review',
            AppColors.lightGreen,
            Icons.check_circle_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildFlowStep(
    String number,
    String title,
    String description,
    Color color,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  color: AppColors.gray,
                  fontSize: 13,
                  fontFamily: 'Outfit-Regular',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFlowArrow() {
    return Column(
      children: [
        const SizedBox(width: 30),
        Container(
          width: 2,
          height: 20,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.darkGreen.withOpacity(0.3),
                AppColors.darkGreen.withOpacity(0.1),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.darkGreen.withOpacity(0.4),
          size: 16,
        ),
      ],
    );
  }

  Widget _buildStatusExplanations() {
    final statusInfo = [
      {
        'title': 'Requested',
        'description':
            'A plant parent has sent you a new appointment request. Review the details and respond by accepting, rejecting, or negotiating terms.',
        'icon': Icons.notification_important_rounded,
        'color': AppColors.yellow,
      },
      {
        'title': 'Pending',
        'description':
            'You\'ve responded to the request (accepted or negotiated). Now waiting for the parent to make payment to confirm.',
        'icon': Icons.schedule_rounded,
        'color': Color(0xFF4A6A7C),
      },
      {
        'title': 'Confirmed',
        'description':
            'Payment has been received and the appointment is confirmed. The appointment is scheduled and ready to proceed.',
        'icon': Icons.check_circle_outline_rounded,
        'color': AppColors.lightGreen,
      },
      {
        'title': 'Upcoming',
        'description':
            'Confirmed appointments that are coming up soon. Prepare your materials and plan your visit. Check in when you start and document your work.',
        'icon': Icons.schedule_rounded,
        'color': AppColors.yellow,
      },
      {
        'title': 'In Progress',
        'description':
            'You\'re currently providing the plant care service. Check out when you finish and document your work.',
        'icon': Icons.play_circle_outline_rounded,
        'color': AppColors.teal,
      },
      {
        'title': 'Completed',
        'description':
            'You\'ve successfully completed the service. The parent can now rate and review your work.',
        'icon': Icons.check_circle_rounded,
        'color': AppColors.lightGreen,
      },
      {
        'title': 'Cancelled',
        'description':
            'The appointment was cancelled before completion. This could be due to various reasons from either party.',
        'icon': Icons.cancel_outlined,
        'color': AppColors.coral,
      },
      {
        'title': 'Missed',
        'description':
            'You didn\'t check in or complete the service within the scheduled time. This affects your rating.',
        'icon': Icons.access_time_rounded,
        'color': AppColors.coral,
      },
      {
        'title': 'Rejected',
        'description':
            'You declined the appointment request. The parent can try booking with other available sitters.',
        'icon': Icons.block_rounded,
        'color': AppColors.rememberMeColor,
      },
      {
        'title': 'Rescheduled',
        'description':
            'Either you or the parent requested to change the appointment time. Awaiting confirmation from both parties.',
        'icon': Icons.calendar_today,
        'color': AppColors.sage,
      },
      {
        'title': 'Refunded',
        'description':
            'Payment was refunded to the parent, usually due to service issues or disputes that were resolved in their favor.',
        'icon': Icons.money_off_rounded,
        'color': AppColors.yellow,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status Explanations',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontSize: 18,
            fontFamily: 'Outfit-SemiBold',
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),

        ...statusInfo
            .map(
              (status) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (status['color'] as Color).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: (status['color'] as Color).withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (status['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        status['icon'] as IconData,
                        color: status['color'] as Color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            status['title'] as String,
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 16,
                              fontFamily: 'Outfit-SemiBold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            status['description'] as String,
                            style: TextStyle(
                              color: AppColors.gray,
                              fontSize: 14,
                              fontFamily: 'Outfit-Regular',
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ],
    );
  }

  Widget _buildTipsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightGreen.withOpacity(0.1),
            AppColors.teal.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Sitter Pro Tips',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildTipItem(
            '⚡',
            'Respond to requests quickly to increase bookings',
          ),
          _buildTipItem('📋', 'Always check in at the start of appointments'),
          _buildTipItem('📷', 'Document your work with photos and notes'),
          _buildTipItem('💬', 'Communicate proactively with plant parents'),
          _buildTipItem('🌿', 'Ask questions about specific plant care needs'),
          _buildTipItem('⭐', 'Provide excellent service to earn great reviews'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
