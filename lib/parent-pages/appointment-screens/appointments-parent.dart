import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/confirmed-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/in-progess.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/completed-appointmnet.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/missed-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/refunded-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rejected-appointmnets.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/widgets/appointment_card.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rescheduled-appointments.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/widgets/appointment_flow_info_sheet.dart';
import 'package:leaf_em/utils/auth_navigator.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/widgets/dialogs/complete_profile_dialog.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/widgets/awesome_loader.dart';

class AppointmentsParent extends StatefulWidget {
  const AppointmentsParent({super.key});

  @override
  State<AppointmentsParent> createState() => _AppointmentsParentState();
}

class _AppointmentsParentState extends State<AppointmentsParent> {
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initStats();
  }

  Future<void> _initStats() async {
    final cubit = context.read<AppointmentStatsCubit>();
    final existingStats = cubit.statsFor('plant_parent');
    if (existingStats.isNotEmpty) {
      _stats = existingStats;
      _isLoading = false;
    }

    await _fetchStats();
  }

  Future<void> _fetchStats() async {
    // Set loading state in cubit before making the API call
    context.read<AppointmentStatsCubit>().setLoading('plant_parent', true);

    final result = await AppointmentService().fetchAppointmentStats(
      userType: 'plant_parent',
    );
    if (result['success'] == true && result['data'] != null) {
      if (!mounted) return;
      setState(() {
        _stats = result['data'];
        _isLoading = false;
      });

      context.read<AppointmentStatsCubit>().setStats('plant_parent', _stats);
    } else {
      setState(() {
        _isLoading = false;
      });
      // Clear loading state in cubit if API call fails
      context.read<AppointmentStatsCubit>().setLoading('plant_parent', false);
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
              'Manage your plant care schedule',
              style: TextStyle(
                color: AppColors.gray,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.darkGreen,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Bookappointment()),
                );
              },
              child: Container(
                width: 48,
                height: 48,
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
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
                    onTap: () => AppointmentFlowInfoSheet.show(context),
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
    return BlocBuilder<SetupProgressCubit, List<String>>(
      builder: (context, completedSteps) {
        final checklistItems = [
          {
            'title': 'Profile Information',
            'subtitle': 'Tell us about yourself',
            'icon': Icons.person_outline,
            'step': 'personal_info',
          },
          {
            'title': 'Add Address',
            'subtitle': 'Where you need plant care',
            'icon': Icons.location_on_outlined,
            'step': 'address',
          },
        ];
        final completedCount =
            checklistItems
                .where((item) => completedSteps.contains(item['step']))
                .length;
        final allStepsCompleted = completedCount == checklistItems.length;

        return GestureDetector(
          onTap: () async {
            if (!allStepsCompleted) {
              await showDialog(
                context: context,
                builder:
                    (dialogContext) => CompleteProfileDialog(
                      onCompleteProfile: () async {
                        Navigator.of(dialogContext).pop();
                        await checkAuthAndNavigate(context);
                      },
                    ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Bookappointment()),
              );
            }
          },
          child: Container(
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
                        'assets/icons/calendar-plus-icon.svg',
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
                            'Book New Appointment',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontFamily: 'Outfit-SemiBold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Schedule care for your plants',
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
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 20,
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

  Widget _buildAppointmentGrid(BuildContext context) {
    final List<AppointmentCardData> appointments = [
      AppointmentCardData(
        title: 'Requested',
        subtitle: 'Pending approval',
        icon: Icons.schedule_rounded,
        color: AppColors.yellow,
        count:
            _stats['requested_appointments'] != null
                ? _stats['requested_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RequestedAppointment()),
            ),
      ),
      AppointmentCardData(
        title: 'Pending',
        subtitle: 'Pending appointments',
        icon: Icons.pending_rounded,
        color: Color(0xFF4A6A7C),
        count:
            _stats['pending_appointments'] != null
                ? _stats['pending_appointments'].toString()
                : '0',
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => PendingAppointments(userType: 'plant_parent'),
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
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ConfirmedAppointments()),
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
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => InProgress()),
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
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CompletedAppointmnet()),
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
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CancelledAppointment()),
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
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MissedAppointment()),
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
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RejectedAppointmnet()),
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
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RescheduledAppointments(),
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
        isLoading: _isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RefundedAppointments()),
            ),
      ),
    ];

    return Column(
      children: [
        for (int i = 0; i < appointments.length; i += 2)
          Padding(
            padding: EdgeInsets.only(
              bottom: i + 2 < appointments.length ? 16 : 0,
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: AppointmentCard(data: appointments[i])),
                  if (i + 1 < appointments.length) ...[
                    const SizedBox(width: 16),
                    Expanded(child: AppointmentCard(data: appointments[i + 1])),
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
