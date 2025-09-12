import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-date-time.dart';
import 'package:leaf_em/services/review_service.dart';
import 'package:leaf_em/services/service_location_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:timeago/timeago.dart' as timeago;

class ViewSitterProfile extends StatefulWidget {
  final User sitter;
  const ViewSitterProfile({super.key, required this.sitter});

  @override
  State<ViewSitterProfile> createState() => _ViewSitterProfileState();
}

class _ViewSitterProfileState extends State<ViewSitterProfile> {
  final ServiceLocationService _serviceLocationService =
      ServiceLocationService();
  final ReviewService _reviewService = ReviewService();
  List<dynamic>? sitterPrices;
  List<dynamic>? sitterReviews;
  bool isLoadingPrices = false;
  bool isLoadingReviews = false;
  String? pricesError;
  String? reviewsError;

  @override
  void initState() {
    super.initState();
    _fetchSitterPrices();
    _fetchSitterReviews();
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

  Future<void> _fetchSitterReviews() async {
    setState(() {
      isLoadingReviews = true;
      reviewsError = null;
    });

    final result = await _reviewService.getUserReviews(widget.sitter.id!);
    if (result['success'] == true) {
      if (!mounted) return;
      setState(() {
        sitterReviews = result['data'];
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

  void _showAddressSelectionErrorDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.all(screenWidth * 0.06),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_off_rounded,
                    color: AppColors.coral,
                    size: 40,
                  ),
                ),
                SizedBox(height: screenHeight * 0.025),

                // Title and description
                Text(
                  'Address Required',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.015),
                Text(
                  'Please go back and select an address from the location dropdown before sending a request to the sitter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.darkGreen.withOpacity(0.8),
                    fontFamily: 'Outfit-Medium',
                    height: 1.4,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),

                // Action button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop(); // Go back to booking screen
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      'Go Back & Select Address',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Outfit-SemiBold',
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _validateAddressSelection() {
    final selectedLocation = ServiceSelectionState().selectedLocation;
    return selectedLocation != null &&
        selectedLocation != "Location" &&
        selectedLocation.toString().isNotEmpty;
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

    return DefaultTabController(
      length: 3,
      initialIndex: 0,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        body: SafeArea(
          child: Column(
            children: [
              // Cover Image and Profile Section
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Cover Image
                  Container(
                    height: screenHeight * 0.3,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      image: DecorationImage(
                        image:
                            widget.sitter.backgroundImageId != null &&
                                    widget
                                        .sitter
                                        .backgroundImageId!
                                        .link
                                        .isNotEmpty
                                ? NetworkImage(
                                  apiBaseUrl.replaceFirst('/api', '') +
                                      widget.sitter.backgroundImageId!.link,
                                )
                                : AssetImage('assets/images/manageAccount.png')
                                    as ImageProvider,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),
                        // Back Button
                        Positioned(
                          top: 16,
                          left: 16,
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Profile Info Overlay
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.8),
                          ],
                        ),
                      ),
                      padding: EdgeInsets.all(20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 35,
                              backgroundImage:
                                  widget.sitter.profileImageId != null &&
                                          widget
                                              .sitter
                                              .profileImageId!
                                              .link
                                              .isNotEmpty
                                      ? NetworkImage(
                                        apiBaseUrl.replaceFirst('/api', '') +
                                            widget.sitter.profileImageId!.link,
                                      )
                                      : AssetImage('assets/images/profile.png')
                                          as ImageProvider,
                              backgroundColor: AppColors.lightGreen.withOpacity(
                                0.2,
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  sitterName.isNotEmpty
                                      ? sitterName
                                      : 'Sitter Name',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontFamily: 'Unbounded-Bold',
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(0, 1),
                                        blurRadius: 3,
                                        color: Colors.black.withOpacity(0.3),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 4),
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
                                        color: Colors.white,
                                        shadows: [
                                          Shadow(
                                            offset: Offset(0, 1),
                                            blurRadius: 2,
                                            color: Colors.black.withOpacity(
                                              0.3,
                                            ),
                                          ),
                                        ],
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
                  ),
                ],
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
                      if (!_validateAddressSelection()) {
                        _showAddressSelectionErrorDialog();
                        return;
                      }
                      ServiceSelectionState().sitterId = widget.sitter.id;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => AppointmentDateTime(
                                sitterId: widget.sitter.id,
                              ),
                        ),
                      );
                    },
                  ),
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
          // SizedBox(height: 16),
          // _buildInfoCard(
          //   'Contact Information',
          //   'Email: $sitterEmail\nPhone: $sitterPhone',
          //   Icons.contact_phone_outlined,
          //   screenWidth,
          // ),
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
    return isLoadingReviews
        ? Center(child: CircularProgressIndicator(color: AppColors.mediumGreen))
        : reviewsError != null
        ? Center(
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Text(
              reviewsError!,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                color: AppColors.coral,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        )
        : sitterReviews == null || (sitterReviews as List).isEmpty
        ? Center(
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Text(
              'No reviews yet.',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                color: AppColors.gray,
              ),
            ),
          ),
        )
        : SingleChildScrollView(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            children: [
              ...sitterReviews!.map(
                (review) => _buildReviewCard(
                  name:
                      review['reviewer']['first_name'] != null
                          ? '${review['reviewer']['first_name']} ${review['reviewer']['last_name'] ?? ''}'
                          : 'Anonymous',
                  rating: (review['rating'] ?? 0.0).toDouble(),
                  comment: review['review'] ?? 'No comment',
                  timeAgo: timeago.format(DateTime.parse(review['created_at'])),
                  profileImage:
                      review['reviewer']['profile_image_id'] != null &&
                              review['reviewer']['profile_image_id']['link']
                                  .isNotEmpty
                          ? NetworkImage(
                            apiBaseUrl.replaceFirst('/api', '') +
                                review['reviewer']['profile_image_id']['link'],
                          )
                          : null,
                  screenWidth: screenWidth,
                ),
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
    ImageProvider? profileImage,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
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
                backgroundImage:
                    profileImage ??
                    AssetImage('assets/images/profile.png') as ImageProvider,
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

                      String modifyCategoryName(String categoryName) {
                        if (categoryName == 'plant') {
                          return 'Indoor Watering';
                        } else if (categoryName == 'square-feet') {
                          return 'Outdoor Watering';
                        }
                        return categoryName.replaceAll('-', ' ');
                      }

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
                                modifyCategoryName(categoryName).toUpperCase(),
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
