import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/dialogue-boxes/submit-review.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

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

  String _getPlaceholderText() {
    final isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;
    if (isPlantSitter) {
      return 'Describe your experience with this plant parent... *';
    } else {
      return 'Describe your experience with this plant sitter... *';
    }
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
      final isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;
      final subject = isPlantSitter ? 'Parent Review' : 'Sitter Review';

      final result = await _appointmentService.submitReview(
        widget.appointmentId,
        revieweeId: widget.revieweeId,
        rating: _rating,
        review: _feedbackController.text.trim(),
        subject: subject,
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
    final isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;
    final experienceText =
        isPlantSitter
            ? 'How was your experience with plant parent'
            : 'How was your experience with plant sitter';

    return Column(
      children: [
        Container(
          width: screenWidth * 0.22,
          height: screenWidth * 0.22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppColors.lightGreen.withOpacity(0.15), AppColors.cream],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkGreen.withOpacity(0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset('assets/images/profile.png', fit: BoxFit.cover),
          ),
        ),
        SizedBox(height: screenHeight * 0.018),
        Text(
          experienceText,
          style: TextStyle(
            fontSize: 15,
            fontFamily: 'Outfit-Regular',
            color: AppColors.gray,
            letterSpacing: 0.1,
          ),
        ),
        SizedBox(height: 4),
        Text(
          widget.revieweeName,
          style: TextStyle(
            fontSize: 22,
            fontFamily: 'Outfit-Bold',
            color: AppColors.darkGreen,
            letterSpacing: 0.2,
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
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    index < _rating
                        ? _starColorAnimations[index].value?.withOpacity(
                              0.12,
                            ) ??
                            AppColors.lightGreen.withOpacity(0.12)
                        : Colors.grey[100],
                boxShadow: [
                  if (index < _rating)
                    BoxShadow(
                      color: AppColors.lightGreen.withOpacity(0.10),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                ],
              ),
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
                size: screenWidth * 0.09,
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
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppColors.coral,
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        _ratingError!,
                        style: TextStyle(
                          color: AppColors.coral,
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedbackSection(double screenWidth) {
    final isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;
    final helpText =
        isPlantSitter
            ? 'Help other plant sitters by describing your experience'
            : 'Help other plant parents by describing your experience';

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
          helpText,
          style: TextStyle(
            fontFamily: 'Outfit-Regular',
            fontSize: 14,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 16),
        CustomTextInput(
          placeholder: _getPlaceholderText(),
          controller: _feedbackController,
          hasError: _feedbackError != null,
          errorText: _feedbackError,
          keyboardType: TextInputType.multiline,
          maxLines: 6,
          enabled: !_isSubmitting,
          onChanged: (val) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${_feedbackController.text.length}/500 characters',
                style: TextStyle(
                  color:
                      _feedbackController.text.length > 500
                          ? AppColors.coral
                          : Colors.grey[600],
                  fontSize: 12,
                  fontFamily: 'Outfit-Regular',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTipsSection(double screenWidth) {
    final isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;
    final tipsText =
        isPlantSitter
            ? 'Tips: Be honest, constructive, and specific. Your feedback helps other plant sitters understand what to expect when working with plant parents!'
            : 'Tips: Be honest, constructive, and specific. Your feedback helps other plant parents choose the right plant sitter!';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        top: screenWidth * 0.04,
        bottom: screenWidth * 0.01,
      ),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.lightGreen.withOpacity(0.10), AppColors.cream],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: AppColors.lightGreen,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              tipsText,
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: AppBar(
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
          shadowColor: Colors.transparent,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Container(color: Colors.grey[200], height: 1),
          ),
        ),
      ),
      body:
          _isLoadingReview
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.lightGreen,
                      ),
                    ),
                    SizedBox(height: 18),
                    Text(
                      'Loading review...',
                      style: TextStyle(
                        fontFamily: 'Outfit-Medium',
                        fontSize: 16,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ],
                ),
              )
              : GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Center(
                    child: Container(
                      width: double.infinity,
                      constraints: BoxConstraints(maxWidth: 500),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.07),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: _buildProfileSection(
                              screenWidth,
                              screenHeight,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.03),
                          Divider(
                            color: Colors.grey[200],
                            thickness: 1,
                            height: 1,
                          ),
                          SizedBox(height: screenHeight * 0.03),
                          _buildRatingSection(screenWidth),
                          SizedBox(height: screenHeight * 0.03),
                          _buildFeedbackSection(screenWidth),
                          _buildTipsSection(screenWidth),
                        ],
                      ),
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
                      color: Colors.black.withOpacity(0.07),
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
                              color: AppColors.lightGreen,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.lightGreen,
                          ),
                          child: Text(
                            'CANCEL',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-SemiBold',
                              color: AppColors.lightGreen,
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
                          backgroundColor: AppColors.lightGreen,
                          borderRadius: 12,
                          textColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
