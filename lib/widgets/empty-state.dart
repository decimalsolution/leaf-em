import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/widgets/dialogs/complete_profile_dialog.dart';
import 'package:leaf_em/utils/auth_navigator.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final String buttonText;
  final VoidCallback onButtonPressed;
  final String? buttonIconAsset;
  final String? infoText;
  final IconData? infoIcon;

  const EmptyState({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.buttonText,
    required this.onButtonPressed,
    this.buttonIconAsset,
    this.infoText,
    this.infoIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Background circle for visual appeal
              Container(
                width: screenWidth * 0.7,
                height: screenWidth * 0.7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.lightGreen.withOpacity(0.1),
                      AppColors.mediumGreen.withOpacity(0.05),
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: screenWidth * 0.5,
                    height: screenWidth * 0.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkGreen.withOpacity(0.1),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child:
                          imageAsset.endsWith('.svg')
                              ? SvgPicture.asset(
                                imageAsset,
                                width: screenWidth * 0.35,
                                height: screenWidth * 0.35,
                                fit: BoxFit.contain,
                              )
                              : Image.asset(
                                imageAsset,
                                width: screenWidth * 0.35,
                                height: screenWidth * 0.35,
                                fit: BoxFit.contain,
                              ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.04),
              // Main title
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  height: 1.2,
                ),
              ),
              SizedBox(height: screenHeight * 0.015),
              // Subtitle
              Container(
                constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit',
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.05),
              // Enhanced button with icon
              Container(
                width: screenWidth * 0.8,
                height: screenHeight * 0.065,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [AppColors.darkGreen, AppColors.darkGreen],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkGreen.withOpacity(0.3),
                      blurRadius: 15,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    final completedSteps =
                        context.read<SetupProgressCubit>().state;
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
                            .where(
                              (item) => completedSteps.contains(item['step']),
                            )
                            .length;
                    final allStepsCompleted =
                        completedCount == checklistItems.length;
                    if (!allStepsCompleted) {
                      await showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder:
                            (dialogContext) => CompleteProfileDialog(
                              onCompleteProfile: () async {
                                Navigator.of(dialogContext).pop();
                                await checkAuthAndNavigate(context);
                              },
                            ),
                      );
                      return;
                    }
                    onButtonPressed();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (buttonIconAsset != null)
                        SvgPicture.asset(
                          buttonIconAsset!,
                          color: Colors.white,
                          width: screenWidth * 0.05,
                          height: screenWidth * 0.05,
                        ),
                      if (buttonIconAsset != null)
                        SizedBox(width: screenWidth * 0.03),
                      Text(
                        buttonText,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Bold',
                          color: Colors.white,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (infoText != null) ...[
                SizedBox(height: screenHeight * 0.03),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      infoIcon ?? Icons.info_outline,
                      size: screenWidth * 0.04,
                      color: Colors.grey[500],
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Text(
                      infoText!,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit',
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
