import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/screens/notifications.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/socket_service.dart';

import 'package:leaf_em/tab-pages/plant-parent-section.dart';
import 'package:leaf_em/tab-pages/plant-sitter-section.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';
import 'package:leaf_em/bloc/notification/notification_bloc.dart';
import 'package:leaf_em/bloc/notification/notification_state.dart';
import 'package:leaf_em/services/push_notification_service.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/checkr-pending-screen.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check-declined.dart';

class Homescreen extends StatefulWidget {
  final Function(bool) onUserTypeChanged;
  final Function(int) onTabChange;
  final bool initialIsPlantSitter;
  const Homescreen({
    super.key,
    required this.onUserTypeChanged,
    this.initialIsPlantSitter = false,
    required this.onTabChange,
  });

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  bool isPlantSitter = true;
  bool wasInitiallyParent = true;
  bool _hasInitializedSetupProgress = false;
  bool _hasInitializedUserRole = false;
  bool _hasInitializedStats = false;
  bool _isRoleSwitching = false; // Add this loading state

  @override
  void initState() {
    super.initState();
    isPlantSitter = widget.initialIsPlantSitter;
    wasInitiallyParent = !widget.initialIsPlantSitter;
    // Fetch setup progress on initialization
    _fetchSetupProgressOnInit();
  }

  Future<void> _fetchSetupProgressOnInit() async {
    await _fetchAndStoreSetupProgress();
  }

  Future<void> _fetchAndStoreSetupProgress() async {
    try {
      final authService = AuthService();
      final setupProgress = await authService.fetchSetupProgress();

      if (setupProgress['success'] == true && setupProgress['data'] != null) {
        final steps = List<String>.from(
          setupProgress['data']['completedSteps'] ?? setupProgress['data'],
        );
        if (mounted) {
          context.read<SetupProgressCubit>().setCompletedSteps(steps);
        }
      }
    } catch (e) {
      print('Error fetching setup progress: $e');
      // Continue without setup progress if there's an error
    }
  }

