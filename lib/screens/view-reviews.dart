import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/review-tile.dart';

class ViewEditReviews extends StatelessWidget {
  final bool isParent;

  const ViewEditReviews({super.key, required this.isParent});

  // Mock data - Replace with actual data from your backend
  Map<String, dynamic> get _analytics =>
      isParent
          ? {
            'averageRating': 4.2,
            'totalReviews': 48,
            'ratingDistribution': [0.85, 0.70, 0.35, 0.15, 0.05],
          }
          : {
            'averageRating': 4.5,
            'totalReviews': 52,
            'ratingDistribution': [0.90, 0.75, 0.40, 0.10, 0.05],
          };

  List<Map<String, dynamic>> get _reviews =>
      isParent
          ? [
            {
              'name': 'Courtney Henry',
              'timeAgo': '2 mins ago',
              'stars': 5,
              'review':
                  'Consequat velit qui adipisicing sunt do rependerit ad laborum tempor ullamco exercitation.',
              'imageUrl': 'https://randomuser.me/api/portraits/women/44.jpg',
            },
            {
              'name': 'Cameron Williamson',
              'timeAgo': '2 mins ago',
              'stars': 4,
              'review':
                  'Consequat velit qui adipisicing sunt do rependerit ad laborum tempor ullamco.',
              'imageUrl': 'https://randomuser.me/api/portraits/women/65.jpg',
            },
          ]
          : [
            {
              'name': 'Jane Cooper',
              'timeAgo': '2 mins ago',
              'stars': 5,
              'review': 'Excellent sitter! Very professional and caring.',
              'imageUrl': 'https://randomuser.me/api/portraits/women/12.jpg',
            },
            {
              'name': 'John Smith',
              'timeAgo': '1 hour ago',
              'stars': 4,
              'review': 'Great experience with this sitter.',
              'imageUrl': 'https://randomuser.me/api/portraits/men/32.jpg',
            },
          ];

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
      body: SingleChildScrollView(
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
                            _analytics['ratingDistribution'][index];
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
                        _analytics['averageRating'].toString(),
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
                            index < _analytics['averageRating'].floor()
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
            const Divider(),
            ..._reviews
                .map(
                  (review) => Column(
                    children: [
                      ReviewTile(
                        name: review['name'],
                        timeAgo: review['timeAgo'],
                        stars: review['stars'],
                        review: review['review'],
                        imageUrl: review['imageUrl'],
                      ),
                      const Divider(),
                    ],
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }
}
