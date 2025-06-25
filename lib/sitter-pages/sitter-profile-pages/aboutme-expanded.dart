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
  bool isLoading = false;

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

  void toggleExpand() {
    setState(() {
      if (isEditingAboutMe) return;
      isAboutMeExpanded = !isAboutMeExpanded;
      if (!isAboutMeExpanded) {
        isEditingAboutMe = false;
        _hasPrefilled = false;
      }
    });
  }

  void startEditing() {
    setState(() {
      isEditingAboutMe = true;
    });
  }

  void cancelEditing() {
    setState(() {
      isEditingAboutMe = false;
      _hasPrefilled = false;
    });
  }

  Future<void> _saveChanges(User user) async {
    setState(() {
      isLoading = true;
    });

    try {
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
              content: Text(
                result['message'] ?? 'Profile updated successfully',
              ),
              backgroundColor: AppColors.darkGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to update profile'),
              backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: ${e.toString()}'),
            backgroundColor: AppColors.coral,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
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
        return Container(
          margin: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.02,
            vertical: screenHeight * 0.01,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.04),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen.withOpacity(0.05),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_pin_outlined,
                      color: AppColors.darkGreen,
                      size: screenWidth * 0.06,
                    ),
                    SizedBox(width: screenWidth * 0.03),
                    Expanded(
                      child: GestureDetector(
                        onTap: toggleExpand,
                        child: Text(
                          "About Me",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ),
                    ),
                    if (isAboutMeExpanded && !isEditingAboutMe)
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.darkGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: IconButton(
                            onPressed: startEditing,
                            icon: Icon(
                              Icons.edit_outlined,
                              color: AppColors.darkGreen,
                              size: screenWidth * 0.04,
                            ),
                            tooltip: 'Edit About Me',
                          ),
                        ),
                      ),
                    if (!isAboutMeExpanded)
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.darkGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: IconButton(
                            icon: Icon(
                              Icons.keyboard_arrow_down,
                              size: screenWidth * 0.04,
                              color: AppColors.darkGreen,
                            ),
                            onPressed: toggleExpand,
                            tooltip: 'Expand About Me',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (isAboutMeExpanded)
                Padding(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child:
                      isEditingAboutMe
                          ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildEditFormField(
                                "Biography",
                                CustomTextInput(
                                  placeholder: 'Biography',
                                  keyboardType: TextInputType.text,
                                  controller: biographyController,
                                  maxLines: 3,
                                ),
                                screenHeight,
                              ),
                              _buildEditFormField(
                                "Years of Experience",
                                CustomTextInput(
                                  placeholder: 'Years of Experience',
                                  keyboardType: TextInputType.number,
                                  controller: experienceController,
                                  maxLines: 1,
                                ),
                                screenHeight,
                              ),
                            ],
                          )
                          : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildReadOnlyField(
                                "Biography",
                                user?.aboutMe ?? "------",
                                false,
                              ),
                              buildReadOnlyField(
                                "Years of Experience",
                                user?.experience != null
                                    ? user!.experience.toString()
                                    : "------",
                                true,
                              ),
                            ],
                          ),
                ),
              if (isEditingAboutMe)
                Container(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.05),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.darkGray),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextButton(
                          onPressed: isLoading ? null : cancelEditing,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.04,
                              vertical: screenHeight * 0.01,
                            ),
                          ),
                          child: Text(
                            "CANCEL",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              fontFamily: 'Outfit-Bold',
                              color:
                                  isLoading
                                      ? AppColors.darkGray.withOpacity(0.5)
                                      : AppColors.darkGray,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.darkGreen,
                              AppColors.mediumGreen,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextButton(
                          onPressed:
                              isLoading
                                  ? null
                                  : (user != null
                                      ? () async {
                                        await _saveChanges(user!);
                                      }
                                      : null),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.04,
                              vertical: screenHeight * 0.01,
                            ),
                          ),
                          child:
                              isLoading
                                  ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        "SAVING...",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          fontFamily: 'Outfit-Bold',
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  )
                                  : Text(
                                    "SAVE CHANGES",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Bold',
                                      color: Colors.white,
                                    ),
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEditFormField(String label, Widget field, double screenHeight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        field,
        SizedBox(height: screenHeight * 0.02),
      ],
    );
  }

  Widget buildReadOnlyField(String label, dynamic value, bool isLast) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Container(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.gray,
              fontFamily: 'Outfit-Medium',
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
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
              fontWeight: FontWeight.w500,
              fontSize: 16,
              fontFamily: 'Outfit-Regular',
              color: Colors.black,
            ),
          ),
          if (!isLast) SizedBox(height: screenHeight * 0.025),
        ],
      ),
    );
  }
}
