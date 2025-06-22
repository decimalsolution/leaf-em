import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/submit-review.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/appointment_service.dart';

class WriteReviewScreen extends StatefulWidget {
  final String appointmentId;
  final String revieweeId;
  final String revieweeName;
  // final String subject;

  const WriteReviewScreen({
    super.key,
    required this.appointmentId,
    required this.revieweeId,
    required this.revieweeName,
    // required this.subject,
  });

  @override
  _WriteReviewScreenState createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen>
    with TickerProviderStateMixin {
  int _rating = 0;
  final TextEditingController _feedbackController = TextEditingController();
  String? _ratingError;
  String? _feedbackError;
  bool _isSubmitting = false;
  bool _isLoadingReview = true;
  bool _isReviewSubmitted = false;
  final AppointmentService _appointmentService = AppointmentService();

  // Animation controllers
  late AnimationController _ratingAnimationController;
  late AnimationController _starAnimationController;
  late List<AnimationController> _starControllers;
  late List<Animation<double>> _starScaleAnimations;
  late List<Animation<Color?>> _starColorAnimations;

  void _setRating(int rating) {
    setState(() {
      _rating = rating;
      _validateRating();
    });

    // Trigger rating animation
    _ratingAnimationController.forward().then((_) {
      _ratingAnimationController.reverse();
    });

    // Animate individual stars
    for (int i = 0; i < 5; i++) {
      if (i < rating) {
        _starControllers[i].forward();
      } else {
        _starControllers[i].reverse();
      }
    }
  }

  void _validateRating() {
    setState(() {
      if (_rating == 0) {
        _ratingError = 'Please select a rating';
      } else {
        _ratingError = null;
      }
    });
  }

  void _validateFeedback() {
    setState(() {
      if (_feedbackController.text.trim().isEmpty) {
        _feedbackError = 'Please provide your feedback';
      } else if (_feedbackController.text.trim().length < 10) {
        _feedbackError = 'Feedback must be at least 10 characters';
      } else if (_feedbackController.text.trim().length > 500) {
        _feedbackError = 'Feedback cannot exceed 500 characters';
      } else {
        _feedbackError = null;
      }
    });
  }

  bool _isFormValid() {
    return _ratingError == null &&
        _feedbackError == null &&
        _rating > 0 &&
        _feedbackController.text.trim().isNotEmpty;
  }

  void _submitReview() async {
    _validateRating();
    _validateFeedback();

    if (!_isFormValid()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final result = await _appointmentService.submitReview(
        widget.appointmentId,
        revieweeId: widget.revieweeId,
        rating: _rating,
        review: _feedbackController.text.trim(),
        subject: 'Sitter Review',
      );

      setState(() {
        _isSubmitting = false;
      });

      if (result['success'] == true) {
        // Show success dialog
        showDialog(
          context: context,
          builder:
              (context) => SubmitReview(
                appointmentId: widget.appointmentId,
                sitterName: widget.revieweeName,
              ),
        );
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to submit review'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _feedbackController.addListener(_validateFeedback);
    print("appointmentId: ${widget.appointmentId}");
    print("revieweeId: ${widget.revieweeId}");

    // Initialize animation controllers
    _ratingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _starAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    // Initialize individual star controllers and animations
    _starControllers = List.generate(
      5,
      (index) => AnimationController(
        duration: Duration(milliseconds: 150 + (index * 50)),
        vsync: this,
      ),
    );

    _starScaleAnimations =
        _starControllers.map((controller) {
          return Tween<double>(begin: 1.0, end: 1.2).animate(
            CurvedAnimation(parent: controller, curve: Curves.elasticOut),
          );
        }).toList();

    _starColorAnimations =
        _starControllers.map((controller) {
          return ColorTween(
            begin: Colors.grey[400],
            end: Colors.amber[600],
          ).animate(
            CurvedAnimation(parent: controller, curve: Curves.easeInOut),
          );
        }).toList();

    _fetchAndPrefillReview();
  }

  void _fetchAndPrefillReview() async {
    final result = await _appointmentService.fetchReview(
      appointmentId: widget.appointmentId,
      revieweeId: widget.revieweeId,
    );
    if (result['success'] == true && result['data'] != null) {
      final reviewData = result['data'];
      if (mounted) {
        setState(() {
          _rating = reviewData['rating'] ?? 0;
          _feedbackController.text = reviewData['review'] ?? '';
          _isSubmitting =
              false; // disables editing and submit if you want to lock
          _isLoadingReview = false;
          _isReviewSubmitted = true;
        });

        // Animate existing rating
        for (int i = 0; i < _rating; i++) {
          _starControllers[i].forward();
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoadingReview = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _ratingAnimationController.dispose();
    _starAnimationController.dispose();
    for (var controller in _starControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _buildProfileSection(double screenWidth, double screenHeight) {
    return Column(
      children: [
        Container(
          width: screenWidth * 0.25,
          height: screenWidth * 0.25,
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/profile.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
        SizedBox(height: screenHeight * 0.02),
        Text(
          'How was your experience with',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-Regular',
            color: AppColors.gray,
          ),
        ),
        SizedBox(height: 4),
        Text(
          widget.revieweeName,
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Outfit-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedStar(int index, double screenWidth) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _starScaleAnimations[index],
        _starColorAnimations[index],
      ]),
      builder: (context, child) {
        return Transform.scale(
          scale: _starScaleAnimations[index].value,
          child: GestureDetector(
            onTap: _isSubmitting ? null : () => _setRating(index + 1),
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Icon(
                index < _rating
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color:
                    _ratingError != null
                        ? AppColors.coral
                        : index < _rating
                        ? _starColorAnimations[index].value ?? Colors.amber[600]
                        : Colors.grey[400],
                size: screenWidth * 0.08,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRatingSection(double screenWidth) {
    return AnimatedBuilder(
      animation: _ratingAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_ratingAnimationController.value * 0.05),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return _buildAnimatedStar(index, screenWidth);
                }),
              ),
              if (_ratingError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _ratingError!,
                    style: TextStyle(
                      color: AppColors.coral,
                      fontSize: 14,
                      fontFamily: 'Outfit-Regular',
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedbackSection(double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Share your detailed feedback',
          style: TextStyle(
            fontFamily: 'Outfit-SemiBold',
            fontSize: 16,
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Help others by describing your experience',
          style: TextStyle(
            fontFamily: 'Outfit-Regular',
            fontSize: 14,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _feedbackController,
          maxLines: 6,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 15,
            fontFamily: 'Outfit-Regular',
            height: 1.5,
          ),
          decoration: InputDecoration(
            hintText: 'Write your review here...',
            hintStyle: TextStyle(
              color: Colors.grey[500],
              fontSize: 15,
              fontFamily: 'Outfit-Regular',
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color:
                    _feedbackError != null
                        ? AppColors.coral
                        : Colors.grey[300]!,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color:
                    _feedbackError != null
                        ? AppColors.coral
                        : AppColors.mediumGreen,
                width: 2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color:
                    _feedbackError != null
                        ? AppColors.coral
                        : Colors.grey[300]!,
                width: 1,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.coral, width: 1),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          enabled: !_isSubmitting,
        ),
        if (_feedbackError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _feedbackError!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          '${_feedbackController.text.length}/500 characters',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
            fontFamily: 'Outfit-Regular',
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        titleSpacing: 0,
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: AppColors.darkGreen,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          'Write a Review',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black12,
      ),
      body:
          _isLoadingReview
              ? const Center(child: CircularProgressIndicator())
              : GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Section
                        Center(
                          child: _buildProfileSection(
                            screenWidth,
                            screenHeight,
                          ),
                        ),

                        SizedBox(height: screenHeight * 0.04),

                        // Rating Section
                        _buildRatingSection(screenWidth),

                        SizedBox(height: screenHeight * 0.04),

                        // Feedback Section
                        _buildFeedbackSection(screenWidth),
                      ],
                    ),
                  ),
                ),
              ),
      bottomNavigationBar:
          _isLoadingReview
              ? null
              : Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.02,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                              _isSubmitting
                                  ? null
                                  : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.018,
                            ),
                            side: BorderSide(
                              color: AppColors.mediumGreen,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'CANCEL',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-SemiBold',
                              color: AppColors.mediumGreen,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        flex: 2,
                        child: CustomButton(
                          text:
                              _isSubmitting
                                  ? _isReviewSubmitted
                                      ? "UPDATING..."
                                      : 'SUBMITTING...'
                                  : _isReviewSubmitted
                                  ? "UPDATE REVIEW"
                                  : 'SUBMIT REVIEW',
                          onPressed: _isSubmitting ? null : _submitReview,
                          isLoading: _isSubmitting,
                          height: screenHeight * 0.056,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
