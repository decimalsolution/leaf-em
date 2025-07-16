import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/in-progess.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/completed-appointmnet.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/screens/complete-profile-combine/birthday-gender.dart';
import 'package:leaf_em/utils/auth_navigator.dart';
import 'package:leaf_em/widgets/appointment_card.dart';
import 'package:leaf_em/widgets/dialogs/complete_profile_dialog.dart';

class PlantParentSection extends StatefulWidget {
  final Function(int) onTabChange;
  final String userType;
  final bool isLoading; // Add loading parameter

  const PlantParentSection({
    super.key,
    required this.onTabChange,
    required this.userType,
    this.isLoading = false, // Add loading parameter with default
  });

  @override
  _PlantParentSectionState createState() => _PlantParentSectionState();
}

class _PlantParentSectionState extends State<PlantParentSection> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return SingleChildScrollView(
      // padding: EdgeInsets.all(size.width * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),

          // Onboarding Checklist Card (moved above)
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
              // Only show onboarding card if not all steps are completed
              if (completedCount < checklistItems.length) {
                return Column(
                  children: [
                    _buildOnboardingCard(
                      context,
                      checklistItems,
                      completedSteps,
                      completedCount,
                    ),
                    const SizedBox(height: 32),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // Book Appointment Card (moved below onboarding)
          _buildQuickActionCard(context),

          const SizedBox(height: 32),

          // Services Grid
          _buildServicesGrid(context),
        ],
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
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => Bookappointment()),
              );
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.lightGreen.withGreen(200),
                  AppColors.lightGreen.withGreen(190),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.lightGreen.withOpacity(0.5),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/calendar-date-schedule.svg',
                    width: 28,
                    height: 28,
                    colorFilter: ColorFilter.mode(
                      AppColors.lightGreen,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Book an Appointment',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'Outfit-Bold',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Find trusted plant sitters near you',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildServicesGrid(BuildContext context) {
    final cubit = context.watch<AppointmentStatsCubit>();
    final stats = cubit.statsFor('plant_parent');
    final isLoading = cubit.isLoadingFor('plant_parent');

    String _count(String key) => stats[key]?.toString() ?? '0';

    final List<AppointmentCardData> services = [
      AppointmentCardData(
        title: 'Requested',
        subtitle: 'Pending approval',
        icon: Icons.schedule_rounded,
        color: AppColors.yellow,
        count: _count('requested_appointments'),
        isLoading: isLoading,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RequestedAppointment()),
            ),
      ),

      AppointmentCardData(
        title: 'In Progress',
        subtitle: 'Active appointments',
        icon: Icons.play_circle_outline_rounded,
        color: AppColors.teal,
        count: _count('in_progress_appointments'),
        isLoading: isLoading,
        onTap:
            () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (context) => InProgress())),
      ),
      AppointmentCardData(
        title: 'Completed',
        subtitle: 'Finished appointments',
        icon: Icons.check_circle_rounded,
        color: AppColors.lightGreen,
        count: _count('completed_appointments'),
        isLoading: isLoading,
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
        count: _count('cancelled_appointments'),
        isLoading: isLoading,
        onTap:
            () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => CancelledAppointment()),
            ),
      ),
    ];

    return Column(
      children: [
        for (int i = 0; i < services.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: i + 2 < services.length ? 16 : 0),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: AppointmentCard(data: services[i])),
                  if (i + 1 < services.length) ...[
                    const SizedBox(width: 16),
                    Expanded(child: AppointmentCard(data: services[i + 1])),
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

  Widget _buildOnboardingCard(
    BuildContext context,
    List<Map<String, dynamic>> checklistItems,
    List<String> completedSteps,
    int completedCount,
  ) {
    final size = MediaQuery.of(context).size;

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
                  borderRadius: BorderRadius.circular(size.width * 0.02),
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
                      '$completedCount of ${checklistItems.length} completed',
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
                    value: completedCount / checklistItems.length.toDouble(),
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.lightGreen,
                    ),
                    strokeWidth: 3,
                  ),
                  Text(
                    '${((completedCount / checklistItems.length.toDouble()) * 100).toInt()}%',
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
                            userType: 'Plant Parent',
                            popAfterComplete: true,
                            isPopable: true,
                          ),
                    ),
                  );
                };
                break;
              case 'address':
                onTap = () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => AddresstoCompleteProfile(
                            userType: 'Plant Parent',
                          ),
                    ),
                  );
                };
                break;
            }
            return GestureDetector(
              onTap: onTap,
              child: _buildModernChecklistItem(context, {
                ...item,
                'completed': completedSteps.contains(item['step']),
              }),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildModernChecklistItem(
    BuildContext context,
    Map<String, dynamic> item,
  ) {
    final size = MediaQuery.of(context).size;
    final bool isCompleted = item['completed'] as bool;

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
          Icon(
            Icons.chevron_right,
            color: Colors.grey[400],
            size: size.width * 0.05,
          ),
        ],
      ),
    );
  }
}
