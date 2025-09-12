import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/rate-skills.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/profile_progress_header.dart';
import 'package:leaf_em/models/user.dart';

class SitterBackground extends StatefulWidget {
  final String userType;

  const SitterBackground({super.key, required this.userType});

  @override
  _SitterBackgroundState createState() => _SitterBackgroundState();
}

class _SitterBackgroundState extends State<SitterBackground> {
  final sitterBioController = TextEditingController();
  final sitterExperienceController = TextEditingController();
  String? sitterBioError;
  String? sitterExperienceError;
  List<String> selectedSkills = [];
  bool isLoading = false;
  bool _hasPrefilled = false;

  Future<void> _handleNextPressed() async {
    validateInputs();
    if (sitterBioError != null || sitterExperienceError != null) {
      return;
    }
    setState(() {
      isLoading = true;
    });
    final AuthService _authService = AuthService();
    final profileData = {
      'about_me': sitterBioController.text.trim(),
      'experience': int.parse(sitterExperienceController.text.trim()),
    };
    final result = await _authService.completeProfile(
      profileData,
      'experience',
    );
    setState(() {
      isLoading = false;
    });
    if (result['success'] == true) {
      final currentState = context.read<UserBloc>().state;
      if (currentState is UserLoaded) {
        final currentUser = currentState.user;
        context.read<UserBloc>().updatePartial({
          'aboutMe': sitterBioController.text.trim(),
          'experience':
              int.tryParse(sitterExperienceController.text.trim()) ??
              currentUser.experience ??
              0,
        });
      }
      // Fetch updated progress
      final setupProgress = await _authService.fetchSetupProgress();
      if (setupProgress['success'] == true && setupProgress['data'] != null) {
        final steps = context.read<SetupProgressCubit>().state;
        steps.add('experience');
        if (mounted) {
          context.read<SetupProgressCubit>().setCompletedSteps(steps);
        }
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return RateSkills(userType: widget.userType);
          },
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Profile update failed')),
      );
    }
  }

  @override
  void dispose() {
    sitterBioController.dispose();
    sitterExperienceController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    sitterBioController.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            sitterBioError = null;
          });
        }
      });
    });
    sitterExperienceController.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            sitterExperienceError = null;
          });
        }
      });
    });
    super.initState();
  }

  void validateInputs() {
    setState(() {
      sitterBioError = Validators.validateBio(sitterBioController.text);
      sitterExperienceError = Validators.validateExperience(
        sitterExperienceController.text,
      );
    });
  }

  void clearInputs() {
    sitterBioController.clear();
    sitterExperienceController.clear();
    setState(() {
      sitterBioError = null;
      sitterExperienceError = null;
    });
  }

  void submitForm() {
    validateInputs();
    if (sitterBioError == null && sitterExperienceError == null) {
      // Proceed with form submission
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RateSkills(userType: widget.userType),
        ),
      );
    }
  }

  Widget _buildFieldLabel(String label, bool isRequired) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.coral,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoaded && !_hasPrefilled) {
          final user = state.user;
          if (user.aboutMe != null &&
              user.aboutMe!.isNotEmpty &&
              sitterBioController.text.isEmpty) {
            sitterBioController.text = user.aboutMe!;
          }
          if (user.experience != null &&
              sitterExperienceController.text.isEmpty) {
            sitterExperienceController.text = user.experience.toString();
          }
          _hasPrefilled = true;
        }
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(140),
            child: SafeArea(
              child: ProfileProgressHeader(
                onBack: () {
                  Navigator.of(context).pop();
                },
                userType: widget.userType,
                currentStep: 3,
                totalSteps: 5,
                stepTitle: 'Personal Information',
                onProfileTap: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder:
                          (context) => SitterProfile(
                            isLimitedView: true,
                            allowBackNavigation: true,
                          ),
                    ),
                  );
                },
                onSkip: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) => RateSkills(userType: widget.userType),
                    ),
                  );
                },
              ),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          SizedBox(height: screenHeight * 0.01),
                          _buildFieldLabel('About Me', true),
                          SizedBox(height: 8),
                          CustomTextInput(
                            placeholder:
                                'Write a brief bio about your experience with plants.',
                            controller: sitterBioController,
                            maxLines: 4,
                            keyboardType: TextInputType.text,
                            hasError: sitterBioError != null,
                            errorText: sitterBioError,
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          _buildFieldLabel('Years of Experience', true),
                          SizedBox(height: 8),
                          CustomTextInput(
                            placeholder: 'Enter years of experience (e.g. 3)',
                            maxLines: 1,
                            controller: sitterExperienceController,
                            keyboardType: TextInputType.number,
                            hasError: sitterExperienceError != null,
                            errorText: sitterExperienceError,
                          ),
                          SizedBox(height: screenHeight * 0.03),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: screenWidth * 0.05,
                    right: screenWidth * 0.05,
                    bottom:
                        isKeyboardVisible
                            ? screenHeight * 0.02
                            : screenHeight * 0.02,
                    top: screenHeight * 0.02,
                  ),
                  child: CustomButton(
                    text: 'NEXT',
                    onPressed: _handleNextPressed,
                    isLoading: isLoading,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
