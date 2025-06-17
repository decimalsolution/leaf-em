import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/submit-parent-review.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/appointment_service.dart';

class WriteParentReviewScreen extends StatefulWidget {
  final String appointmentId;
  final String revieweeId;
  final String revieweeName;

  const WriteParentReviewScreen({
    super.key,
    required this.appointmentId,
    required this.revieweeId,
    required this.revieweeName,
  });
  @override
  _WriteParentReviewScreenState createState() =>
      _WriteParentReviewScreenState();
}

class _WriteParentReviewScreenState extends State<WriteParentReviewScreen> {
  int _rating = 0;
  final TextEditingController _feedbackController = TextEditingController();

  // Validation error states
  String? _ratingError;
  String? _feedbackError;

  bool _isSubmitting = false;
  bool _isLoadingReview = true;
  bool _isReviewSubmitted = false;
  final AppointmentService _appointmentService = AppointmentService();

  void _setRating(int rating) {
    if (_isSubmitting) return;
    setState(() {
      _rating = rating;
      _validateRating();
    });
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
        subject: 'Parent Review',
      );

      setState(() {
        _isSubmitting = false;
      });

      if (result['success'] == true) {
        // Show success dialog
        showDialog(
          context: context,
          builder: (context) => const SubmitParentReview(),
        );
        setState(() {
          _isReviewSubmitted = true;
        });
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to submit review'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: [${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _feedbackController.addListener(_validateFeedback);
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
          _isSubmitting = false;
          _isLoadingReview = false;
          _isReviewSubmitted = true;
        });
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppColors.darkGreen),
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
        ),
        title: Text(
          'Write a Review',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontSize: 20,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body:
          _isLoadingReview
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: EdgeInsets.all(screenWidth * 0.03),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                        MediaQuery.of(context).size.height -
                        MediaQuery.of(context).padding.top -
                        kToolbarHeight -
                        (screenWidth * 0.06),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        Container(
                          width: screenWidth * 0.35,
                          height: screenWidth * 0.35,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4.0,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                            child: Image.asset(
                              'assets/images/profile.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          'How was your experience with\n ${widget.revieweeName}?',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            return IconButton(
                              icon: Icon(
                                index < _rating
                                    ? Icons.star
                                    : Icons.star_border,
                                color:
                                    _ratingError != null
                                        ? AppColors.coral
                                        : Colors.amber,
                                size: screenWidth * 0.07,
                              ),
                              onPressed:
                                  _isSubmitting
                                      ? null
                                      : () => _setRating(index + 1),
                            );
                          }),
                        ),
                        if (_ratingError != null)
                          Padding(
                            padding: EdgeInsets.only(
                              left: screenWidth * 0.03,
                              top: 4,
                            ),
                            child: Text(
                              _ratingError!,
                              style: TextStyle(
                                color: AppColors.coral,
                                fontSize: 14,
                                fontFamily: 'Outfit-Regular',
                              ),
                            ),
                          ),
                        SizedBox(height: screenHeight * 0.02),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'How did we do?',
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              fontSize: 16,
                            ),
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        TextField(
                          controller: _feedbackController,
                          maxLines: 5,
                          enabled: !_isSubmitting,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Outfit-Thin',
                            fontWeight: FontWeight.w900,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Type here...',
                            hintStyle: TextStyle(
                              color: AppColors.gray,
                              fontSize: 16,
                              fontFamily: 'Outfit-Thin',
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              borderSide: BorderSide(
                                color:
                                    _feedbackError != null
                                        ? AppColors.coral
                                        : AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              borderSide: BorderSide(
                                color:
                                    _feedbackError != null
                                        ? AppColors.coral
                                        : AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              borderSide: BorderSide(
                                color:
                                    _feedbackError != null
                                        ? AppColors.coral
                                        : AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: screenWidth * 0.003,
                              ),
                            ),
                          ),
                        ),
                        if (_feedbackError != null)
                          Padding(
                            padding: EdgeInsets.only(
                              left: screenWidth * 0.03,
                              top: 4,
                            ),
                            child: Text(
                              _feedbackError!,
                              style: TextStyle(
                                color: AppColors.coral,
                                fontSize: 14,
                                fontFamily: 'Outfit-Regular',
                              ),
                            ),
                          ),
                        Expanded(child: SizedBox()),
                        Divider(
                          color: Colors.grey.shade300,
                          thickness: screenWidth * 0.005,
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: screenWidth * 0.4,
                              child: OutlinedButton(
                                onPressed:
                                    _isSubmitting
                                        ? null
                                        : () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.1,
                                    vertical: screenHeight * 0.013,
                                  ),
                                  side: BorderSide(color: AppColors.darkGreen),
                                  shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                      color: AppColors.darkGreen,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'CANCEL',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Medium',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.05),
                            SizedBox(
                              width: screenWidth * 0.4,
                              child: CustomButton(
                                text:
                                    _isSubmitting
                                        ? _isReviewSubmitted
                                            ? 'UPDATING...'
                                            : 'SUBMITTING...'
                                        : _isReviewSubmitted
                                        ? 'UPDATE'
                                        : 'SUBMIT',
                                onPressed:
                                    _isSubmitting
                                        ? null
                                        : () => _submitReview(),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.02),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }
}
