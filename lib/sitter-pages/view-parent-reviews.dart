import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/review_service.dart';
import 'package:leaf_em/services/users_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/awesome_loader.dart';
import 'package:timeago/timeago.dart' as timeago;

class ViewParentReviews extends StatefulWidget {
  final String parentId;
  const ViewParentReviews({super.key, required this.parentId});

  @override
  State<ViewParentReviews> createState() => _ViewParentReviewsState();
}

class _ViewParentReviewsState extends State<ViewParentReviews> {
  final ReviewService _reviewService = ReviewService();
  final UsersService _usersService = UsersService();

  User? parent;
  List<dynamic>? parentReviews;
  bool isLoadingParent = false;
  bool isLoadingReviews = false;
  String? parentError;
  String? reviewsError;
  double averageRating = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchParentData();
  }

  Future<void> _fetchParentData() async {
    setState(() {
      isLoadingParent = true;
      parentError = null;
    });

    final result = await _usersService.fetchPlantParentById(widget.parentId);
    if (result['success'] == true) {
      if (!mounted) return;
      try {
        final parent = User.fromJson(result['data']);
        setState(() {
          this.parent = parent;
          isLoadingParent = false;
        });
        // Fetch reviews after parent data is loaded
        _fetchParentReviews();
      } catch (e) {
        setState(() {
          parentError = 'Failed to parse parent data: $e';
          isLoadingParent = false;
        });
      }
    } else {
      if (!mounted) return;
      setState(() {
        parentError = result['message'] ?? 'Failed to fetch parent data';
        isLoadingParent = false;
      });
      print('Error fetching parent: ${result['message']}');
    }
  }

  Future<void> _fetchParentReviews() async {
    if (parent == null) return;

    setState(() {
      isLoadingReviews = true;
      reviewsError = null;
    });

    final result = await _reviewService.getUserReviews(parent!.id);
    if (result['success'] == true) {
      if (!mounted) return;
      final reviews = result['data'] as List<dynamic>;
      double avg = 0.0;
      if (reviews.isNotEmpty) {
        avg =
            reviews
                .map((r) => (r['rating'] ?? 0).toDouble())
                .reduce((a, b) => a + b) /
            reviews.length;
      }
      setState(() {
        parentReviews = reviews;
        averageRating = avg;
        isLoadingReviews = false;
      });
    } else {
      if (!mounted) return;
      setState(() {
        reviewsError = result['message'] ?? 'Failed to fetch reviews';
        isLoadingReviews = false;
      });
      print('Error fetching reviews: ${result['message']}');
    }
  }

  String _getProfileImageUrl(Map<String, dynamic>? reviewer) {
    if (reviewer == null) return '';

    final profileImageId = reviewer['profile_image_id'];
    if (profileImageId != null &&
        profileImageId['link'] != null &&
        profileImageId['link'].toString().isNotEmpty) {
      final String apiBase = apiBaseUrl.replaceFirst('/api', '');
      return '$apiBase${profileImageId['link']}';
    }
    return '';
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

  Widget _buildParentSummaryCard(double screenWidth) {
    final String parentName =
        parent != null
            ? ('${parent!.firstName ?? ''} ${parent!.lastName ?? ''}').trim()
            : 'Parent';
    final double parentRating = averageRating;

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
                  color: AppColors.lightGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: AppColors.darkGreen,
                  size: 16,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parentName.isNotEmpty ? parentName : 'Plant Parent',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Unbounded-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    Text(
                      'Plant Parent Profile',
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

          // Profile and rating section
          Row(
            children: [
              // Profile image
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child:
                      parent?.profileImageId != null &&
                              parent!.profileImageId!.link.isNotEmpty
                          ? Image.network(
                            apiBaseUrl.replaceFirst('/api', '') +
                                parent!.profileImageId!.link,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) => Icon(
                                  Icons.person,
                                  size: 24,
                                  color: AppColors.gray,
                                ),
                          )
                          : Icon(Icons.person, size: 24, color: AppColors.gray),
                ),
              ),

              SizedBox(width: 16),

              // Rating section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: AppColors.yellow,
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Text(
                          parentRating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Unbounded-Bold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      parentReviews != null
                          ? '${parentReviews!.length} ${parentReviews!.length == 1 ? 'review' : 'reviews'}'
                          : 'No reviews',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.gray,
                      ),
                    ),
                  ],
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
            : 'Anonymous Sitter';
    final double rating = (review['rating'] ?? 0.0).toDouble();
    final String comment = review['review'] ?? 'No comment provided';
    final String timeAgo = _formatTimeAgo(review['created_at']);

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
                      _getProfileImageUrl(review['reviewer']).isNotEmpty
                          ? Image.network(
                            _getProfileImageUrl(review['reviewer']),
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
                      timeAgo,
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
                    rating.toStringAsFixed(1),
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

          if (comment.isNotEmpty) ...[
            SizedBox(height: 12),
            Text(
              comment,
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
            'This parent hasn\'t received any reviews from other sitters yet.',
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
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Text(
          'Parent Reviews',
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
          isLoadingParent
              ? AwesomeLoader(message: 'Loading parent profile...')
              : parentError != null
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
                        'Unable to Load Parent',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Unbounded-SemiBold',
                          color: AppColors.darkGreen,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        parentError!,
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                          color: AppColors.gray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _fetchParentData,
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
                    // Parent Summary Card
                    _buildParentSummaryCard(screenWidth),

                    SizedBox(height: 24),

                    // Reviews Section
                    if (isLoadingReviews)
                      AwesomeLoader(message: 'Loading reviews...')
                    else if (reviewsError != null)
                      Container(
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
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: AppColors.coral,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Failed to Load Reviews',
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Unbounded-SemiBold',
                                color: AppColors.darkGreen,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              reviewsError!,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit-Regular',
                                color: AppColors.gray,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _fetchParentReviews,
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
                                'Retry',
                                style: TextStyle(fontFamily: 'Outfit-SemiBold'),
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (parentReviews == null || parentReviews!.isEmpty)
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
                            'Reviews (${parentReviews!.length})',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Unbounded-SemiBold',
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 16),

                      // Review Cards
                      ...parentReviews!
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
