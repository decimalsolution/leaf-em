import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/rate-skills.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:flutter_svg/flutter_svg.dart';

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

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Step 3:',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.darkGreen,
                              fontFamily: 'Unbounded-Bold',
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Text(
                            'Add Biography',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.lightGreen,
                              fontFamily: 'Unbounded-Medium',
                            ),
                          ),
                          Spacer(),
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
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          RateSkills(userType: widget.userType),
                                ),
                              );
                            },
                            child: Text(
                              'Skip',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.lightGreen,
                                fontFamily: 'Unbounded-Medium',
                              ),
                            ),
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
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.01,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: sitterBioController,
                              maxLines: 4,
                              maxLength: 500,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 20,
                                fontFamily: 'Outfit-Thin',
                                fontWeight: FontWeight.w900,
                              ),
                              onChanged: (value) {
                                setState(() {
                                  sitterBioError = null;
                                });
                              },
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                hintText:
                                    'Write a brief bio about your experience with plants.',
                                hintStyle: const TextStyle(
                                  color: Color(0xff6C6963),
                                  fontSize: 18,
                                  fontFamily: 'Outfit-Thin',
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.05,
                                  ),
                                  borderSide: BorderSide(
                                    color:
                                        sitterBioError != null
                                            ? AppColors.coral
                                            : AppColors.darkGreen,
                                    width: screenWidth * 0.003,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.03,
                                  ),
                                  borderSide: BorderSide(
                                    color:
                                        sitterBioError != null
                                            ? AppColors.coral
                                            : AppColors.darkGreen,
                                    width: screenWidth * 0.003,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.035,
                                  ),
                                  borderSide: BorderSide(
                                    color:
                                        sitterBioError != null
                                            ? AppColors.coral
                                            : AppColors.darkGreen,
                                    width: screenWidth * 0.003,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.03,
                                  ),
                                  borderSide: BorderSide(
                                    color: AppColors.coral,
                                    width: screenWidth * 0.003,
                                  ),
                                ),
                              ),
                            ),
                            if (sitterBioError != null)
                              Text(
                                sitterBioError!,
                                style: TextStyle(
                                  color: AppColors.coral,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Regular',
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      CustomTextInput(
                        placeholder: 'Enter years of experience (e.g. 3) *',
                        maxLines: 1,
                        controller: sitterExperienceController,
                        errorText: sitterExperienceError,
                        hasError: sitterBioError != null,
                        onChanged: (value) {
                          setState(() {
                            sitterExperienceError = null;
                          });
                        },
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: screenHeight * 0.03),
                    ],
                    // ],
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
                  isKeyboardVisible ? screenHeight * 0.02 : screenHeight * 0.02,
              top: screenHeight * 0.02,
            ),
            child: CustomButton(
              text: 'NEXT',
              onPressed: () {
                validateInputs();
                if (sitterBioError == null && sitterExperienceError == null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => RateSkills(userType: widget.userType),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
