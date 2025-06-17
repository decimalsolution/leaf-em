import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/screens/notifications.dart';
import 'package:leaf_em/tab-pages/plant-parent-section.dart';
import 'package:leaf_em/tab-pages/plant-sitter-section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile-info.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/parent-profile-info.dart';
import 'package:leaf_em/widgets/appointment_card.dart';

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
  double? _quizScore;
  bool isPlantSitter = true;
  bool wasInitiallyParent = false;

  @override
  void initState() {
    super.initState();
    _loadScore();
    isPlantSitter = widget.initialIsPlantSitter;
    wasInitiallyParent = !widget.initialIsPlantSitter;
  }

  Future<void> _loadScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _quizScore = prefs.getDouble('test_score') ?? 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return PopScope(
      canPop: false,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            SafeArea(
              maintainBottomViewPadding: true,
              child: BlocBuilder<UserBloc, UserState>(
                builder: (context, state) {
                  User? user;
                  if (state is UserLoaded) {
                    user = state.user;
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    padding: EdgeInsets.all(screenWidth * 0.05),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        BlocBuilder<UserBloc, UserState>(
                          builder: (context, state) {
                            User? user;
                            if (state is UserLoaded) {
                              user = state.user;
                            }
                            final String apiBase = apiBaseUrl.replaceFirst(
                              '/api',
                              '',
                            );
                            return Row(
                              children: [
                                CircleAvatar(
                                  radius: screenWidth * 0.08,
                                  backgroundColor: Colors.grey,
                                  child:
                                      (user != null &&
                                              user.profileImageId != null &&
                                              user
                                                  .profileImageId!
                                                  .link
                                                  .isNotEmpty)
                                          ? ClipOval(
                                            child: Image.network(
                                              '$apiBase${user.profileImageId!.link}',
                                              width: screenWidth * 0.16,
                                              height: screenWidth * 0.16,
                                              fit: BoxFit.cover,
                                              errorBuilder: (
                                                context,
                                                error,
                                                stackTrace,
                                              ) {
                                                return Image.asset(
                                                  'assets/images/profile.png',
                                                  width: screenWidth * 0.16,
                                                  height: screenWidth * 0.16,
                                                  fit: BoxFit.cover,
                                                );
                                              },
                                            ),
                                          )
                                          : Image.asset(
                                            'assets/images/profile.png',
                                            width: screenWidth * 0.16,
                                            height: screenWidth * 0.16,
                                            fit: BoxFit.cover,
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
                                IconButton(
                                  icon: SvgPicture.asset(
                                    'assets/icons/Bell.svg',
                                    height: screenHeight * 0.04,
                                    color: AppColors.darkGreen,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder:
                                            (context) => const Notifications(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        Text(
                          "Welcome to Leaf'Em!",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        if (isPlantSitter)
                          Text(
                            "As a Plant Sitter, you can help others care for their plants.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.darkGreen,
                            ),
                          ),
                        if (!isPlantSitter)
                          Text(
                            "We are here to help you with your plant care needs.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.darkGreen,
                            ),
                          ),
                        SizedBox(height: screenHeight * 0.02),
                        Container(
                          width: screenWidth * 0.85,
                          height: screenHeight * 0.08,
                          margin: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.075,
                          ),
                          padding: EdgeInsets.all(screenWidth * 0.01),
                          decoration: BoxDecoration(
                            color: AppColors.neutralBeige,
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.045,
                            ),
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
                              _buildTabButton(
                                'Plant Parent',
                                !isPlantSitter,
                                context,
                              ),
                              _buildTabButton(
                                'Plant Sitter',
                                isPlantSitter,
                                context,
                              ),
                            ],
                          ),
                        ),
                        isPlantSitter
                            ? _buildPlantSitterSection(context)
                            : _buildPlantParentSection(context),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String text, bool isSelected, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isPlantSitter = (text == 'Plant Sitter');
          });
          widget.onUserTypeChanged(isPlantSitter);
        },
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

  Widget _buildPlantParentSection(BuildContext context) {
    return PlantParentSection(onTabChange: widget.onTabChange, userType: '');
  }

  Widget _buildPlantSitterSection(BuildContext context) {
    return PlantSitterSection(
      score: _quizScore ?? 0.0,
      isParentViewingSitterSide: wasInitiallyParent && isPlantSitter,
    );
  }
}
