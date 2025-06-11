import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

void showAdditionalServicesDialog(
  BuildContext context, {
  required String type,
  required bool disableFirstOption,
  required bool disableSecondOption,
  required VoidCallback onIndoorPressed,
  required VoidCallback onOutdoorPressed,
}) {
  final screenWidth = MediaQuery.of(context).size.width;
  final screenHeight = MediaQuery.of(context).size.height;

  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.25),
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 16,
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, Colors.green[50]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: screenWidth * 0.06,
              right: screenWidth * 0.06,
              top: screenHeight * 0.01,
              bottom: screenHeight * 0.02,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      size: screenWidth * 0.065,
                      color: Colors.grey[600],
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.mediumGreen.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Icon(
                    Icons.local_florist_rounded,
                    color: AppColors.mediumGreen,
                    size: 38,
                  ),
                ),
                SizedBox(height: screenHeight * 0.018),
                Text(
                  "Select Service Type",
                  style: const TextStyle(
                    fontFamily: 'Outfit-Bold',
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.008),
                Text(
                  "Choose the type of service you want. You can always change this later!",
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.025),
                Divider(thickness: 1, color: Colors.grey[200]),
                SizedBox(height: screenHeight * 0.025),
                SizedBox(
                  width: double.infinity,
                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 120),
                    tween: Tween(begin: 1.0, end: 1.0),
                    builder: (context, scale, child) {
                      return GestureDetector(
                        onTapDown: (_) => {}, // For future scale effect
                        onTapUp: (_) => {},
                        onTapCancel: () => {},
                        onTap: () {
                          if (disableFirstOption) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'This sitter does not provide any '
                                  '${type == 'potted' ? 'indoor potted' : 'outdoor garden'} service.',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          } else {
                            Navigator.of(context).pop();
                            onIndoorPressed();
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          curve: Curves.easeInOut,
                          transform: Matrix4.identity()..scale(scale),
                          decoration: BoxDecoration(
                            gradient:
                                disableFirstOption
                                    ? LinearGradient(
                                      colors: [
                                        Colors.grey[400]!,
                                        Colors.grey[500]!,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                    : LinearGradient(
                                      colors: [
                                        AppColors.mediumGreen,
                                        AppColors.mediumGreen.withOpacity(0.85),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mediumGreen.withOpacity(0.18),
                                blurRadius: 12,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(7),
                                child: Icon(
                                  type == 'potted'
                                      ? Icons.home_rounded
                                      : Icons.yard,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                type == 'potted'
                                    ? "INDOOR POTTED"
                                    : "OUTDOOR BED",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Bold',
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: screenHeight * 0.018),
                SizedBox(
                  width: double.infinity,
                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 120),
                    tween: Tween(begin: 1.0, end: 1.0),
                    builder: (context, scale, child) {
                      return GestureDetector(
                        onTapDown: (_) => {}, // For future scale effect
                        onTapUp: (_) => {},
                        onTapCancel: () => {},
                        onTap: () {
                          if (disableSecondOption) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'This sitter does not provide any '
                                  '${type == 'potted' ? 'outdoor potted' : 'outdoor fence'} service.',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          } else {
                            Navigator.of(context).pop();
                            onOutdoorPressed();
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          curve: Curves.easeInOut,
                          transform: Matrix4.identity()..scale(scale),
                          decoration: BoxDecoration(
                            color:
                                disableSecondOption
                                    ? Colors.grey[400]!.withOpacity(0.18)
                                    : AppColors.mediumGreen.withOpacity(0.08),
                            border:
                                disableSecondOption
                                    ? Border.all(
                                      color: Colors.grey[400]!,
                                      width: 2,
                                    )
                                    : Border.all(
                                      color: AppColors.mediumGreen,
                                      width: 2,
                                    ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color:
                                      disableSecondOption
                                          ? Colors.grey[400]!.withOpacity(0.18)
                                          : AppColors.mediumGreen.withOpacity(
                                            0.13,
                                          ),
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(7),
                                child: Icon(
                                  type == 'potted'
                                      ? Icons.park_rounded
                                      : Icons.fence,
                                  color:
                                      disableSecondOption
                                          ? Colors.grey[400]!
                                          : AppColors.mediumGreen,
                                  size: 22,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                type == 'potted'
                                    ? "OUTDOOR POTTED"
                                    : "OUTDOOR GARDEN",
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Bold',
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
              ],
            ),
          ),
        ),
      );
    },
  );
}
