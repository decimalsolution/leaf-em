import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class ViewParentProfile extends StatelessWidget {
  const ViewParentProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return DefaultTabController(
      length: 2,
      initialIndex: 0,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: -screenWidth * 0.02,
          title: Text(
            'Parent Name',
            style: TextStyle(
              color: AppColors.mediumGreen,
              fontSize: 24,
              fontFamily: 'Unbounded-Bold',
            ),
          ),
          leading: Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.darkGreen,
            size: screenWidth * 0.04,
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: screenHeight * 0.1,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: Image.asset(
                    'assets/images/manageAccount.png',
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  left: screenWidth * 0.03,
                  bottom: -screenHeight * 0.04,
                  child: CircleAvatar(
                    radius: screenWidth * 0.1,
                    backgroundColor: AppColors.darkGreen,
                    child: CircleAvatar(
                      radius: screenWidth * 0.09,
                      backgroundImage:
                          Image.asset('assets/images/profile.png').image,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.05),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Text(
                'SITTER NAME',
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Unbounded-Medium',
                  color: AppColors.mediumGreen,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            TabBar(
              labelColor: AppColors.primaryButton,
              unselectedLabelColor: AppColors.gray,
              indicatorColor: AppColors.primaryButton,
              labelStyle: TextStyle(fontSize: 16, fontFamily: 'Outfit-Medium'),
              dividerColor: Colors.transparent,
              tabs: [Tab(text: 'REVIEWS'), Tab(text: 'View Plants')],
            ),
            SizedBox(height: screenHeight * 0.01),
            Expanded(
              child: TabBarView(
                children: [
                  SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Reviews',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Unbounded',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          _buildReview(
                            context,
                            name: 'Sarah M.',
                            rating: 5,
                            comment:
                                'Kirsten did an amazing job with my garden beds! They’ve never looked better.',
                            date: 'April 15, 2025',
                          ),
                          const Divider(),
                          _buildReview(
                            context,
                            name: 'John D.',
                            rating: 4,
                            comment:
                                'Great service for my indoor plants. The pest control was very effective.',
                            date: 'April 10, 2025',
                          ),
                          const Divider(),
                          _buildReview(
                            context,
                            name: 'Emily R.',
                            rating: 5,
                            comment:
                                'Kirsten’s consultation was super helpful. My plants are thriving now!',
                            date: 'April 5, 2025',
                          ),
                        ],
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/delete_modal.png',
                            height: screenHeight * 0.25,
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          Text(
                            textAlign: TextAlign.center,
                            "This user has don't have any \nplants",
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Unbounded-Bold',
                              color: AppColors.mediumGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReview(
    BuildContext context, {
    required String name,
    required int rating,
    required String comment,
    required String date,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.009),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(fontSize: 16, fontFamily: 'Unbounded'),
              ),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                    size: screenWidth * 0.04,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            comment,
            style: const TextStyle(fontSize: 14, fontFamily: 'Outfit'),
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            date,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.gray,
              fontFamily: 'Outfit',
            ),
          ),
        ],
      ),
    );
  }
}
