import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/screens/complete-profile-combine/birthday-gender.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/app_initializer.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check-declined.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/checkr-pending-screen.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/rate-skills.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quiz-timeout-screen.dart';

/// Configuration for each onboarding step
class OnboardingStep {
  final String stepId;
  final String title;
  final Widget Function(String userType, bool isPopable) screenBuilder;

  const OnboardingStep({
    required this.stepId,
    required this.title,
    required this.screenBuilder,
  });
}

/// Get required steps for each user type
List<String> getRequiredSteps(bool isSitter) {
  if (isSitter) {
    return [
      'personal_info',
      'service_area',
      'experience',
      'leaf_em_service',
      'card',
      'quiz', // Quiz is required for sitters
    ];
  } else {
    return ['personal_info', 'address'];
  }
}

/// Get onboarding step configuration for each user type
List<OnboardingStep> getOnboardingSteps(bool isSitter) {
  if (isSitter) {
    return [
      OnboardingStep(
        stepId: 'personal_info',
        title: 'Profile Information',
        screenBuilder:
            (userType, isPopable) =>
                BirthdayScreen(userType: userType, isPopable: isPopable),
      ),
      OnboardingStep(
        stepId: 'service_area',
        title: 'Service Area',
        screenBuilder:
            (userType, isPopable) =>
                AddresstoCompleteProfile(userType: userType),
      ),
      OnboardingStep(
        stepId: 'experience',
        title: 'Bio and Experience',
        screenBuilder:
            (userType, isPopable) => SitterBackground(userType: userType),
      ),
      OnboardingStep(
        stepId: 'leaf_em_service',
        title: 'Set My Rate',
        screenBuilder: (userType, isPopable) => RateSkills(userType: userType),
      ),
      OnboardingStep(
        stepId: 'card',
        title: 'Bank Information',
        screenBuilder:
            (userType, isPopable) => SitterOnboarding(userType: userType),
      ),
      // Quiz step is handled separately via background check flow
    ];
  } else {
    return [
      OnboardingStep(
        stepId: 'personal_info',
        title: 'Profile Information',
        screenBuilder:
            (userType, isPopable) =>
                BirthdayScreen(userType: userType, isPopable: isPopable),
      ),
      OnboardingStep(
        stepId: 'address',
        title: 'Add Address',
        screenBuilder:
            (userType, isPopable) =>
                AddresstoCompleteProfile(userType: userType),
      ),
    ];
  }
}

/// Find the first incomplete step for a user
String? findFirstIncompleteStep(List<String> completedSteps, bool isSitter) {
  final requiredSteps = getRequiredSteps(isSitter);

  for (final step in requiredSteps) {
    if (!completedSteps.contains(step)) {
      return step;
    }
  }

  return null; // All steps completed
}

/// Navigate to the appropriate screen for an incomplete step
void navigateToIncompleteStep(
  BuildContext context,
  String incompleteStep,
  bool isSitter,
  String userType,
  bool isPopable,
) {
  final steps = getOnboardingSteps(isSitter);
  final stepConfig = steps.firstWhere(
    (step) => step.stepId == incompleteStep,
    orElse: () => steps.first, // Fallback to first step
  );

  // Special handling for quiz step (sitters only)
  if (incompleteStep == 'quiz') {
    // Navigate to background check which handles quiz flow
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SitterOnboarding(userType: userType),
      ),
    );
    return;
  }

  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (context) => stepConfig.screenBuilder(userType, isPopable),
    ),
  );
}

/// Check if user has completed all required steps
bool hasCompletedAllSteps(List<String> completedSteps, bool isSitter) {
  final requiredSteps = getRequiredSteps(isSitter);
  return requiredSteps.every((step) => completedSteps.contains(step));
}

/// Debug utility to get detailed onboarding status
Map<String, dynamic> getOnboardingStatus(
  List<String> completedSteps,
  bool isSitter,
) {
  final requiredSteps = getRequiredSteps(isSitter);
  final incompleteSteps =
      requiredSteps.where((step) => !completedSteps.contains(step)).toList();
  final firstIncomplete =
      incompleteSteps.isNotEmpty ? incompleteSteps.first : null;

  return {
    'isCompletelyOnboarded': incompleteSteps.isEmpty,
    'completedSteps': completedSteps,
    'requiredSteps': requiredSteps,
    'incompleteSteps': incompleteSteps,
    'firstIncompleteStep': firstIncomplete,
    'progressPercentage':
        (completedSteps.where((step) => requiredSteps.contains(step)).length /
                requiredSteps.length *
                100)
            .round(),
  };
}

