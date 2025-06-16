import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/request-services.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/service_location_service.dart';

class ViewSitterProfile extends StatefulWidget {
  final User sitter;
  const ViewSitterProfile({super.key, required this.sitter});

  @override
  State<ViewSitterProfile> createState() => _ViewSitterProfileState();
}

class _ViewSitterProfileState extends State<ViewSitterProfile> {
  final ServiceLocationService _serviceLocationService =
      ServiceLocationService();
  // Map<String, dynamic>? sitterPrices;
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
        appBar: AppBar(
          titleSpacing: -screenWidth * 0.02,
          title: Text(
            sitterName.isNotEmpty ? sitterName : 'Sitter',
            style: TextStyle(
              color: AppColors.mediumGreen,
              fontSize: 24,
              fontFamily: 'Unbounded-Bold',
            ),
          ),
          leading: IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.darkGreen,
              size: screenWidth * 0.04,
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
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
                        backgroundImage: sitterImage,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.05),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: Text(
                  sitterName.isNotEmpty ? sitterName : 'SITTER NAME',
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
                            Text(
                              sitterAbout,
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
                            Text(
                              sitterExperience,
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
                            Text(
                              'Email: $sitterEmail\nPhone: $sitterPhone',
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
                    // Prices Tab
                    Column(
                      children: [
                        Expanded(
                          child:
                              isLoadingPrices
                                  ? Center(child: CircularProgressIndicator())
                                  : pricesError != null
                                  ? Center(child: Text(pricesError!))
                                  : sitterPrices == null
                                  ? Center(child: Text('No prices available.'))
                                  : ListView.builder(
                                    padding: EdgeInsets.zero,
                                    itemCount: (sitterPrices as List).length,
                                    itemBuilder: (context, catIdx) {
                                      final category =
                                          (sitterPrices as List)[catIdx];
                                      final String categoryName =
                                          category['_id'] ?? 'Category';
                                      final List locations =
                                          category['locations'] ?? [];
                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: screenWidth * 0.03,
                                          vertical: screenHeight * 0.01,
                                        ),
                                        child: Container(
                                          padding: EdgeInsets.all(
                                            screenWidth * 0.03,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              screenWidth * 0.02,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                categoryName.toUpperCase(),
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontFamily: 'Outfit-Bold',
                                                ),
                                              ),
                                              SizedBox(
                                                height: screenHeight * 0.01,
                                              ),
                                              ...locations.map<Widget>((loc) {
                                                final service =
                                                    loc['service'] ?? {};
                                                final String serviceName =
                                                    service['name'] ??
                                                    'Service';
                                                final rate = loc['rate'];
                                                return _buildPriceRow(
                                                  serviceName,
                                                  rate != null
                                                      ? '\$${rate.toString()}'
                                                      : '-',
                                                  context,
                                                );
                                              }).toList(),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(screenWidth * 0.03),
                          child: CustomButton(
                            text: 'SEND A REQUEST',
                            onPressed: () {
                              ServiceSelectionState().sitterId =
                                  widget.sitter.id;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => RequestServices(
                                        sitterId: widget.sitter.id,
                                      ),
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