  Future<void> _fetchAndStoreStats(String userType) async {
    try {
      // Set loading state to true before making the API call
      if (mounted) {
        context.read<AppointmentStatsCubit>().setLoading(userType, true);
      }

      final result = await AppointmentService().fetchAppointmentStats(
        userType: userType,
      );

      if (result['success'] == true && result['data'] != null) {
        if (mounted) {
          context.read<AppointmentStatsCubit>().setStats(
            userType,
            Map<String, dynamic>.from(result['data']),
          );
        }
      } else {
        // Clear loading state if API call fails
        if (mounted) {
          context.read<AppointmentStatsCubit>().setLoading(userType, false);
        }
      }
    } catch (e) {
      print('Error fetching appointment stats: $e');
      // Clear loading state if there's an error
      if (mounted) {
        context.read<AppointmentStatsCubit>().setLoading(userType, false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return PopScope(
      canPop: false,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: SafeArea(
          maintainBottomViewPadding: true,
          child: BlocBuilder<UserBloc, UserState>(
            builder: (context, state) {
              final user = state is UserLoaded ? state.user : null;

              // Fetch setup progress when user is loaded (for app startup/login scenarios)
              if (user != null && !_hasInitializedSetupProgress) {
                _hasInitializedSetupProgress = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _fetchAndStoreSetupProgress();
                });
              }

              // Fetch appointment stats once when the user object becomes
              // available so the various home widgets can render counts.
              if (user != null && !_hasInitializedStats) {
                _hasInitializedStats = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _fetchAndStoreStats(user.role);
                });
              }

              // Ensure the correct tab (Plant Parent / Plant Sitter) is selected
              // based on the role contained in the loaded user data. This only
              // needs to happen once after the user object becomes available.
              if (user != null && !_hasInitializedUserRole) {
                _hasInitializedUserRole = true;
                final bool shouldBeSitter = user.role == 'plant_sitter';

                if (isPlantSitter != shouldBeSitter) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        isPlantSitter = shouldBeSitter;
                      });
                      // Notify parent about the resolved user type.
                      widget.onUserTypeChanged(isPlantSitter);
                    }
                  });
                }
              }

              return SingleChildScrollView(
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildHeader(context, user, screenWidth, screenHeight),
                    SizedBox(height: screenHeight * 0.025),
                    _buildWelcomeText(screenHeight),
                    SizedBox(height: screenHeight * 0.02),
                    _buildRoleDescription(),
                    SizedBox(height: screenHeight * 0.02),
                    _buildTabSwitcher(screenWidth, screenHeight),
                    SizedBox(height: screenHeight * 0.01),
                    isPlantSitter
                        ? PlantSitterSection(
                          isParentViewingSitterSide:
                              !(user?.isOnboarded ?? false),
                          isLoading: _isRoleSwitching, // Pass loading state
                        )
                        : PlantParentSection(
                          onTabChange: widget.onTabChange,
                          userType: '',
                          isLoading: _isRoleSwitching, // Pass loading state
                        ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    User? user,
    double screenWidth,
    double screenHeight,
  ) {
    final String apiBase = apiBaseUrl.replaceFirst('/api', '');
    return Row(
      children: [
        CircleAvatar(
          radius: screenWidth * 0.065,
          backgroundColor: Colors.grey,
          child: ClipOval(
            child: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child:
                  (user != null &&
                          user.profileImageId != null &&
                          user.profileImageId!.link.isNotEmpty)
                      ? Image.network(
                        '$apiBase${user.profileImageId!.link}',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/images/profile.png',
                            fit: BoxFit.cover,
                          );
                        },
                      )
                      : Image.asset(
                        'assets/images/profile.png',
                        fit: BoxFit.cover,
                      ),
            ),
          ),
        ),
        SizedBox(width: screenWidth * 0.04),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi 🌿',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGray,
              ),
            ),
            SizedBox(height: screenHeight * 0.003),
            Text(
              user?.firstName ?? 'User',
              style: TextStyle(
                fontFamily: 'Unbounded-Bold',
                fontSize: 16,
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const Expanded(child: SizedBox()),
        BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            final unreadCount =
                state is NotificationLoaded ? state.unreadCount : 0;

            return IconButton(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  SvgPicture.asset(
                    'assets/icons/Bell.svg',
                    height: screenHeight * 0.04,
                    color: AppColors.darkGreen,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: -3,
                      top: -3,
                      child: Container(
                        padding: EdgeInsets.all(screenWidth * 0.01),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        constraints: BoxConstraints(
                          minWidth: screenWidth * 0.05,
                          minHeight: screenWidth * 0.05,
                        ),
                        child: Center(
                          child: Text(
                            unreadCount > 99 ? '99+' : unreadCount.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 7,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const Notifications(),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildWelcomeText(double screenHeight) {
    return Text(
      "Welcome to Leaf'Em!",
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        fontFamily: 'Outfit-Medium',
        color: AppColors.darkGreen,
      ),
    );
  }

  Widget _buildRoleDescription() {
    return Text(
      isPlantSitter
          ? "As a Plant Sitter, you help others keep their plants happy and healthy."
          : "As a Plant Parent, we help you keep your plants happy and healthy.",
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 14,
        fontFamily: 'Outfit-Medium',
        color: AppColors.darkGreen,
      ),
    );
  }

  Widget _buildTabSwitcher(double screenWidth, double screenHeight) {
    return Container(
      width: screenWidth * 0.85,
      height: screenHeight < 700 ? screenHeight * 0.1 : screenHeight * 0.08,
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.075),
      padding: EdgeInsets.all(screenWidth * 0.01),
      decoration: BoxDecoration(
        color: AppColors.neutralBeige,
        borderRadius: BorderRadius.circular(screenWidth * 0.045),
        border: Border.all(
          color: AppColors.darkGreen.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _tabButton('Plant Parent', !isPlantSitter),
          _tabButton('Plant Sitter', isPlantSitter),
        ],
      ),
    );
  }

  Widget _tabButton(String text, bool isSelected) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTabSelected(text == 'Plant Sitter'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.008,
            vertical: screenWidth * 0.008,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.darkGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(screenWidth * 0.035),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: AppColors.darkGreen.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : null,
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.darkGray,
              fontFamily: isSelected ? 'Outfit-SemiBold' : 'Outfit-Medium',
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onTabSelected(bool selectSitter) async {
    if (isPlantSitter == selectSitter) return;
    setState(() {
      isPlantSitter = selectSitter;
      _isRoleSwitching = true; // Set loading state
    });

    // Clear setup progress to prevent showing stale data
    if (mounted) {
      context.read<SetupProgressCubit>().setCompletedSteps([]);
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    try {
      // Disconnect socket and clear chat data before role switch
      SocketService().disconnect();
      if (mounted) {
        context.read<ChatBloc>().add(ClearChatList());
      }

      final role = selectSitter ? 'plant_sitter' : 'plant_parent';
      final authService = AuthService();
      final result = await authService.switchRole(role);
      if (result['success'] == true) {
        final data = result['data'];
        final accessToken = data['accessToken'] ?? data['access_token'];
        final refreshToken = data['refreshToken'] ?? data['refresh_token'];
        final userJson = data['user'] ?? data['userData'] ?? data;

        await AuthStorage().saveTokens(
          accessToken,
          refreshToken,
          rememberMe: true,
        );
        if (mounted) {
          context.read<UserBloc>().add(SetUser(User.fromJson(userJson)));
        }

        // Force FCM token re-registration with new token
        await PushNotificationService.forceTokenReRegistration();

        // Reconnect socket with new token and initialize chat services
        SocketService().connect();

        // Initialize global socket listener and refetch chats
        if (mounted) {
          final user = User.fromJson(userJson);
          context.read<ChatBloc>().add(
            InitializeGlobalSocketListener(currentUserId: user.id),
          );
          context.read<ChatBloc>().add(FetchChatList());
        }

        // Fetch setup progress after role switch
        await _fetchAndStoreSetupProgress();
        await _fetchAndStoreStats(role);

        // Handle plant sitter status-based navigation
        if (selectSitter && mounted) {
          await _handlePlantSitterStatusNavigation(userJson);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to switch role'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error switching role: $e')));
      }
    } finally {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        setState(() {
          _isRoleSwitching = false; // Clear loading state
        });
      }
    }
    widget.onUserTypeChanged(isPlantSitter);
  }

  /// Handle navigation based on plant sitter status after role switch
  Future<void> _handlePlantSitterStatusNavigation(
    Map<String, dynamic> userJson,
  ) async {
    final user = User.fromJson(userJson);
    final status = user.status.toLowerCase();

    print('🚀 Navigation Debug - User: ${user.status}');

    switch (status) {
      case 'approved':
        // User is approved - stay on the current screen (normal plant sitter section)
        // No additional navigation needed
        break;

      case 'pending':
        // User is pending approval - navigate to pending check screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (context) => CheckrPendingScreen(
                  isExpired: false,
                  isResending: false,
                  isRefreshing: false,
                  isAlreadyApproved: false,
                ),
          ),
        );
        break;

      case 'rejected':
      case 'declined':
        print('🚀 Declined or rejected screen');
        // User is rejected/declined - navigate to declined screen
        // Use WidgetsBinding to ensure we're in the right frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            print('🚀 Attempting navigation to BackgroundCheckDeclinedScreen');
            try {
              Navigator.of(context, rootNavigator: true).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => BackgroundCheckDeclinedScreen(),
                ),
              );
              print('🚀 Navigation completed successfully');
            } catch (e) {
              print('🚀 Navigation error: $e');
              // Fallback: try with regular navigator
              try {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => BackgroundCheckDeclinedScreen(),
                  ),
                );
                print('🚀 Fallback navigation completed');
              } catch (e2) {
                print('🚀 Fallback navigation also failed: $e2');
              }
            }
          } else {
            print('🚀 Widget not mounted, cannot navigate');
          }
        });
        break;

      default:
        // Unknown status - treat as pending
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (context) => CheckrPendingScreen(
                  isExpired: false,
                  isResending: false,
                  isRefreshing: false,
                  isAlreadyApproved: false,
                ),
          ),
        );
        break;
    }
  }
}
