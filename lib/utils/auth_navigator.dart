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
import 'package:leaf_em/sitter-pages/profile-completion-sitter/checkr-pending-screen.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/rate-skills.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quiz-timeout-screen.dart';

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
  print("Retrieved accessToken: $accessToken");
  User? currentUser = user;
  if (accessToken != null && currentUser == null) {
    final authService = AuthService();
    final result = await authService.getMe();
    if (result['success'] == true) {
      print('result: ${result['data']}');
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
    try {
      final authService = AuthService();
      final setupProgress = await authService.fetchSetupProgress();
      print('Setup Progress in auth navigator: \n$setupProgress');

      if (setupProgress['success'] == true && setupProgress['data'] != null) {
        final steps = List<String>.from(
          setupProgress['data']['completedSteps'] ?? setupProgress['data'],
        );
        if (context.mounted) {
          context.read<SetupProgressCubit>().setCompletedSteps(steps);
        }
      }
    } catch (e) {
      print('Error fetching setup progress in auth navigator: $e');
      // Continue without setup progress if there's an error
    }

    final String userType =
        currentUser.role == 'plant_sitter' ? 'sitter' : 'parent';
    if (currentUser.isOnboarded) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => MainScreen(userType: userType, initialIndex: 0),
        ),
      );
      return;
    } else {
      final isSitter = currentUser.role == 'plant_sitter';
      final steps =
          isSitter
              ? [
                'personal_info',
                'service_area',
                'experience',
                'leaf_em_service',
                'card',
              ]
              : ['personal_info', 'address'];
      final screens =
          isSitter
              ? [
                () => BirthdayScreen(
                  userType: 'Plant Sitter',
                  isPopable: isPopable,
                ),
                () => AddresstoCompleteProfile(userType: 'Plant Sitter'),
                () => SitterBackground(userType: 'Plant Sitter'),
                () => RateSkills(userType: 'Plant Sitter'),
                () => SitterOnboarding(userType: 'Plant Sitter'),
              ]
              : [
                () => BirthdayScreen(userType: 'Plant Parent'),
                () => AddresstoCompleteProfile(userType: 'Plant Parent'),
              ];
      final checkrCandidateId = currentUser.checkrCandidateId;
      if (checkrCandidateId != null) {
        if (currentUser.status == 'pending') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => CheckrPendingScreen()),
          );
        } else {
          if (currentUser.isOnboarded) {
            print('isOnboarded');
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder:
                    (context) =>
                        MainScreen(userType: userType, initialIndex: 0),
              ),
            );
            return;
          }
          if (currentUser.recentAttempts >= 30) {
            final unlockTime =
                currentUser.lastAttemptTime != null
                    ? currentUser.lastAttemptTime!.add(Duration(hours: 12))
                    : DateTime.now().add(Duration(hours: 12));
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => QuizTimeoutScreen(unlockTime: unlockTime),
              ),
            );
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder:
                    (context) => CheckrPendingScreen(isAlreadyApproved: true),
              ),
            );
          }
        }
        return;
      }
      final currentStepIndex = steps.indexOf(currentUser.currentStep);
      if (currentStepIndex != -1) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => screens[0]()),
          (route) => false,
        );
        for (int i = 1; i <= currentStepIndex; i++) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => screens[i]()));
        }
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder:
                (context) => BirthdayScreen(
                  userType: isSitter ? 'Plant Sitter' : 'Plant Parent',
                ),
          ),
        );
      }
      return;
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
