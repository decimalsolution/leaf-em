import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/notifications.dart';
import 'package:leaf_em/widgets/plant-parent-section.dart';
import 'package:leaf_em/widgets/plant-sitter-section.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Homescreen extends StatefulWidget {
  final Function(bool) onUserTypeChanged;
  final Function(int) onTabChange;
  final bool initialIsPlantSitter;
  Homescreen({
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

  @override
  void initState() {
    super.initState();
    _loadScore();
    isPlantSitter = widget.initialIsPlantSitter;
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
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          SafeArea(
            maintainBottomViewPadding: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                // crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: screenWidth * 0.08,
                        backgroundColor: Colors.grey,
                        child: Icon(
                          Icons.person,
                          size: screenWidth * 0.1,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi 🌿',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Regular',
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGray,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.003),
                          Text(
                            'Abdul Rehman',
                            style: TextStyle(
                              fontFamily: 'Unbounded-Bold',
                              fontSize: 18,
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                      const Expanded(child: SizedBox()),
                      IconButton(
                        icon: SvgPicture.asset(
                          'assets/icons/Bell.svg',
                          height: screenHeight * 0.049,
                          color: AppColors.navy,
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const Notifications(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  Container(
                    width: screenWidth * 0.7,
                    height: screenHeight * 0.075,
                    margin: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.07,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen,
                      borderRadius: BorderRadius.circular(screenWidth * 0.04),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton(
                          'Plant Parent',
                          !isPlantSitter,
                          context,
                        ),
                        _buildTabButton('Plant Sitter', isPlantSitter, context),
                      ],
                    ),
                  ),
                  SizedBox(height: screenWidth * 0.02),
                  isPlantSitter
                      ? _buildPlantSitterSection(context)
                      : _buildPlantParentSection(context),
                ],
              ),
            ),
          ),
        ],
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
        child: Container(
          margin: EdgeInsets.all(screenWidth * 0.015),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white,
              fontFamily: 'Outfit-Thin',
              fontWeight: FontWeight.w900,
              fontSize: 16,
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
    return PlantSitterSection(score: _quizScore ?? 0.0);
  }
}
