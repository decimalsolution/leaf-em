import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/rate-skills.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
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
      setState(() {
        sitterBioError = null;
      });
    });
    sitterExperienceController.addListener(() {
      setState(() {
        sitterExperienceError = null;
      });
    });
    super.initState();
  }

  void validateInputs() {
    setState(() {
      sitterBioError =
          sitterBioController.text.isEmpty ? 'Please enter a bio.' : null;
      sitterExperienceError =
          sitterExperienceController.text.isEmpty
              ? 'Please enter your years of experience.'
              : null;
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
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Add Biography',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.lightGreen,
                                  fontFamily: 'Unbounded-Medium',
                                ),
                              ),
                              IconButton(
                                icon: SvgPicture.asset(
                                  'assets/icons/user-rounded.svg',
                                  color: AppColors.lightGreen,
                                  width: screenWidth * 0.06,
                                ),
                                onPressed: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => SitterProfile(
                                            userType: '',
                                            isLimitedView: true,
                                          ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          ProgressDivider(
                            userType: widget.userType,
                            currentStep: 3,
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Center(
                            child: Text(
                              'Personal Information',
                              style: TextStyle(
                                fontSize: 24,
                                color: AppColors.mediumGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: screenHeight * 0.01),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.01,
                                ),
                                child: TextField(
                                  controller: sitterBioController,
                                  maxLines: 4,
                                  maxLength: 500,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20,
                                    fontFamily: 'Outfit-Thin',
                                    fontWeight: FontWeight.w900,
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white,
                                    hintText:
                                        'Write a brief bio about your experience with plants.',
                                    hintStyle: TextStyle(
                                      color: Color(0xff6C6963),
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Thin',
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.05,
                                      ),
                                      borderSide: BorderSide(
                                        color: Color(0xFF304D0A),
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.035,
                                      ),
                                      borderSide: BorderSide(
                                        color: Color(0xFF304D0A),
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.03,
                                      ),
                                      borderSide: BorderSide(
                                        color: Color(0xFF304D0A),
                                        width: screenWidth * 0.003,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              CustomTextInput(
                                placeholder:
                                    'Enter years of experience (e.g. 3)',
                                maxLines: 1,
                                controller: sitterExperienceController,
                                keyboardType: TextInputType.number,
                              ),
                              SizedBox(height: screenHeight * 0.03),
                              // MultipleSelectionField(
                              //   hintText: 'Select Skills',
                              //   items: [
                              //     'Watering',
                              //     'Pruning',
                              //     'Repotting',
                              //     'Pest Control',
                              //     'Fertilizing',
                              //     'Indoor Plants',
                              //     'Outdoor Plants',
                              //     'Plant Identification',
                              //   ],
                              //   selectedItems: [],
                              //   onChanged: (value) {
                              //     setState(() {
                              //       selectedSkills = value;
                              //     });
                              //   },
                              // ),
                            ],
                          ),
                        ],
                      ),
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
        );
      },
    );
  }
}
