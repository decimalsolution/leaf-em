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
    barrierColor: Colors.black.withOpacity(0.4),
    barrierDismissible: true,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 300),
          tween: Tween(begin: 0.0, end: 1.0),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 30,
                      offset: Offset(0, 15),
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 15,
                      offset: Offset(0, 6),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                constraints: BoxConstraints(
                  maxWidth: screenWidth * 0.85,
                  minWidth: screenWidth * 0.8,
                ),
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Close button
                      Align(
                        alignment: Alignment.topRight,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 6),

                      // Compact Icon
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.mediumGreen.withOpacity(0.15),
                              AppColors.mediumGreen.withOpacity(0.08),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.local_florist_rounded,
                          color: AppColors.mediumGreen,
                          size: 28,
                        ),
                      ),

                      SizedBox(height: 16),

                      // Compact Title
                      Text(
                        "Select Service Type",
                        style: TextStyle(
                          fontFamily: 'Outfit-Bold',
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: Colors.black87,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 6),

                      // Compact Subtitle
                      Text(
                        "Choose the type of service you want.\nYou can always change this later!",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 20),

                      // Service options with improved design
                      _buildServiceOption(
                        context: context,
                        label:
                            type == 'potted' ? "Indoor Potted" : "Outdoor Bed",
                        icon:
                            type == 'potted'
                                ? Icons.home_rounded
                                : Icons.yard_rounded,
                        isPrimary: true,
                        isDisabled: disableFirstOption,
                        disabledMessage:
                            'This sitter does not provide any '
                            '${type == 'potted' ? 'indoor potted' : 'outdoor garden'} service.',
                        onTap: () {
                          if (!disableFirstOption) {
                            Navigator.of(context).pop();
                            onIndoorPressed();
                          }
                        },
                      ),

                      SizedBox(height: 12),

                      _buildServiceOption(
                        context: context,
                        label:
                            type == 'potted'
                                ? "Outdoor Potted"
                                : "Outdoor Garden",
                        icon:
                            type == 'potted'
                                ? Icons.park_rounded
                                : Icons.fence_rounded,
                        isPrimary: false,
                        isDisabled: disableSecondOption,
                        disabledMessage:
                            'This sitter does not provide any '
                            '${type == 'potted' ? 'outdoor potted' : 'outdoor fence'} service.',
                        onTap: () {
                          if (!disableSecondOption) {
                            Navigator.of(context).pop();
                            onOutdoorPressed();
                          }
                        },
                      ),

                      SizedBox(height: 6),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

Widget _buildServiceOption({
  required BuildContext context,
  required String label,
  required IconData icon,
  required bool isPrimary,
  required bool isDisabled,
  required String disabledMessage,
  required VoidCallback onTap,
}) {
  return TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 200),
    tween: Tween(begin: 1.0, end: 1.0),
    builder: (context, scale, child) {
      return GestureDetector(
        onTapDown: (_) {},
        onTapUp: (_) {},
        onTapCancel: () {},
        onTap: () {
          if (isDisabled) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(disabledMessage),
                duration: Duration(seconds: 2),
                backgroundColor: Colors.grey[700],
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: EdgeInsets.all(16),
              ),
            );
          } else {
            onTap();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient:
                isDisabled
                    ? null
                    : isPrimary
                    ? LinearGradient(
                      colors: [
                        AppColors.mediumGreen,
                        AppColors.mediumGreen.withOpacity(0.9),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                    : null,
            color:
                isDisabled
                    ? Colors.grey[100]
                    : !isPrimary
                    ? Colors.white
                    : null,
            border:
                isDisabled
                    ? Border.all(color: Colors.grey[300]!, width: 1.5)
                    : !isPrimary
                    ? Border.all(color: AppColors.mediumGreen, width: 2)
                    : null,
            borderRadius: BorderRadius.circular(16),
            boxShadow:
                isDisabled
                    ? []
                    : [
                      BoxShadow(
                        color:
                            isPrimary
                                ? AppColors.mediumGreen.withOpacity(0.25)
                                : AppColors.mediumGreen.withOpacity(0.1),
                        blurRadius: isPrimary ? 12 : 6,
                        offset: Offset(0, isPrimary ? 6 : 3),
                        spreadRadius: 0,
                      ),
                    ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color:
                      isDisabled
                          ? Colors.grey[300]
                          : isPrimary
                          ? Colors.white.withOpacity(0.2)
                          : AppColors.mediumGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color:
                      isDisabled
                          ? Colors.grey[500]
                          : isPrimary
                          ? Colors.white
                          : AppColors.mediumGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color:
                        isDisabled
                            ? Colors.grey[500]
                            : isPrimary
                            ? Colors.white
                            : AppColors.mediumGreen,
                    fontSize: 14,
                    fontFamily: 'Outfit-Bold',
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
