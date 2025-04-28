import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/summary.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class ViewSitterProfile extends StatelessWidget {
  const ViewSitterProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return DefaultTabController(
      length: 3,
      initialIndex: 0,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: -screenWidth * 0.02,
          title: Text(
            'Sitter Name',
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
              tabs: [
                Tab(text: 'INFO'),
                Tab(text: 'REVIEWS'),
                Tab(text: 'PRICES'),
              ],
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
                            'About Sitter',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Unbounded-Medium',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          const Text(
                            'Description',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          const Text(
                            'Experience',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Unbounded-Medium',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          const Text(
                            'Work Experience',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          const Text(
                            'Contact',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Unbounded-Medium',
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Email: email@email.com\nPhone: phone number',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Reviews Tab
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
                  // Prices Tab
                  Column(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.03,
                              ),
                              child: Container(
                                padding: EdgeInsets.all(screenWidth * 0.03),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'OUTDOOR BEDS',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: 'Outfit-Bold',
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.01),
                                    Text(
                                      'PRICES (based on sq ft)',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColors.gray,
                                        fontFamily: 'Outfit',
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.01),
                                    _buildPriceRow(
                                      'TILLING / BED PREP',
                                      '\$1.00',
                                      context,
                                    ),
                                    _buildPriceRow(
                                      'CONSULTATION',
                                      '\$20.00',
                                      context,
                                    ),
                                    _buildPriceRow(
                                      'FROST PREP - BEDS',
                                      '\$1.00',
                                      context,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.015),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.03,
                              ),
                              child: Container(
                                padding: EdgeInsets.all(screenWidth * 0.03),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'INDOOR POTTED',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: 'Outfit-Bold',
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.01),
                                    _buildPriceRow(
                                      'PEST CONTROL',
                                      '\$5.00',
                                      context,
                                    ),
                                    _buildPriceRow(
                                      'DUST LEAVES',
                                      '\$1.00',
                                      context,
                                    ),
                                    _buildPriceRow(
                                      'CONSULTATION',
                                      '\$10.00',
                                      context,
                                    ),
                                    _buildPriceRow('MIST', '\$0.50', context),
                                    _buildPriceRow(
                                      'TRIM / PRUNE',
                                      '\$2.00',
                                      context,
                                    ),
                                    _buildPriceRow(
                                      'REPOTTING',
                                      '\$5.00',
                                      context,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Spacer(),
                      Padding(
                        padding: EdgeInsets.all(screenWidth * 0.03),
                        child: CustomButton(
                          text: 'SEND A REQUEST',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => Summary(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String title, String price, BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.003),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 16, fontFamily: 'Outfit-Medium'),
          ),
          Text(
            price,
            style: TextStyle(fontSize: 16, fontFamily: 'Outfit-Medium'),
          ),
        ],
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
