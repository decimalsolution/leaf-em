import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ButtonCards extends StatelessWidget {
  final String title;
  final String imagePath;
  final Color backgroundColor;
  final bool showNumber;

  const ButtonCards({
    required this.title,
    required this.imagePath,
    required this.backgroundColor,
    this.showNumber = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Card(
      elevation: screenHeight * 0.01,
      color: AppColors.primaryButton,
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
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: screenHeight * 0.005),
                if (showNumber)
                  Text(
                    '00',
                    style: TextStyle(
                      fontSize: 36,
                      fontFamily: 'Outfit-Medium',
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
            SvgPicture.asset(
              imagePath,
              width: screenWidth * 0.2,
              height: screenHeight * 0.1,
              fit: BoxFit.contain,
              colorFilter: ColorFilter.mode(
                Colors.white.withOpacity(0.8),
                BlendMode.srcIn,
              ),
              // errorBuilder: (context, error, stackTrace) {
              //   return Icon(
              //     CupertinoIcons.calendar,
              //     size: screenWidth * 0.25,
              //     color: Colors.white,
              //   );
              // },
            ),
            // Image.asset(
            //   imagePath,
            //   width: screenWidth * 0.2,
            //   height: screenHeight * 0.1,
            //   fit: BoxFit.contain,
            //   errorBuilder: (context, error, stackTrace) {
            //     return Icon(
            //       CupertinoIcons.calendar,
            //       size: screenWidth * 0.25,
            //       color: Colors.white,
            //     );
            //   },
            // ),
          ],
        ),
      ),
    );
  }
}
