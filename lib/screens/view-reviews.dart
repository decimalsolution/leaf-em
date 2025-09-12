import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/awesome_loader.dart';

class ViewEditReviews extends StatefulWidget {
  final bool isParent;

  const ViewEditReviews({super.key, required this.isParent});

  @override
  State<ViewEditReviews> createState() => _ViewEditReviewsState();
}

class _ViewEditReviewsState extends State<ViewEditReviews> {
  final AppointmentService _appointmentService = AppointmentService();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _reviews = [];
  Map<String, dynamic> _analytics = {
    'averageRating': 0.0,
    'totalReviews': 0,
    'ratingDistribution': [0.0, 0.0, 0.0, 0.0, 0.0],
  };

  @override
  void initState() {
    super.initState();
    _fetchReviews();
  }

  Future<void> _fetchReviews() async {
    try {
      final result = await _appointmentService.fetchMyReviews();

      if (result['success'] == true && result['data'] != null) {
        final data = result['data'];

        if (mounted) {
          setState(() {
            _reviews = List<Map<String, dynamic>>.from(data['reviews'] ?? []);
            _analytics = {
              'averageRating': (data['averageRating'] ?? 0.0).toDouble(),
              'totalReviews': data['totalReviews'] ?? 0,
              'ratingDistribution':
                  (data['ratingDistribution'] ?? [0, 0, 0, 0, 0])
                      .map<double>((dynamic e) => ((e as num?) ?? 0).toDouble())
                      .toList(),
            };
            _isLoading = false;
          });

          // Update user data with latest rating and review information
          final currentState = context.read<UserBloc>().state;
          if (currentState is UserLoaded) {
            context.read<UserBloc>().updatePartial({
              'avgRating': (data['averageRating'] ?? 0.0).toDouble(),
              'totalReviews': data['totalReviews'] ?? 0,
            });
          }
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result['message'] ?? 'Failed to fetch reviews';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'An error occurred: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  String _formatTimeAgo(String? dateString) {
    if (dateString == null) return 'Unknown';

    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} min${difference.inMinutes == 1 ? '' : 's'} ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  String? _getProfileImageUrl(Map<String, dynamic>? reviewer) {
    if (reviewer == null) return null;

    final profileImageId = reviewer['profile_image_id'];
    if (profileImageId != null &&
        profileImageId['link'] != null &&
        profileImageId['link'].toString().isNotEmpty) {
      final String apiBase = apiBaseUrl.replaceFirst('/api', '');
      return '$apiBase${profileImageId['link']}';
    }

    return null;
  }

  Widget _buildRatingSummaryCard(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.yellow.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.star_rounded,
                  color: AppColors.yellow,
                  size: 16,
                ),
              ),
              SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall Rating',
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    Text(
                      'Based on ${_analytics['totalReviews']} reviews',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),

          // Rating display and distribution - Stack vertically on smaller screens
          screenWidth < 350
              ? Column(
                children: [
                  // Average rating section
                  Column(
                    children: [
                      Text(
                        (_analytics['averageRating'] as num)
                            .toDouble()
                            .toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 32,
                          fontFamily: 'Unbounded-Bold',
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return Icon(
                            index <
                                    (_analytics['averageRating'] as num)
                                        .toDouble()
                                        .floor()
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: AppColors.yellow,
                            size: 16,
                          );
                        }),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${_analytics['totalReviews']} Reviews',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  // Rating distribution
                  Column(
                    children: List.generate(5, (index) {
                      int stars = 5 - index;
                      double barWidthFactor =
                          (_analytics['ratingDistribution'][index] as num)
                              .toDouble();
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 16,
                              child: Text(
                                '$stars',
                                style: TextStyle(
                                  fontFamily: 'Outfit-SemiBold',
                                  fontSize: 11,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.star_rounded,
                              color: AppColors.yellow,
                              size: 12,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: Colors.grey.shade200,
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: barWidthFactor,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3),
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.lightGreen,
                                          AppColors.mediumGreen,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              )
              : Row(
                children: [
                  // Left side - Average rating
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Text(
                          (_analytics['averageRating'] as num)
                              .toDouble()
                              .toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 36,
                            fontFamily: 'Unbounded-Bold',
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            return Icon(
                              index <
                                      (_analytics['averageRating'] as num)
                                          .toDouble()
                                          .floor()
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.yellow,
                              size: 18,
                            );
                          }),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${_analytics['totalReviews']} Reviews',
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: 16),

                  // Right side - Rating distribution
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: List.generate(5, (index) {
                        int stars = 5 - index;
                        double barWidthFactor =
                            (_analytics['ratingDistribution'][index] as num)
                                .toDouble();
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 16,
                                child: Text(
                                  '$stars',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-SemiBold',
                                    fontSize: 11,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.star_rounded,
                                color: AppColors.yellow,
                                size: 12,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    color: Colors.grey.shade200,
                                  ),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: barWidthFactor,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(3),
                                        gradient: LinearGradient(
                                          colors: [
                                            AppColors.lightGreen,
                                            AppColors.mediumGreen,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review, double screenWidth) {
    final reviewerName =
        review['reviewer'] != null
            ? '${review['reviewer']['first_name'] ?? ''} ${review['reviewer']['last_name'] ?? ''}'
                .trim()
            : 'Anonymous';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with user info and rating
          Row(
            children: [
              // Profile image
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child:
                      _getProfileImageUrl(review['reviewer']) != null &&
                              _getProfileImageUrl(
                                review['reviewer'],
                              )!.isNotEmpty &&
                              !_getProfileImageUrl(
                                review['reviewer'],
                              )!.contains('placeholder')
                          ? Image.network(
                            _getProfileImageUrl(review['reviewer'])!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'assets/images/profile.png',
                                fit: BoxFit.cover,
                              );
                            },
                          )
                          : Image.asset(
                            'assets/images/profile.png',
                            fit: BoxFit.cover,
                          ),
                ),
              ),

              SizedBox(width: 12),

              // Name and time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reviewerName,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    Text(
                      _formatTimeAgo(review['created_at']),
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray,
                      ),
                    ),
                  ],
                ),
              ),

              // Rating
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: AppColors.yellow, size: 14),
                  SizedBox(width: 2),
                  Text(
                    '${review['rating'] ?? 0}',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (review['review'] != null &&
              review['review'].toString().isNotEmpty) ...[
            SizedBox(height: 12),
            Text(
              review['review'],
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit-Regular',
                color: AppColors.darkGray,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(double screenWidth) {
    return Container(
      padding: EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.neutralBeige,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.rate_review_outlined,
              size: 40,
              color: AppColors.gray,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'No reviews yet',
            style: TextStyle(
              fontSize: 20,
              fontFamily: 'Unbounded-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Reviews will appear here once you complete appointments and clients share their feedback.',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
              color: AppColors.gray,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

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
          'Reviews & Rating',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black12,
      ),
      body:
          _isLoading
              ? AwesomeLoader(message: 'Loading reviews...')
              : _errorMessage != null
              ? Center(
                child: Container(
                  margin: EdgeInsets.all(20),
                  padding: EdgeInsets.all(24),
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.coral,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Oops! Something went wrong',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Unbounded-SemiBold',
                          color: AppColors.darkGreen,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                          color: AppColors.gray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _errorMessage = null;
                          });
                          _fetchReviews();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Try Again',
                          style: TextStyle(fontFamily: 'Outfit-SemiBold'),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              : SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Rating Summary Card
                    _buildRatingSummaryCard(screenWidth, screenHeight),

                    SizedBox(height: 24),

                    // Reviews Section
                    if (_reviews.isEmpty)
                      _buildEmptyState(screenWidth)
                    else ...[
                      // Section Header
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.teal.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.reviews,
                              color: AppColors.teal,
                              size: 20,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Reviews (${_reviews.length})',
                            style: TextStyle(
                              fontSize: 22,
                              fontFamily: 'Outfit-Bold',
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 16),

                      // Review Cards
                      ..._reviews
                          .map(
                            (review) => _buildReviewCard(review, screenWidth),
                          )
                          .toList(),
                    ],
                  ],
                ),
              ),
    );
  }
}
