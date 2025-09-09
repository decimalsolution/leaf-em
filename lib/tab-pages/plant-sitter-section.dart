import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/screens/complete-profile-combine/birthday-gender.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-cancelled.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-completed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-refunded.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-requested.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/upcoming-appointment.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/rate-skills.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-screen.dart';
import 'package:leaf_em/utils/auth_navigator.dart';
import 'package:leaf_em/widgets/appointment_card.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';
import 'package:leaf_em/screens/view-reviews.dart';

// ignore: must_be_immutable
class PlantSitterSection extends StatefulWidget {
  final bool isParentViewingSitterSide;
  final bool isLoading; // Add loading parameter

  const PlantSitterSection({
    super.key,
    this.isParentViewingSitterSide = false,
    this.isLoading = false, // Add loading parameter with default
  });

  @override
  State<PlantSitterSection> createState() => _PlantSitterSectionState();
}

class _PlantSitterSectionState extends State<PlantSitterSection> {
  User? user;
  bool _isLoading = false; // Add loading state

  @override
  void initState() {
    super.initState();
    final state = BlocProvider.of<UserBloc>(context).state;
    user = state is UserLoaded ? state.user : null;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return RefreshIndicator(
      onRefresh: _refreshStats,
      child: SingleChildScrollView(
        // physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: size.height * 0.01),
            if (widget.isParentViewingSitterSide) ...[
              // Header Section with Background
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.mediumGreen.withOpacity(0.1),
                      AppColors.lightGreen.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(size.width * 0.04),
                ),
                padding: EdgeInsets.all(size.width * 0.06),
                child: Column(
                  children: [
                    Icon(
                      Icons.eco,
                      size: size.width * 0.12,
                      color: AppColors.mediumGreen,
                    ),
                    SizedBox(height: size.height * 0.015),
                    Text(
                      "Join Our Plant Care Community!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Unbounded-Bold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: size.height * 0.01),
                    Text(
                      "Share your plant expertise and earn while nurturing others' green spaces",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit-Medium',
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    Container(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            _isLoading
                                ? null
                                : () async {
                                  setState(() {
                                    _isLoading = true;
                                  });
                                  try {
                                    await checkAuthAndNavigate(context);
                                  } finally {
                                    if (mounted) {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                    }
                                  }
                                },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mediumGreen,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: size.height * 0.02,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              size.width * 0.03,
                            ),
                          ),
                          elevation: 2,
                        ),
                        child:
                            _isLoading
                                ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                : Text(
                                  'Get Started as a Sitter',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit-SemiBold',
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: size.height * 0.025),

              // Background Check Card
              BlocBuilder<UserBloc, UserState>(
                builder: (context, state) {
                  final user = state is UserLoaded ? state.user : null;
                  return Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(size.width * 0.04),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(size.width * 0.05),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(size.width * 0.025),
                              decoration: BoxDecoration(
                                color:
                                    user?.status == 'approved'
                                        ? AppColors.lightGreen.withOpacity(0.2)
                                        : AppColors.coral.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(
                                  size.width * 0.02,
                                ),
                              ),
                              child: Icon(
                                Icons.verified_user,
                                color:
                                    user?.status == 'approved'
                                        ? AppColors.lightGreen
                                        : AppColors.coral,
                                size: size.width * 0.05,
                              ),
                            ),
                            SizedBox(width: size.width * 0.03),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.status == 'approved'
                                        ? 'Background Check Approved'
                                        : 'Background Check Required',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-SemiBold',
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    user?.status == 'approved'
                                        ? 'You are approved.'
                                        : 'Complete your verification',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: size.width * 0.025,
                                vertical: size.width * 0.015,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    user?.status == 'approved'
                                        ? AppColors.lightGreen.withOpacity(0.1)
                                        : AppColors.coral.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  size.width * 0.02,
                                ),
                              ),
                              child: Text(
                                user?.status == 'approved'
                                    ? 'APPROVED'
                                    : 'PENDING',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontFamily: 'Outfit-Bold',
                                  color:
                                      user?.status == 'approved'
                                          ? AppColors.lightGreen
                                          : AppColors.coral,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: size.height * 0.015),
                        Text(
                          user?.status == 'approved'
                              ? 'Your background check is approved. You have been approved to start accepting appointments and build trust with plant parents.'
                              : 'Complete your background check through Checkr to start accepting appointments and build trust with plant parents.',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Regular',
                            color: Colors.grey[700],
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: size.height * 0.015),
                        if (user?.status != 'approved')
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => SitterOnboarding(
                                        userType: 'Plant Sitter',
                                      ),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Complete Background Check →',
                              style: TextStyle(
                                color: AppColors.primaryButton,
                                fontSize: 14,
                                fontFamily: 'Outfit-SemiBold',
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.primaryButton,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: size.height * 0.025),

              // Onboarding Checklist Card
              BlocBuilder<SetupProgressCubit, List<String>>(
                builder: (context, completedSteps) {
                  // Don't show onboarding card during role switching
                  if (widget.isLoading) {
                    return SizedBox.shrink();
                  }

                  final checklistItems = [
                    {
                      'title': 'Profile Information',
                      'subtitle': 'Tell us about yourself',
                      'icon': Icons.person_outline,
                      'step': 'personal_info',
                    },
                    {
                      'title': 'Service Area',
                      'subtitle': 'Where you can provide service',
                      'icon': Icons.location_on_outlined,
                      'step': 'service_area',
                    },
                    {
                      'title': 'Bio and Experience',
                      'subtitle': 'Tell us about yourself',
                      'icon': Icons.person_outline,
                      'step': 'experience',
                    },
                    {
                      'title': 'Set My Rate',
                      'subtitle': 'Choose your services rate',
                      'icon': Icons.attach_money,
                      'step': 'leaf_em_service',
                    },
                    {
                      'title': 'Bank Information',
                      'subtitle': 'Add payment details',
                      'icon': Icons.account_balance,
                      'step': 'card',
                    },
                    {
                      'title': 'Take a Quiz',
                      'subtitle': 'Test your plant knowledge',
                      'icon': Icons.quiz_outlined,
                      'step': 'quiz',
                    },
                  ];
                  final completedCount =
                      checklistItems
                          .where(
                            (item) => completedSteps.contains(item['step']),
                          )
                          .length;
                  return Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(size.width * 0.04),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(size.width * 0.05),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(size.width * 0.025),
                              decoration: BoxDecoration(
                                color: AppColors.lightGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(
                                  size.width * 0.02,
                                ),
                              ),
                              child: Icon(
                                Icons.checklist,
                                color: AppColors.darkGreen,
                                size: size.width * 0.05,
                              ),
                            ),
                            SizedBox(width: size.width * 0.03),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Setup Progress',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-SemiBold',
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    '$completedCount of 6 completed',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: completedCount / 6.0,
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.lightGreen,
                                  ),
                                  strokeWidth: 3,
                                ),
                                Text(
                                  '${((completedCount / 6.0) * 100).toInt()}%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit-SemiBold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: size.height * 0.02),
                        ...checklistItems.map((item) {
                          void Function()? onTap;
                          switch (item['step']) {
                            case 'personal_info':
                              onTap = () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => BirthdayScreen(
                                          userType: 'Plant Sitter',
                                          popAfterComplete: true,
                                          isPopable: true,
                                        ),
                                  ),
                                );
                              };
                              break;
                            case 'service_area':
                              onTap = () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => AddresstoCompleteProfile(
                                          userType: 'Plant Sitter',
                                        ),
                                  ),
                                );
                              };
                              break;
                            case 'experience':
                              onTap = () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => SitterBackground(
                                          userType: 'Plant Sitter',
                                        ),
                                  ),
                                );
                              };
                              break;
                            case 'leaf_em_service':
                              onTap = () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => RateSkills(
                                          userType: 'Plant Sitter',
                                        ),
                                  ),
                                );
                              };
                              break;
                            case 'card':
                              onTap = () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => SitterOnboarding(
                                          userType: 'Plant Sitter',
                                        ),
                                  ),
                                );
                              };
                              break;
                            case 'quiz':
                              onTap =
                                  completedSteps.contains('quiz')
                                      ? null
                                      : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => TestScreen(),
                                          ),
                                        );
                                      };
                              break;
                          }
                          return GestureDetector(
                            onTap: onTap,
                            child: _buildModernChecklistItem(context, {
                              ...item,
                              'completed': completedSteps.contains(
                                item['step'],
                              ),
                              'onTap': onTap,
                            }),
                          );
                        }).toList(),
                      ],
                    ),
                  );
                },
              ),
            ],
            if (!widget.isParentViewingSitterSide) ...[
              SizedBox(height: size.height * 0.025),

              // Rating and Reviews Section
              BlocBuilder<UserBloc, UserState>(
                builder: (context, state) {
                  final user = state is UserLoaded ? state.user : null;
                  final avgRating = user?.avgRating ?? 0.0;
                  final totalReviews = user?.totalReviews ?? 0;

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => ViewEditReviews(isParent: false),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(size.width * 0.05),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.white, Colors.grey[50]!],
                        ),
                        borderRadius: BorderRadius.circular(size.width * 0.04),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 15,
                            offset: Offset(0, 3),
                          ),
                          BoxShadow(
                            color: AppColors.lightGreen.withOpacity(0.1),
                            blurRadius: 20,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Rating Section
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(size.width * 0.02),
                                  decoration: BoxDecoration(
                                    color: AppColors.yellow.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.star_rounded,
                                    color: AppColors.yellow,
                                    size: size.width * 0.06,
                                  ),
                                ),
                                SizedBox(height: size.height * 0.01),
                                Text(
                                  '${avgRating.toStringAsFixed(1)}/5',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                SizedBox(height: size.height * 0.003),
                                Text(
                                  'Average Rating',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit-SemiBold',
                                    color: Colors.grey[600],
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                SizedBox(height: size.height * 0.003),
                                Text(
                                  'Based on reviews',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'Outfit-Regular',
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Divider
                          Container(
                            height: size.height * 0.05,
                            width: 1.5,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.grey[300]!,
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          // Reviews Section
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(size.width * 0.02),
                                  decoration: BoxDecoration(
                                    color: AppColors.teal.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.reviews_rounded,
                                    color: AppColors.teal,
                                    size: size.width * 0.06,
                                  ),
                                ),
                                SizedBox(height: size.height * 0.01),
                                Text(
                                  '$totalReviews',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                SizedBox(height: size.height * 0.003),
                                Text(
                                  'Total Reviews',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit-SemiBold',
                                    color: Colors.grey[600],
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                SizedBox(height: size.height * 0.003),
                                Text(
                                  'From plant parents',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'Outfit-Regular',
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: size.height * 0.02),
              _buildAppointmentCardsGrid(context),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _refreshStats() async {
    // TODO: Implement user and stats refresh logic here if needed.
    // For now, just wait and rebuild.
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {}); // Force rebuild if needed
  }

  Widget _buildAppointmentCardsGrid(BuildContext context) {
    final cubit = context.watch<AppointmentStatsCubit>();
    final stats = cubit.statsFor('plant_sitter');
    final isLoading = cubit.isLoadingFor('plant_sitter');

    String _count(String key) => stats[key]?.toString() ?? '0';

    final List<AppointmentCardData> appointments = [
      AppointmentCardData(
        title: 'Requested',
        subtitle: 'New requests',
        icon: Icons.notification_important_rounded,
        color: AppColors.yellow,
        count: _count('requested_appointments'),
        isLoading: isLoading,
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
        subtitle: 'Pending appointments',
        icon: Icons.pending_actions,
        color: const Color(0xFF4A6A7C),
        count: _count('pending_appointments'),
        isLoading: isLoading,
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
        title: 'Completed',
        subtitle: 'Completed appointments',
        icon: Icons.check_circle_outline,
        color: AppColors.teal,
        count: _count('completed_appointments'),
        isLoading: isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterCompletedAppointment(),
              ),
            ),
      ),
      AppointmentCardData(
        title: 'Upcoming',
        subtitle: 'Upcoming appointments',
        icon: Icons.schedule,
        color: AppColors.lightGreen,
        count: _count('upcoming_appointments'),
        isLoading: isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => UpcomingAppointment()),
            ),
      ),
      AppointmentCardData(
        title: 'Cancelled',
        subtitle: 'Cancelled appointments',
        icon: Icons.cancel_outlined,
        color: AppColors.coral,
        count: _count('cancelled_appointments'),
        isLoading: isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SitterCancelled()),
            ),
      ),
      AppointmentCardData(
        title: 'Refunded',
        subtitle: 'Refunded appointments',
        icon: Icons.money_off,
        color: AppColors.yellow,
        count: _count('refunded_appointments'),
        isLoading: isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SitterRefundedAppointment(),
              ),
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

  Widget _buildModernChecklistItem(
    BuildContext context,
    Map<String, dynamic> item,
  ) {
    final size = MediaQuery.of(context).size;
    final bool isCompleted = item['completed'] as bool;
    final bool isClickable = item['onTap'] != null;

    return Container(
      margin: EdgeInsets.only(bottom: size.height * 0.01),
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color:
            isCompleted
                ? AppColors.lightGreen.withOpacity(0.1)
                : Colors.grey[50],
        borderRadius: BorderRadius.circular(size.width * 0.03),
        border: Border.all(
          color: isCompleted ? AppColors.lightGreen : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(size.width * 0.02),
            decoration: BoxDecoration(
              color: isCompleted ? AppColors.lightGreen : Colors.grey[400],
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check : item['icon'],
              color: Colors.white,
              size: size.width * 0.04,
            ),
          ),
          SizedBox(width: size.width * 0.04),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'],
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: isCompleted ? AppColors.darkGreen : Colors.black,
                  ),
                ),
                SizedBox(height: size.height * 0.003),
                Text(
                  item['subtitle'],
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Outfit-Regular',
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (isClickable)
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
              size: size.width * 0.05,
            )
          else
            Icon(
              Icons.check_circle,
              color: AppColors.lightGreen,
              size: size.width * 0.05,
            ),
        ],
      ),
    );
  }
}
