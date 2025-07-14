import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/user.dart';

// Modern Sitter List
class ModernSitterList extends StatelessWidget {
  final List<User> sitters;
  final bool isSittersLoading;
  final String? sittersError;
  final double screenWidth;
  final double screenHeight;
  final void Function(User) onViewProfile;
  final void Function(User) onSendRequest;

  const ModernSitterList({
    super.key,
    required this.sitters,
    required this.isSittersLoading,
    required this.sittersError,
    required this.screenWidth,
    required this.screenHeight,
    required this.onViewProfile,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    if (isSittersLoading) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(screenHeight * 0.025), // Responsive padding
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.lightGreen.withOpacity(0.1),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: screenHeight * 0.06, // Responsive size
                height: screenHeight * 0.06, // Responsive size
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.lightGreen, AppColors.mediumGreen],
                  ),
                  shape: BoxShape.circle,
                ),
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
              SizedBox(height: screenHeight * 0.015), // Responsive spacing
              Text(
                'Finding amazing sitters...',
                style: TextStyle(
                  fontSize: screenHeight * 0.018, // Responsive font size
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-SemiBold',
                ),
              ),
            ],
          ),
        ),
      );
    } else if (sittersError != null) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(screenHeight * 0.02), // Responsive padding
          margin: EdgeInsets.all(screenWidth * 0.04), // Responsive margin
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.coral.withOpacity(0.1),
                AppColors.coral.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.coral.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: AppColors.coral,
                size: screenHeight * 0.05, // Responsive icon size
              ),
              SizedBox(height: screenHeight * 0.015), // Responsive spacing
              Text(
                'Oops! Something went wrong',
                style: TextStyle(
                  fontSize: screenHeight * 0.02, // Responsive font size
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
              SizedBox(height: screenHeight * 0.008), // Responsive spacing
              Text(
                sittersError!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenHeight * 0.016, // Responsive font size
                  color: AppColors.neutralGray,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ],
          ),
        ),
      );
    } else if (sitters.isEmpty) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(screenHeight * 0.02), // Responsive padding
          margin: EdgeInsets.all(screenWidth * 0.04), // Responsive margin
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.lightGreen.withOpacity(0.05),
                AppColors.mediumGreen.withOpacity(0.02),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.lightGreen.withOpacity(0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(
                  screenHeight * 0.015,
                ), // Responsive padding
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.search_off_rounded,
                  color: AppColors.mediumGreen,
                  size: screenHeight * 0.04, // Responsive icon size
                ),
              ),
              SizedBox(height: screenHeight * 0.015), // Responsive spacing
              Text(
                'No sitters found',
                style: TextStyle(
                  fontSize: screenHeight * 0.022, // Responsive font size
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
              SizedBox(height: screenHeight * 0.008), // Responsive spacing
              Text(
                'Try adjusting your filters or search terms',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenHeight * 0.016, // Responsive font size
                  color: AppColors.neutralGray,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: 16),
      itemCount: sitters.length,
      itemBuilder: (context, index) {
        final sitter = sitters[index];
        return ModernSitterCard(
          sitter: sitter,
          screenWidth: screenWidth,
          screenHeight: screenHeight,
          onViewProfile: () => onViewProfile(sitter),
          onSendRequest: () => onSendRequest(sitter),
        );
      },
    );
  }
}

// Modern Sitter Card
class ModernSitterCard extends StatelessWidget {
  final User sitter;
  final double screenWidth;
  final double screenHeight;
  final VoidCallback onViewProfile;
  final VoidCallback onSendRequest;

  const ModernSitterCard({
    super.key,
    required this.sitter,
    required this.screenWidth,
    required this.screenHeight,
    required this.onViewProfile,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top section with profile and basic info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Clean profile image
                CircleAvatar(
                  radius: screenWidth * 0.09,
                  backgroundImage: AssetImage('assets/images/profile.png'),
                ),
                SizedBox(width: screenWidth * 0.04),
                // Enhanced details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${sitter.firstName ?? ''} ${sitter.lastName ?? ''}"
                            .trim(),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit-Bold',
                          color: AppColors.darkGreen,
                          letterSpacing: 0.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: screenHeight * 0.008),
                      // Enhanced badges row
                      Row(
                        children: [
                          // Modern rating badge
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.amber.withOpacity(0.15),
                                  Colors.orange.withOpacity(0.1),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.amber.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  color: Colors.amber[700],
                                  size: 16,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "${sitter.avgRating?.toStringAsFixed(1) ?? 'N/A'}",
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    fontFamily: 'Outfit-Bold',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8),
                          // Experience badge
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.lightGreen.withOpacity(0.15),
                                  AppColors.mediumGreen.withOpacity(0.1),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.eco_rounded,
                                  color: AppColors.mediumGreen,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  sitter.experience != null
                                      ? "${sitter.experience} years experience"
                                      : "Experience varies",
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontFamily: 'Outfit-SemiBold',
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            // Enhanced action buttons
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.lightGreen.withOpacity(0.6),
                        width: 1.5,
                      ),
                    ),
                    child: OutlinedButton(
                      onPressed: onViewProfile,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkGreen,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 18,
                            color: AppColors.mediumGreen,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'View Profile',
                            style: TextStyle(
                              fontFamily: 'Outfit-SemiBold',
                              fontSize: 15,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryButton,
                          AppColors.primaryButton.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryButton.withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: onSendRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Send Request',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Outfit-SemiBold',
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
