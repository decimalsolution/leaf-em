import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/review-tile.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/global_variables.dart';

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
                      .map<double>((e) => (e ?? 0).toDouble())
                      .toList(),
            };
            _isLoading = false;
          });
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

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.03,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'Reviews & Rating',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      style: TextStyle(fontSize: 16, color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _errorMessage = null;
                        });
                        _fetchReviews();
                      },
                      child: Text('Retry'),
                    ),
                  ],
                ),
              )
              : SingleChildScrollView(
                padding: EdgeInsets.all(screenWidth * 0.03),
                child: Column(
                  children: [
                    // Rating Summary
                    Container(
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      decoration: BoxDecoration(
                        color: AppColors.neutralBeige,
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: List.generate(5, (index) {
                                int stars = 5 - index;
                                double barWidthFactor =
                                    (_analytics['ratingDistribution'][index]
                                            as num)
                                        .toDouble();
                                return Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: screenHeight * 0.005,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        '$stars',
                                        style: const TextStyle(
                                          fontFamily: 'Outfit-Bold',
                                          fontSize: 14,
                                        ),
                                      ),
                                      SizedBox(width: screenWidth * 0.02),
                                      Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: screenWidth * 0.035,
                                      ),
                                      SizedBox(width: screenWidth * 0.02),
                                      Expanded(
                                        child: LinearProgressIndicator(
                                          value: barWidthFactor,
                                          color: AppColors.darkGreen,
                                          backgroundColor: Colors.grey.shade300,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Column(
                            children: [
                              Text(
                                (_analytics['averageRating'] as num)
                                    .toDouble()
                                    .toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 24,
                                  fontFamily: 'Outfit-Bold',
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: List.generate(5, (index) {
                                  return Icon(
                                    index <
                                            (_analytics['averageRating'] as num)
                                                .toDouble()
                                                .floor()
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.amber,
                                    size: screenWidth * 0.035,
                                  );
                                }),
                              ),
                              SizedBox(height: screenHeight * 0.005),
                              Text(
                                '${_analytics['totalReviews']} Reviews',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    // Review List
                    if (_reviews.isEmpty)
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.08),
                        child: Column(
                          children: [
                            Icon(
                              Icons.star_border,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No reviews yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Outfit-Bold',
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Reviews will appear here once you complete appointments',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    else ...[
                      const Divider(),
                      ..._reviews
                          .map(
                            (review) => Column(
                              children: [
                                ReviewTile(
                                  name:
                                      review['reviewer'] != null
                                          ? '${review['reviewer']['first_name'] ?? ''} ${review['reviewer']['last_name'] ?? ''}'
                                              .trim()
                                          : 'Anonymous',
                                  timeAgo: _formatTimeAgo(review['created_at']),
                                  stars: review['rating'] ?? 0,
                                  review: review['review'] ?? '',
                                  imageUrl: _getProfileImageUrl(
                                    review['reviewer'],
                                  ),
                                ),
                                const Divider(),
                              ],
                            ),
                          )
                          .toList(),
                    ],
                  ],
                ),
              ),
    );
  }
}