Future<void> checkAuthAndNavigate(
  BuildContext context, {
  User? user,
  Duration signInDelay = const Duration(seconds: 5),
  bool loadFromStorage = true,
  bool isPopable = false,
}) async {
  final authStorage = AuthStorage();
  if (loadFromStorage) {
    await authStorage.loadFromStorage();
  }
  final accessToken = authStorage.accessToken;
  User? currentUser = user;

  if (accessToken != null && currentUser == null) {
    final authService = AuthService();
    final result = await authService.getMe();
    if (result['success'] == true) {
      final userJson = result['data'];
      currentUser = User.fromJson(userJson);
    }
  }

  if (currentUser != null) {
    context.read<UserBloc>().add(SetUser(currentUser));

    // Initialize global app data for authenticated users
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppInitializer().initializeApp(context);
    });

    // Fetch setup progress for authenticated users
    List<String> completedSteps = [];
    try {
      final authService = AuthService();
      final setupProgress = await authService.fetchSetupProgress();

      if (setupProgress['success'] == true && setupProgress['data'] != null) {
        completedSteps = List<String>.from(
          setupProgress['data']['completedSteps'] ?? setupProgress['data'],
        );
        if (context.mounted) {
          context.read<SetupProgressCubit>().setCompletedSteps(completedSteps);
        }
      }
    } catch (e) {
      print('Error fetching setup progress in auth navigator: $e');
      // Continue with empty completed steps if there's an error
    }

    final isSitter = currentUser.role == 'plant_sitter';
    final userType = isSitter ? 'Plant Sitter' : 'Plant Parent';

    // Handle special cases for sitters with Checkr integration
    if (isSitter) {
      final checkrCandidateId = currentUser.checkrCandidateId;

      if (checkrCandidateId != null) {
        if (currentUser.status == 'pending') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => CheckrPendingScreen()),
          );
          return;
        } else if (currentUser.status == 'declined') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => BackgroundCheckDeclinedScreen(),
            ),
          );
          return;
        } else {
          // User has been approved by Checkr, check if they need to take quiz
          if (currentUser.recentAttempts >= 6) {
            final unlockTime =
                currentUser.lastAttemptTime != null
                    ? currentUser.lastAttemptTime!.add(Duration(hours: 12))
                    : DateTime.now().add(Duration(hours: 12));
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => QuizTimeoutScreen(unlockTime: unlockTime),
              ),
            );
            return;
          } else {
            // Check if all steps including quiz are completed
            if (hasCompletedAllSteps(completedSteps, isSitter)) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => MainScreen(initialIndex: 0),
                ),
              );
              return;
            } else {
              // Navigate to background check which handles quiz flow
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder:
                      (context) => CheckrPendingScreen(isAlreadyApproved: true),
                ),
              );
              return;
            }
          }
        }
      }
    }

    // Check if all required steps are completed
    if (hasCompletedAllSteps(completedSteps, isSitter)) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => MainScreen(initialIndex: 0)),
      );
      return;
    } else {
      // Find the first incomplete step and navigate there
      final incompleteStep = findFirstIncompleteStep(completedSteps, isSitter);

      if (incompleteStep != null) {
        final status = getOnboardingStatus(completedSteps, isSitter);
        print('🚀 Navigation Debug - User: ${isSitter ? 'Sitter' : 'Parent'}');
        print(
          '📊 Progress: ${status['progressPercentage']}% (${status['completedSteps'].length}/${status['requiredSteps'].length})',
        );
        print('✅ Completed: ${status['completedSteps']}');
        print('❌ Missing: ${status['incompleteSteps']}');
        print('➡️  Navigating to: $incompleteStep');

        navigateToIncompleteStep(
          context,
          incompleteStep,
          isSitter,
          userType,
          isPopable,
        );
        return;
      } else {
        // This shouldn't happen, but fallback to first step
        print('Warning: No incomplete step found but not all steps completed');
        navigateToIncompleteStep(
          context,
          getRequiredSteps(isSitter).first,
          isSitter,
          userType,
          isPopable,
        );
        return;
      }
    }
  }

  // Not authenticated, go to sign in after delay
  Future.delayed(signInDelay, () {
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => SignIn(userType: '')),
      );
    }
  });
}
