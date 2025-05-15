// ignore: file_names
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_svg/flutter_svg.dart';

class ButtonCards extends StatelessWidget {
  final String title;
  final String imagePath;
  final Color backgroundColor;
  final bool showNumber;
  final String? number;

  const ButtonCards({
    required this.title,
    required this.imagePath,
    required this.backgroundColor,
    this.showNumber = false,
    this.number,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Card(
      elevation: screenHeight * 0.01,
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
          color: backgroundColor,
        ),
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: screenHeight * 0.005),
                if (showNumber)
                  Text(
                    number ?? '00',
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit-Medium',
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
            SvgPicture.asset(
              imagePath,
              width: screenWidth * 0.1,
              height: screenHeight * 0.04,
              fit: BoxFit.contain,
              colorFilter: ColorFilter.mode(
                Colors.white.withOpacity(0.8),
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
