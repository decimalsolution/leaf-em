import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-cofirmed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-inprogress.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-past.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-requested.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-completed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-cancelled.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-missed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-refunded.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-rejected.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/upcoming-appointment.dart';
import 'package:leaf_em/widgets/appointment_card.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-rescheduled.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/widgets/appointment_flow_info_sheet_sitter.dart';

class AppointmentSitter extends StatefulWidget {
  const AppointmentSitter({super.key});

  @override
  State<AppointmentSitter> createState() => _AppointmentSitterState();
}

class _AppointmentSitterState extends State<AppointmentSitter> {
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  bool _showAllStatuses = true;

  @override
  void initState() {
    super.initState();
    _initStats();
  }

  Future<void> _initStats() async {
    // Try using any stats already stored in the global cubit first so the UI
    // can render immediately without waiting for a network request.
    final cubit = context.read<AppointmentStatsCubit>();
    final existingStats = cubit.statsFor('plant_sitter');
    if (existingStats.isNotEmpty) {
      _stats = existingStats;
      _isLoading = false;
    }

    // Always attempt to refresh the stats from the backend to ensure we have
    // the latest data, then push them into the cubit.
    await _fetchStats();
  }

  Future<void> _fetchStats() async {
    // Set loading state in cubit before making the API call
    context.read<AppointmentStatsCubit>().setLoading('plant_sitter', true);

    final result = await AppointmentService().fetchAppointmentStats(
      userType: 'plant_sitter',
    );

    if (result['success'] == true && result['data'] != null) {
      if (!mounted) return;
      setState(() {
        _stats = result['data'];
        _isLoading = false;
      });

      // Save the latest stats globally so other parts of the app can consume
      // them without issuing another network request.
      context.read<AppointmentStatsCubit>().setStats('plant_sitter', _stats);
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        // Clear loading state in cubit if API call fails
        context.read<AppointmentStatsCubit>().setLoading('plant_sitter', false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 80,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Appointments',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage your sitter schedule',
              style: TextStyle(
                color: AppColors.gray,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ],
        ),
      ),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: _fetchStats,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick Action Card
                      _buildQuickActionCard(context),

                      const SizedBox(height: 32),

                      Row(
                        children: [
                          Text(
                            'Appointment Status',
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 20,
                              fontFamily: 'Outfit-SemiBold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap:
                                () => AppointmentFlowInfoSheetSitter.show(
                                  context,
                                ),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.darkGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.info_outline_rounded,
                                size: 20,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // TODO: Revisit this
                      // const SizedBox(height: 12),

                      // // Compact Toggle Switch
                      // Align(
                      //   alignment: Alignment.centerLeft,
                      //   child: _buildCompactToggle(),
                      // ),
                      const SizedBox(height: 16),

                      // Appointment Status Grid
                      _buildAppointmentGrid(context),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildQuickActionCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SvgPicture.asset(
                  'assets/icons/calendar-checkmark-icon.svg',
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Sitter Dashboard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontFamily: 'Outfit-SemiBold',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Manage all your appointments',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.trending_up_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactToggle() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showAllStatuses = !_showAllStatuses;
        });
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            !_showAllStatuses ? Icons.filter_alt : Icons.filter_alt_outlined,
            size: 16,
            color: !_showAllStatuses ? AppColors.darkGreen : AppColors.gray,
          ),
          const SizedBox(width: 6),
          Text(
            'Show active only',
            style: TextStyle(
              color: !_showAllStatuses ? AppColors.darkGreen : AppColors.gray,
              fontSize: 12,
              fontFamily: 'Outfit-Regular',
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(width: 4),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: !_showAllStatuses,
              onChanged: (value) {
                setState(() {
                  _showAllStatuses = !value;
                });
              },
              activeColor: AppColors.darkGreen,
              inactiveThumbColor: AppColors.gray.withOpacity(0.7),
              inactiveTrackColor: AppColors.gray.withOpacity(0.2),
              activeTrackColor: AppColors.darkGreen.withOpacity(0.3),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentGrid(BuildContext context) {
    final List<AppointmentCardData> allAppointments = [
      AppointmentCardData(
        title: 'Requested',
        subtitle: 'New requests',
        icon: Icons.notification_important_rounded,
        color: AppColors.yellow,
        count:
            _stats['requested_appointments'] != null
                ? _stats['requested_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterRequestedAppointment(),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Pending',
        subtitle: 'Awaiting response',
        icon: Icons.schedule_rounded,
        color: Color(0xFF4A6A7C),
        count:
            _stats['pending_appointments'] != null
                ? _stats['pending_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => PendingAppointments(userType: 'plant_sitter'),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Confirmed',
        subtitle: 'Ready to start',
        icon: Icons.check_circle_outline_rounded,
        color: AppColors.lightGreen,
        count:
            _stats['confirmed_appointments'] != null
                ? _stats['confirmed_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterConfirmedAppointment(),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Upcoming',
        subtitle: 'Upcoming appointments',
        icon: Icons.schedule_rounded,
        color: AppColors.yellow,
        count:
            _stats['upcoming_appointments'] != null
                ? _stats['upcoming_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => UpcomingAppointment()),
            ),
      ),
      AppointmentCardData(
        title: 'In Progress',
        subtitle: 'Active appointments',
        icon: Icons.play_circle_outline_rounded,
        color: AppColors.teal,
        count:
            _stats['in_progress_appointments'] != null
                ? _stats['in_progress_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SitterInProgress()),
            ),
      ),
      AppointmentCardData(
        title: 'Completed',
        subtitle: 'Finished appointments',
        icon: Icons.check_circle_rounded,
        color: AppColors.lightGreen,
        count:
            _stats['completed_appointments'] != null
                ? _stats['completed_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterCompletedAppointment(),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Cancelled',
        subtitle: 'Cancelled appointments',
        icon: Icons.cancel_outlined,
        color: AppColors.coral,
        count:
            _stats['cancelled_appointments'] != null
                ? _stats['cancelled_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SitterCancelled()),
            ),
      ),
      AppointmentCardData(
        title: 'Missed',
        subtitle: 'Missed appointments',
        icon: Icons.access_time_rounded,
        color: AppColors.coral,
        count:
            _stats['missed_appointments'] != null
                ? _stats['missed_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterMissedAppointment(),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Refunded',
        subtitle: 'Refunded appointments',
        icon: Icons.money_off_rounded,
        color: AppColors.yellow,
        count:
            _stats['refunded_appointments'] != null
                ? _stats['refunded_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterRefundedAppointment(),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Rejected',
        subtitle: 'Rejected appointments',
        icon: Icons.block_rounded,
        color: AppColors.rememberMeColor,
        count:
            _stats['rejected_appointments'] != null
                ? _stats['rejected_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterRejectedAppointment(),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Rescheduled',
        subtitle: 'Rescheduled appointments',
        icon: Icons.calendar_today,
        color: AppColors.sage,
        count:
            _stats['rescheduled_appointments'] != null
                ? _stats['rescheduled_appointments'].toString()
                : '0',
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterRescheduledAppointments(),
              ),
            ),
      ),
    ];

    // Filter appointments based on toggle state
    List<AppointmentCardData> appointmentsToShow;
    if (_showAllStatuses) {
      appointmentsToShow = allAppointments;
    } else {
      // Filter to show only those with count > 0
      appointmentsToShow =
          allAppointments.where((appointment) {
            final count = int.tryParse(appointment.count) ?? 0;
            return count > 0;
          }).toList();

      // Ensure minimum of 4 cards are shown
      if (appointmentsToShow.length < 4) {
        // Add cards with zero counts to reach minimum of 4
        final zeroCountAppointments =
            allAppointments.where((appointment) {
              final count = int.tryParse(appointment.count) ?? 0;
              return count == 0;
            }).toList();

        for (
          int i = 0;
          i < zeroCountAppointments.length && appointmentsToShow.length < 4;
          i++
        ) {
          appointmentsToShow.add(zeroCountAppointments[i]);
        }
      }
    }

    return Column(
      children: [
        for (int i = 0; i < appointmentsToShow.length; i += 2)
          Padding(
            padding: EdgeInsets.only(
              bottom: i + 2 < appointmentsToShow.length ? 16 : 0,
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: AppointmentCard(data: appointmentsToShow[i])),
                  if (i + 1 < appointmentsToShow.length) ...[
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppointmentCard(data: appointmentsToShow[i + 1]),
                    ),
                  ] else
                    Expanded(
                      child: Container(),
                    ), // Empty space if odd number of cards
                ],
              ),
            ),
          ),
      ],
    );
  }
}
