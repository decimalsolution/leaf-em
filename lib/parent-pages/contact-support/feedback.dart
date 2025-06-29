import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/services/appointment_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  _FeedbackScreenState createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  TextEditingController subjectController = TextEditingController();
  TextEditingController messageController = TextEditingController();
  String? _subjectError;
  String? _messageError;
  String? _ratingError;
  int selectedRating = 0;
  bool _isSubmitting = false;
  final AppointmentService _appointmentService = AppointmentService();

  @override
  void initState() {
    super.initState();
    subjectController.addListener(_validateSubject);
    messageController.addListener(_validateMessage);
  }

  @override
  void dispose() {
    subjectController.dispose();
    messageController.dispose();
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

  void _validateRating() {
    setState(() {
      if (selectedRating == 0) {
        _ratingError = 'Please select a rating';
      } else {
        _ratingError = null;
      }
    });
  }

  bool _validateForm() {
    _validateSubject();
    _validateMessage();
    _validateRating();
    return _subjectError == null &&
        _messageError == null &&
        _ratingError == null &&
        selectedRating > 0 &&
        subjectController.text.trim().isNotEmpty &&
        messageController.text.trim().isNotEmpty;
  }

  Future<void> _submitFeedback() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final result = await _appointmentService.submitFeedback(
        rating: selectedRating,
        review: messageController.text.trim(),
        subject: subjectController.text.trim(),
      );

      setState(() {
        _isSubmitting = false;
      });

      if (result['success'] == true) {
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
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
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result['message'] ?? 'Failed to submit feedback',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Outfit-Medium',
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'An error occurred: ${e.toString()}',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Outfit-Medium',
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  Widget _buildRatingStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedRating = index + 1;
              _ratingError = null; // Clear error when rating is selected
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
          if (_ratingError != null) ...[
            SizedBox(height: screenHeight * 0.01),
            Center(
              child: Text(
                _ratingError!,
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 12,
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
              text: _isSubmitting ? 'SUBMITTING...' : 'SUBMIT FEEDBACK',
              onPressed: _isSubmitting ? null : _submitFeedback,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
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
    );
  }
}
