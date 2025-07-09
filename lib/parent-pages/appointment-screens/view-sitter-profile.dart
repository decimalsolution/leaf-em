import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-date-time.dart';
import 'package:leaf_em/services/service_location_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class ViewSitterProfile extends StatefulWidget {
  final User sitter;
  const ViewSitterProfile({super.key, required this.sitter});

  @override
  State<ViewSitterProfile> createState() => _ViewSitterProfileState();
}

class _ViewSitterProfileState extends State<ViewSitterProfile> {
  final ServiceLocationService _serviceLocationService =
      ServiceLocationService();
  List<dynamic>? sitterPrices;
  bool isLoadingPrices = false;
  String? pricesError;

  @override
  void initState() {
    super.initState();
    _fetchSitterPrices();
  }

  Future<void> _fetchSitterPrices() async {
    setState(() {
      isLoadingPrices = true;
      pricesError = null;
    });
    final result = await _serviceLocationService
        .fetchGroupedServiceLocationsForSitter(widget.sitter.id!);
    if (result['success'] == true) {
      if (!mounted) return;
      setState(() {
        sitterPrices = result['data'];
        isLoadingPrices = false;
      });
    } else {
      if (!mounted) return;
      setState(() {
        pricesError = result['message'] ?? 'Failed to fetch prices';
        isLoadingPrices = false;
      });
      print('Error fetching prices: ${result['message']}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    String sitterName =
        ('${widget.sitter.firstName ?? ''} ${widget.sitter.lastName ?? ''}')
            .trim();
    String sitterEmail = widget.sitter.email ?? 'N/A';
    String sitterAbout = widget.sitter.aboutMe ?? 'No description provided.';
    String sitterExperience =
        widget.sitter.experience != null
            ? "${widget.sitter.experience} years"
            : 'N/A';
    String sitterPhone = widget.sitter.phoneNumber ?? 'N/A';
    double sitterRating = widget.sitter.avgRating ?? 0.0;
    ImageProvider sitterImage =
        widget.sitter.profileImageId != null &&
                widget.sitter.profileImageId!.link.isNotEmpty
            ? NetworkImage(widget.sitter.profileImageId!.link)
            : AssetImage('assets/images/profile.png');

    return DefaultTabController(
      length: 3,
      initialIndex: 0,
      child: Scaffold(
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
            'Sitter Profile Details',
            style: TextStyle(
              fontSize: 20,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.darkGreen,
            ),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.black12,
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Profile Header
              Container(
                width: double.infinity,
                color: Colors.white,
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: sitterImage,
                          backgroundColor: AppColors.lightGreen.withOpacity(
                            0.2,
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sitterName.isNotEmpty
                                    ? sitterName
                                    : 'Sitter Name',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'Unbounded-Medium',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Colors.orange,
                                    size: 18,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    sitterRating.toStringAsFixed(1),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Tab Bar
              Container(
                color: Colors.white,
                child: TabBar(
                  labelColor: AppColors.primaryButton,
                  unselectedLabelColor: AppColors.gray,
                  indicatorColor: AppColors.primaryButton,
                  labelStyle: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                  ),
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: 'INFO'),
                    Tab(text: 'REVIEWS'),
                    Tab(text: 'PRICES'),
                  ],
                ),
              ),

              SizedBox(height: 8),

              // Tab Content
              Expanded(
                child: TabBarView(
                  children: [
                    // INFO TAB
                    _buildInfoTab(
                      screenWidth,
                      screenHeight,
                      sitterAbout,
                      sitterExperience,
                      sitterEmail,
                      sitterPhone,
                    ),

                    // REVIEWS TAB
                    _buildReviewsTab(screenWidth, screenHeight),

                    // PRICES TAB
                    _buildPricesTab(screenWidth, screenHeight),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTab(
    double screenWidth,
    double screenHeight,
    String sitterAbout,
    String sitterExperience,
    String sitterEmail,
    String sitterPhone,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(screenWidth * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'About Sitter',
            sitterAbout,
            Icons.person_outline,
            screenWidth,
          ),
          SizedBox(height: 16),
          _buildInfoCard(
            'Experience',
            sitterExperience,
            Icons.work_outline,
            screenWidth,
          ),
          SizedBox(height: 16),
          _buildInfoCard(
            'Contact Information',
            'Email: $sitterEmail\nPhone: $sitterPhone',
            Icons.contact_phone_outlined,
            screenWidth,
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    String content,
    IconData icon,
    double screenWidth,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.mediumGreen, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Unbounded-Medium',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit',
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab(double screenWidth, double screenHeight) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(screenWidth * 0.04),
      child: Column(
        children: [
          _buildReviewCard(
            name: 'Daniel Galbraith',
            rating: 5.0,
            comment:
                'Great to work with! Very professional and took excellent care of my plants.',
            timeAgo: '2 weeks ago',
            screenWidth: screenWidth,
          ),
          SizedBox(height: 16),
          _buildReviewCard(
            name: 'Sarah Johnson',
            rating: 5.0,
            comment: 'Excellent service! My plants have never looked better.',
            timeAgo: '1 month ago',
            screenWidth: screenWidth,
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildReviewCard({
    required String name,
    required double rating,
    required String comment,
    required String timeAgo,
    required double screenWidth,
  }) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: AssetImage('assets/images/profile.png'),
                backgroundColor: AppColors.lightGreen.withOpacity(0.2),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    Text(
                      timeAgo,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit',
                        color: AppColors.gray,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Icon(Icons.star, color: Colors.orange, size: 16),
                  SizedBox(width: 4),
                  Text(
                    rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-Medium',
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            comment,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit',
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricesTab(double screenWidth, double screenHeight) {
    return Column(
      children: [
        Expanded(
          child:
              isLoadingPrices
                  ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.mediumGreen,
                    ),
                  )
                  : pricesError != null
                  ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      child: Text(
                        pricesError!,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.coral,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                  : sitterPrices == null || (sitterPrices as List).isEmpty
                  ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      child: Text(
                        'No prices available.',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.gray,
                        ),
                      ),
                    ),
                  )
                  : ListView.builder(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    itemCount: (sitterPrices as List).length,
                    itemBuilder: (context, catIdx) {
                      final category = (sitterPrices as List)[catIdx];
                      final String categoryName = category['_id'] ?? 'Category';
                      final List locations = category['locations'] ?? [];

                      return Container(
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.mediumGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              child: Text(
                                categoryName.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Bold',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                children:
                                    locations.map<Widget>((loc) {
                                      final service = loc['service'] ?? {};
                                      final String serviceName =
                                          service['name'] ?? 'Service';
                                      final rate = loc['rate'];
                                      return _buildPriceRow(
                                        serviceName,
                                        rate != null
                                            ? '\$${rate.toString()}'
                                            : '-',
                                      );
                                    }).toList(),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
        ),

        // Send Request Button
        Container(
          padding: EdgeInsets.all(screenWidth * 0.04),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: CustomButton(
              text: 'SEND A REQUEST',
              onPressed: () {
                ServiceSelectionState().sitterId = widget.sitter.id;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            AppointmentDateTime(sitterId: widget.sitter.id),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String title, String price) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontFamily: 'Outfit-Medium',
                color: Colors.black87,
              ),
            ),
          ),
          Text(
            price,
            style: TextStyle(
              fontSize: 15,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }
}
