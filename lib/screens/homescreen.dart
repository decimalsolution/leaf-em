import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/plant-parent-section.dart';
import 'package:leaf_em/widgets/plant-sitter-section.dart';

class Homescreen extends StatefulWidget {
  final Function(bool) onUserTypeChanged;
  final bool initialIsPlantSitter;
  const Homescreen({
    super.key,
    required this.onUserTypeChanged,
    this.initialIsPlantSitter = false,
  });

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  late bool isPlantSitter;

  @override
  void initState() {
    super.initState();
    isPlantSitter = widget.initialIsPlantSitter;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          SafeArea(
            maintainBottomViewPadding: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: size.width * 0.09,
                        backgroundColor: Colors.grey,
                        child: Icon(
                          Icons.person,
                          size: size.width * 0.1,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: size.width * 0.04),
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
                          SizedBox(height: size.height * 0.003),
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
                          height: size.height * 0.049,
                          // ignore: deprecated_member_use
                          color: AppColors.navy,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.03),
                  Container(
                    width: size.width * 0.7,
                    height: size.height * 0.075,
                    margin: EdgeInsets.symmetric(horizontal: size.width * 0.07),
                    decoration: BoxDecoration(
                      color: AppColors.darkGreen,
                      borderRadius: BorderRadius.circular(size.width * 0.04),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton('Plant Parent', !isPlantSitter),
                        _buildTabButton('Plant Sitter', isPlantSitter),
                      ],
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  isPlantSitter
                      ? _buildPlantSitterSection(size)
                      : _buildPlantParentSection(size),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String text, bool isSelected) {
    final size = MediaQuery.of(context).size;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            if (text == 'Plant Sitter') {
              isPlantSitter = true;
            } else {
              isPlantSitter = false;
            }
          });
          widget.onUserTypeChanged(isPlantSitter);
        },
        child: Container(
          margin: EdgeInsets.all(size.width * 0.015),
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

  Widget _buildPlantParentSection(Size size) {
    return const PlantParentSection();
  }

  Widget _buildPlantSitterSection(Size size) {
    return PlantSitterSection();
  }
}
