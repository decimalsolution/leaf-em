import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/screens/complete-profile-combine/birthday-gender.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/screens/sign-in.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/background-check.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/checkr-pending-screen.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/rate-skills.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/quiz-timeout-screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    final authStorage = AuthStorage();
    await authStorage.loadFromStorage();
    final accessToken = authStorage.accessToken;
    if (accessToken != null) {
      final authService = AuthService();
      final result = await authService.getMe();
      if (result['success'] == true) {
        print(result['data']);
        final userJson = result['data'];
        final user = User.fromJson(userJson);
        if (mounted) {
          context.read<UserBloc>().add(SetUser(user));
          final String userType =
              user.role == 'plant_sitter' ? 'sitter' : 'parent';
          if (user.isOnboarded) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder:
                    (context) =>
                        MainScreen(userType: userType, initialIndex: 0),
              ),
            );
          } else {
            // Multi-step onboarding navigation
            final isSitter = user.role == 'plant_sitter';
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
                      () => BirthdayScreen(userType: 'Plant Sitter'),
                      () => AddresstoCompleteProfile(userType: 'Plant Sitter'),
                      () => SitterBackground(userType: 'Plant Sitter'),
                      () => RateSkills(userType: 'Plant Sitter'),
                      () => SitterOnboarding(userType: 'Plant Sitter'),
                    ]
                    : [
                      () => BirthdayScreen(userType: 'Plant Parent'),
                      () => AddresstoCompleteProfile(userType: 'Plant Parent'),
                    ];

            final checkrCandidateId = user.checkrCandidateId;
            if (checkrCandidateId != null) {
              if (user.status == 'pending') {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => CheckrPendingScreen(),
                  ),
                );
              } else {
                print("user recent attempts: ${user}");
                if (user.recentAttempts >= 30) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder:
                          (context) => QuizTimeoutScreen(
                            unlockTime: user.lastAttemptTime!.add(
                              Duration(hours: 12),
                            ),
                          ),
                    ),
                  );
                } else {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              CheckrPendingScreen(isAlreadyApproved: true),
                    ),
                  );
                }
              }
              return;
            }

            final currentStepIndex = steps.indexOf(user.currentStep);
            if (currentStepIndex != -1) {
              // Remove splash and push all previous steps + current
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
              // Fallback: just go to birthday
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder:
                      (context) => BirthdayScreen(
                        userType: isSitter ? 'Plant Sitter' : 'Plant Parent',
                      ),
                ),
              );
            }
          }
        }
        return;
      }
    }
    Future.delayed(Duration(seconds: 5), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => SignIn(userType: '')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/splashBackground.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/splashIcon@4x.png',
                  width: size.width * 0.4,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: size.height * 0.04),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.25),
                  child: Container(
                    width: size.width * 0.6,
                    height: size.height * 0.06,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(size.width * 0.03),
                      color: Color(0xFFed6653),
                    ),
                    child: Center(
                      child: Text(
                        'WATER MY PLANTS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontFamily: 'Outfit-Bold',
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
