import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/review-tile.dart';

class ViewEditReviews extends StatelessWidget {
  const ViewEditReviews({super.key});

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
        title: const Text(
          'View/Edit Reviews',
          style: TextStyle(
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
                            [0.9, 0.75, 0.4, 0.1, 0.05][index];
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
                        '4.0',
                        style: TextStyle(
                          fontSize: 24,
                          fontFamily: 'Outfit-Bold',
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: screenWidth * 0.035,
                          ),
                          Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: screenWidth * 0.035,
                          ),
                          Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: screenWidth * 0.035,
                          ),
                          Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: screenWidth * 0.035,
                          ),
                          Icon(
                            Icons.star_border,
                            color: Colors.amber,
                            size: screenWidth * 0.035,
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.005),
                      Text(
                        '52 Reviews',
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
            const ReviewTile(
              name: 'Courtney Henry',
              timeAgo: '2 mins ago',
              stars: 5,
              review:
                  'Consequat velit qui adipisicing sunt do rependerit ad laborum tempor ullamco exercitation. Ullamco tempor adipisicing et voluptate duis sit esse aliqua',
              imageUrl: 'https://randomuser.me/api/portraits/women/44.jpg',
            ),
            const Divider(),
            const ReviewTile(
              name: 'Cameron Williamson',
              timeAgo: '2 mins ago',
              stars: 4,
              review:
                  'Consequat velit qui adipisicing sunt do rependerit ad laborum tempor ullamco.',
              imageUrl: 'https://randomuser.me/api/portraits/women/65.jpg',
            ),
            const Divider(),
            const ReviewTile(
              name: 'Jane Cooper',
              timeAgo: '2 mins ago',
              stars: 3,
              review:
                  'Ullamco tempor adipisicing et voluptate duis sit esse aliqua esse ex.',
              imageUrl: 'https://randomuser.me/api/portraits/women/12.jpg',
            ),
          ],
        ),
      ),
    );
  }
}
