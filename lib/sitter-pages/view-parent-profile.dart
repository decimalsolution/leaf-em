import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';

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
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.darkGreen,
              size: screenWidth * 0.04,
            ),
            onPressed: () => Navigator.pop(context),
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
                'Parent Name',
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Unbounded-Medium',
                  color: AppColors.mediumGreen,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Row(
                children: [
                  Icon(
                    Icons.star,
                    color: Colors.orange,
                    size: screenWidth * 0.05,
                  ),
                  SizedBox(width: screenWidth * 0.01),
                  Text(
                    '5.00 (6)',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit',
                      color: Colors.black,
                    ),
                  ),
                ],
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
                            name: 'Daniel Galbraith',
                            rating: 5.0,
                            comment: 'Great to work with!',
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          _buildReview(
                            context,
                            name: 'Daniel Galbraith',
                            rating: 5.0,
                            comment: 'Excellent service!',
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
                            "This user doesn't have any \nplants",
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
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.03),
              child: Row(
                children: [
                  SizedBox(
                    width: screenWidth * 0.45,
                    child: CustomButton(text: 'ACCEPT', onPressed: () {}),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  SizedBox(
                    width: screenWidth * 0.45,
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.15,
                          vertical: screenHeight * 0.013,
                        ),
                        side: BorderSide(color: AppColors.darkGreen),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: AppColors.darkGreen),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.02,
                          ),
                        ),
                      ),
                      child: Text(
                        'REJECT',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.darkGreen,
                        ),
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
    required double rating,
    required String comment,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: screenWidth * 0.05,
                backgroundImage: AssetImage('assets/images/profile.png'),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                name,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Unbounded',
                  color: AppColors.mediumGreen,
                ),
              ),
              Spacer(),
              Row(
                children: [
                  Icon(
                    Icons.star,
                    color: Colors.orange,
                    size: screenWidth * 0.04,
                  ),
                  SizedBox(width: screenWidth * 0.01),
                  Text(
                    rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit',
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: screenHeight * 0.005),
        Text(
          comment,
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit',
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
