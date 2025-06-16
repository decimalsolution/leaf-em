import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/multiple-selection-field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/utils/validators.dart';

class AboutMeExpanded extends StatefulWidget {
  const AboutMeExpanded({super.key});

  @override
  _AboutMeExpandedState createState() => _AboutMeExpandedState();
}

class _AboutMeExpandedState extends State<AboutMeExpanded> {
  bool isProfileExpanded = false;
  bool isPasswordExpanded = false;
  bool isAboutMeExpanded = false;
  bool isEditingAboutMe = false;
  bool _hasPrefilled = false;

  TextEditingController biographyController = TextEditingController();
  TextEditingController experienceController = TextEditingController();
  String? selectedSkill;
  String? biographyError;
  String? experienceError;

  List<String> skillOptions = [
    'Watering',
    'Pruning',
    'Repotting',
    'Pest Control',
    'Fertilizing',
    'Indoor Plants',
    'Outdoor Plants',
    'Plant Identification',
  ];

  @override
  void dispose() {
    biographyController.dispose();
    experienceController.dispose();
    super.dispose();
  }

  void _prefillFromUser(User user) {
    biographyController.text = user.aboutMe ?? '';
    experienceController.text = user.experience?.toString() ?? '';
    // selectedSkill =
    //     (user.skills != null && user.skills!.isNotEmpty)
    //         ? user.skills!.join(", ")
    //         : null;
    _hasPrefilled = true;
  }

  Future<void> _saveChanges(User user) async {
    final profileData = {
      'about_me': biographyController.text.trim(),
      'experience': int.tryParse(experienceController.text.trim()),
      // 'skills':
      //     selectedSkill != null && selectedSkill!.isNotEmpty
      //         ? selectedSkill!.split(',').map((s) => s.trim()).toList()
      //         : [],
    };
    final result = await AuthService().updateProfile(profileData);
    if (result['success'] == true && result['data'] != null) {
      final updatedUser = User.fromJson(result['data']);
      if (mounted) {
        context.read<UserBloc>().add(SetUser(updatedUser));
        setState(() {
          isEditingAboutMe = false;
          isAboutMeExpanded = false;
          _hasPrefilled = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Profile updated successfully'),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to update profile'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        User? user;
        if (state is UserLoaded) {
          user = state.user;
        }
        // Prefill when entering edit mode
        if (isEditingAboutMe && user != null && !_hasPrefilled) {
          _prefillFromUser(user);
        }
        return Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.02),
          ),
          child: ExpansionTile(
            title: Text(
              "About Me",
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                fontFamily: 'Outfit-Medium',
              ),
            ),
            initiallyExpanded: isAboutMeExpanded,
            onExpansionChanged: (expanded) {
              setState(() {
                isAboutMeExpanded = expanded;
                if (!expanded) {
                  isEditingAboutMe = false;
                  _hasPrefilled = false;
                }
              });
            },
            trailing:
                isAboutMeExpanded
                    ? isEditingAboutMe
                        ? SizedBox.shrink()
                        : TextButton(
                          onPressed: () {
                            setState(() {
                              isEditingAboutMe = true;
                            });
                          },
                          child: Text(
                            "Edit",
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              fontFamily: 'Outfit-Light',
                              color: AppColors.darkGreen,
                            ),
                          ),
                        )
                    : IconButton(
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        size: screenWidth * 0.05,
                        color: AppColors.darkGreen,
                      ),
                      onPressed: () {
                        setState(() {
                          isAboutMeExpanded = !isAboutMeExpanded;
                        });
                      },
                    ),
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0,
                ),
                child:
                    isEditingAboutMe
                        ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextInput(
                              placeholder: 'Biography',
                              keyboardType: TextInputType.text,
                              controller: biographyController,
                              maxLines: 3,
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            // MultipleSelectionField(
                            //   hintText: "Skills",
                            //   items: skillOptions,
                            //   selectedItems:
                            //       selectedSkill != null &&
                            //               selectedSkill!.isNotEmpty
                            //           ? selectedSkill!.split(", ")
                            //           : [],
                            //   onChanged: (selectedItems) {
                            //     setState(() {
                            //       selectedSkill = selectedItems.join(", ");
                            //     });
                            //   },
                            // ),
                            // SizedBox(height: screenHeight * 0.02),
                            CustomTextInput(
                              placeholder: 'Years of Experience',
                              keyboardType: TextInputType.number,
                              controller: experienceController,
                              maxLines: 1,
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.01,
                                vertical: screenHeight * 0.01,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        isEditingAboutMe = false;
                                        _hasPrefilled = false;
                                      });
                                    },
                                    child: Text(
                                      "CANCEL",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Bold',
                                        color: AppColors.darkGray,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed:
                                        user != null
                                            ? () async {
                                              await _saveChanges(user!);
                                            }
                                            : null,
                                    child: Text(
                                      "SAVE CHANGES",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Bold',
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                        : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildReadOnlyField(
                              "Biography",
                              user?.aboutMe ?? "------",
                            ),
                            SizedBox(height: 16),
                            // buildReadOnlyField(
                            //   "Skills",
                            //   (user?.skills != null && user!.skills!.isNotEmpty)
                            //       ? user!.skills!.join(", ")
                            //       : "------",
                            // ),
                            // SizedBox(height: 16),
                            buildReadOnlyField(
                              "Years of Experience",
                              user?.experience != null
                                  ? user!.experience.toString()
                                  : "------",
                            ),
                            SizedBox(height: screenHeight * 0.02),
                          ],
                        ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildReadOnlyField(String label, dynamic value) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.001),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.gray,
                    fontFamily: 'Outfit-Light',
                  ),
                ),
                SizedBox(height: screenHeight * 0.003),
                Text(
                  value is String
                      ? value.isEmpty
                          ? "No Data"
                          : value
                      : value is List
                      ? value.isEmpty
                          ? "No Data"
                          : value.join(', ')
                      : value is DateTime
                      ? "${value.day}/${value.month}/${value.year}"
                      : "No Data",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    fontFamily: 'Outfit-Light',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
