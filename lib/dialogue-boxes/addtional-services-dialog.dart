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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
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
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 40,
                      offset: Offset(0, 20),
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                constraints: BoxConstraints(
                  maxWidth: screenWidth * 0.85,
                  minWidth: screenWidth * 0.8,
                ),
                child: Padding(
                  padding: EdgeInsets.all(24),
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
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 8),

                      // Icon with improved styling
                      Container(
                        width: 80,
                        height: 80,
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
                          size: 36,
                        ),
                      ),

                      SizedBox(height: 24),

                      // Title with improved typography
                      Text(
                        "Select Service Type",
                        style: TextStyle(
                          fontFamily: 'Outfit-Bold',
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                          color: Colors.black87,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 8),

                      // Subtitle with better color and spacing
                      Text(
                        "Choose the type of service you want.\nYou can always change this later!",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          color: Colors.grey[600],
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 32),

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

                      SizedBox(height: 16),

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

                      SizedBox(height: 8),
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
            borderRadius: BorderRadius.circular(20),
            boxShadow:
                isDisabled
                    ? []
                    : [
                      BoxShadow(
                        color:
                            isPrimary
                                ? AppColors.mediumGreen.withOpacity(0.25)
                                : AppColors.mediumGreen.withOpacity(0.1),
                        blurRadius: isPrimary ? 16 : 8,
                        offset: Offset(0, isPrimary ? 8 : 4),
                        spreadRadius: 0,
                      ),
                    ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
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
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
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
                    fontSize: 16,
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
