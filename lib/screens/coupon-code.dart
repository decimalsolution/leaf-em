import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:ticket_clippers/ticket_clippers.dart';

class CouponCode extends StatefulWidget {
  const CouponCode({super.key});

  @override
  State<CouponCode> createState() => _CouponCodeState();
}

class _CouponCodeState extends State<CouponCode> {
  List<Map<String, String>> coupons = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCoupons();
  }

  Future<void> fetchCoupons() async {
    await Future.delayed(Duration(seconds: 2));
    if (mounted) {
      setState(() {
        coupons = [
          {
            'code': 'LEAF10',
            'percentage': '10% OFF',
            'description': 'on your first plant sitting!',
            'validity': 'Valid until: 30 June 2025',
          },
          {
            'code': 'GREEN20',
            'percentage': '20% OFF',
            'description': 'for 3 or more bookings.',
            'validity': 'Valid until: 15 July 2025',
          },
          {
            'code': 'PLANTLOVE',
            'percentage': '15% OFF',
            'description': 'on any booking.',
            'validity': 'Valid until: 10 August 2025',
          },
        ];
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        titleSpacing: -15,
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
          'Coupon Code',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        elevation: 2,
      ),
      body:
          isLoading
              ? Center(
                child: CircularProgressIndicator(color: AppColors.darkGreen),
              )
              : ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.04),
                itemCount: coupons.length,
                itemBuilder: (context, index) {
                  final coupon = coupons[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: screenHeight * 0.02),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.sage.withOpacity(0.1),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TicketClipper(
                      clipper: TicketRoundedEdgeClipper(
                        edge: Edge.horizontal,
                        position: 55,
                        radius: 30,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Card(
                          color: Colors.white,
                          elevation: 0,
                          margin: EdgeInsets.zero,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white,
                                  AppColors.green.withOpacity(0.3),
                                ],
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.08,
                                vertical: screenHeight * 0.02,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.03,
                                      vertical: screenHeight * 0.01,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkGreen.withOpacity(
                                        0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.darkGreen,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      coupon['code']!,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Outfit-Bold',
                                        color: AppColors.darkGreen,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: screenWidth * 0.03),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(7, (index) {
                                      return Container(
                                        width: screenWidth * 0.008,
                                        height: screenHeight * 0.008,
                                        margin: EdgeInsets.symmetric(
                                          vertical: screenHeight * 0.002,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.sage,
                                          shape: BoxShape.circle,
                                        ),
                                      );
                                    }),
                                  ),
                                  SizedBox(width: screenWidth * 0.03),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          coupon['percentage']!,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontFamily: 'Outfit-Bold',
                                            color: AppColors.coral,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(height: screenHeight * 0.005),
                                        Text(
                                          coupon['description']!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.neutralGray,
                                            fontFamily: 'Outfit-Medium',
                                          ),
                                        ),
                                        SizedBox(height: screenHeight * 0.01),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: screenWidth * 0.02,
                                            vertical: screenHeight * 0.005,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.beige.withOpacity(
                                              0.3,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            coupon['validity']!,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: AppColors.gray,
                                              fontFamily: 'Outfit-Medium',
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
