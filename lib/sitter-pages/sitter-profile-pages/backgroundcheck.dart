import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class Backgroundcheck extends StatefulWidget {
  const Backgroundcheck({super.key});

  @override
  State<Backgroundcheck> createState() => _BackgroundcheckState();
}

class _BackgroundcheckState extends State<Backgroundcheck>
    with TickerProviderStateMixin {
  bool isbackgroundCheckCompleted = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.arrow_back_ios, color: AppColors.cream, size: 18),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Background Check',
          style: TextStyle(
            fontSize: 20,
            color: AppColors.cream,
            fontFamily: 'Unbounded-Bold',
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              children: [
                SizedBox(height: screenHeight * 0.02),

                // Main Status Card
                _buildStatusCard(screenWidth, screenHeight),

                SizedBox(height: screenHeight * 0.03),

                // Information Cards
                if (!isbackgroundCheckCompleted) ...[
                  _buildInfoCard(screenWidth, screenHeight),
                  SizedBox(height: screenHeight * 0.02),
                  _buildRequirementsCard(screenWidth, screenHeight),
                  SizedBox(height: screenHeight * 0.02),
                  _buildSecurityCard(screenWidth, screenHeight),
                ],

                SizedBox(height: screenHeight * 0.04),

                // Action Button
                if (!isbackgroundCheckCompleted)
                  _buildActionButton(screenWidth, screenHeight),

                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(double screenWidth, double screenHeight) {
    if (isbackgroundCheckCompleted) {
      return _buildCompletedStatusCard(screenWidth, screenHeight);
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.06),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGray.withOpacity(0.08),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Status Icon
          Container(
            width: screenWidth * 0.2,
            height: screenWidth * 0.2,
            decoration: BoxDecoration(
              color: AppColors.coral.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.security,
              size: screenWidth * 0.1,
              color: AppColors.coral,
            ),
          ),

          SizedBox(height: screenHeight * 0.02),

          // Status Title
          Text(
            'Background Check Required',
            style: TextStyle(
              fontSize: 22,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.darkGreen,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: screenHeight * 0.015),

          // Status Description
          Text(
            'Complete your background check to start accepting appointments.',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.gray,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedStatusCard(double screenWidth, double screenHeight) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.06),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.mediumGreen.withOpacity(0.1),
            AppColors.lightGreen.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.mediumGreen.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mediumGreen.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Success Animation Container
          Container(
            width: screenWidth * 0.25,
            height: screenWidth * 0.25,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.mediumGreen, AppColors.lightGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.mediumGreen.withOpacity(0.3),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.verified_user_rounded,
              size: screenWidth * 0.12,
              color: Colors.white,
            ),
          ),

          SizedBox(height: screenHeight * 0.025),

          // Success Title
          Text(
            'Background Check Complete!',
            style: TextStyle(
              fontSize: 24,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.darkGreen,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: screenHeight * 0.015),

          // Success Description
          Text(
            'Congratulations! You\'re now verified and eligible to accept appointments.',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.gray,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: screenHeight * 0.02),

          // Verification Badge
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.06,
              vertical: screenHeight * 0.012,
            ),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mediumGreen.withOpacity(0.3),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text(
                  'VERIFIED SITTER',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Bold',
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: screenHeight * 0.02),

          // Additional Info
          Container(
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.mediumGreen,
                  size: 20,
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Text(
                    "You can now start earning with Leaf'Em and help plant parents care for their green babies.",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.darkGreen,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(double screenWidth, double screenHeight) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGray.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.info_outline,
                  color: AppColors.mediumGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                'Why Background Checks?',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
          Text(
            'For everyone\'s peace of mind, all sitters need to complete a background check. This helps us maintain a safe and trusted community for all plant parents and their green babies.',
            style: TextStyle(
              fontSize: 15,
              fontFamily: 'Outfit-Regular',
              color: AppColors.gray,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementsCard(double screenWidth, double screenHeight) {
    final requirements = [
      'Identity verification',
      'Criminal history review',
      'Address confirmation',
      'Reference validation',
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGray.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.sage.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.checklist, color: AppColors.sage, size: 20),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                'What\'s Included',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
          _buildRequirementItem(
            'Identity verification',
            screenWidth,
            screenHeight,
          ),
          _buildRequirementItem(
            'Criminal history review',
            screenWidth,
            screenHeight,
          ),
          _buildRequirementItem(
            'Address confirmation',
            screenWidth,
            screenHeight,
          ),
          _buildRequirementItem(
            'Reference validation',
            screenWidth,
            screenHeight,
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard(double screenWidth, double screenHeight) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.coral.withOpacity(0.05),
            AppColors.darkGreen.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coral.withOpacity(0.1), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.coral.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.shield, color: AppColors.coral, size: 24),
          ),
          SizedBox(width: screenWidth * 0.04),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secure & Confidential',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Your information is encrypted and securely processed by our trusted partner.',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.gray,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(
    String requirement,
    double screenWidth,
    double screenHeight,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: screenHeight * 0.01),
      child: Row(
        children: [
          Icon(Icons.check, color: AppColors.mediumGreen, size: 18),
          SizedBox(width: screenWidth * 0.03),
          Text(
            requirement,
            style: TextStyle(
              fontSize: 15,
              fontFamily: 'Outfit-Regular',
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(double screenWidth, double screenHeight) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.coral.withOpacity(0.2),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: CustomButton(
        text: 'START BACKGROUND CHECK',
        backgroundColor: AppColors.coral,
        textColor: AppColors.cream,
        height: 56,
        borderRadius: 12,
        onPressed: () {
          // TODO: Implement background check process
          // For demo purposes, let's simulate completion
          setState(() {
            isbackgroundCheckCompleted = true;
          });
        },
      ),
    );
  }
}
