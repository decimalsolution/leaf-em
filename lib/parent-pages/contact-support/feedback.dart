import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/utils/validators.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  _FeedbackScreenState createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen>
    with TickerProviderStateMixin {
  TextEditingController subjectController = TextEditingController();
  TextEditingController messageController = TextEditingController();
  String? _subjectError;
  String? _messageError;
  int selectedRating = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    subjectController.addListener(_validateSubject);
    messageController.addListener(_validateMessage);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    subjectController.dispose();
    messageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _validateSubject() {
    setState(() {
      _subjectError = Validators.validateFeedbackSubject(
        subjectController.text,
      );
    });
  }

  void _validateMessage() {
    setState(() {
      _messageError = Validators.validateFeedbackMessage(
        messageController.text,
      );
    });
  }

  bool _validateForm() {
    _validateSubject();
    _validateMessage();
    return _subjectError == null && _messageError == null;
  }

  Widget _buildRatingStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedRating = index + 1;
            });
            HapticFeedback.lightImpact();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              index < selectedRating ? Icons.star : Icons.star_border,
              color:
                  index < selectedRating ? Colors.amber : Colors.grey.shade400,
              size: 32,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHeaderSection(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.035),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFFE8F5E8), const Color(0xFFF0F9F0)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.feedback_outlined,
              size: 32,
              color: AppColors.mediumGreen,
            ),
          ),
          SizedBox(height: screenHeight * 0.015),
          Text(
            "We'd love to hear from you!",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit-Bold',
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            "Your feedback helps us grow and improve",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.neutralGray,
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingSection(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star_rate, color: Colors.amber, size: 24),
              SizedBox(width: 8),
              Text(
                "Rate your experience",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
          _buildRatingStars(),
          if (selectedRating > 0) ...[
            SizedBox(height: screenHeight * 0.01),
            Center(
              child: Text(
                _getRatingText(selectedRating),
                style: TextStyle(
                  color: AppColors.mediumGreen,
                  fontSize: 14,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return "We're sorry to hear that";
      case 2:
        return "We'll do better";
      case 3:
        return "Thank you for your feedback";
      case 4:
        return "Great! We're glad you liked it";
      case 5:
        return "Awesome! Thank you so much";
      default:
        return "";
    }
  }

  Widget _buildFormSection(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.subject, color: AppColors.mediumGreen, size: 20),
              SizedBox(width: 8),
              Text(
                "Subject",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          CustomTextInput(
            placeholder: "What's on your mind?",
            maxLines: 1,
            controller: subjectController,
            keyboardType: TextInputType.text,
            hasError: _subjectError != null,
            errorText: _subjectError,
            inputFormatters: [LengthLimitingTextInputFormatter(30)],
            onChanged: (value) {
              if (_subjectError != null) {
                setState(() {
                  _subjectError = null;
                });
              }
            },
          ),
          SizedBox(height: screenHeight * 0.025),
          Row(
            children: [
              Icon(Icons.message, color: AppColors.mediumGreen, size: 20),
              SizedBox(width: 8),
              Text(
                "Message",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          CustomTextInput(
            placeholder: 'Share your thoughts, suggestions, or concerns...',
            keyboardType: TextInputType.multiline,
            maxLines: 5,
            controller: messageController,
            hasError: _messageError != null,
            errorText: _messageError,
            onChanged: (value) {
              if (_messageError != null) {
                setState(() {
                  _messageError = null;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FDF8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),

            child: Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.darkGreen,
              size: 18,
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "Feedback",
          style: TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w900,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        titleSpacing: screenWidth * -0.03,
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(screenWidth * 0.04),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: CustomButton(
              text: 'SUBMIT FEEDBACK',
              onPressed: () {
                if (_validateForm()) {
                  HapticFeedback.mediumImpact();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Thank you! Feedback submitted successfully",
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Outfit-Medium',
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: AppColors.mediumGreen,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      margin: EdgeInsets.all(16),
                    ),
                  );
                }
              },
            ),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderSection(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.025),
                _buildRatingSection(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.025),
                _buildFormSection(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
