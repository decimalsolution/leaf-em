import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/sitter-pages/onboarding/sitter-onboarding.dart';
import 'package:leaf_em/widgets/plant-parent-section.dart';
import 'package:leaf_em/widgets/plant-sitter-section.dart';

class Homescreen extends StatefulWidget {
  final Function(bool) onUserTypeChanged;
  const Homescreen({super.key, required this.onUserTypeChanged});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  bool isPlantSitter = false;

  void navigateToFlow() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SitterOnboarding()),
    );

    if (result == true) {
      setState(() {
        isPlantSitter = true;
      });
      widget.onUserTypeChanged(isPlantSitter);
    }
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
                        child: const Icon(
                          Icons.person,
                          size: 45,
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
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: size.height * 0.003),
                          Text(
                            'Abdul Rehman',
                            style: TextStyle(
                              fontSize: size.width * 0.06,
                              fontWeight: FontWeight.w900,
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
                          color: Colors.black,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.03),
                  Container(
                    width: size.width * 0.7,
                    height: size.height * 0.07,
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.green[900],
                      borderRadius: BorderRadius.circular(12),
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
          if (text == 'Plant Sitter') {
            navigateToFlow();
          } else {
            setState(() {
              isPlantSitter = false;
            });
            widget.onUserTypeChanged(isPlantSitter);
          }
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
              fontWeight: FontWeight.w400,
              fontFamily: 'Montserrat',
              fontSize: 18,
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
