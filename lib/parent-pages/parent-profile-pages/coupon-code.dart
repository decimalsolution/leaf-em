import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class CouponCode extends StatelessWidget {
  const CouponCode({super.key});

  final List<Map<String, String>> coupons = const [
    {
      'code': 'LEAF10',
      'description': 'Get 10% off on your first plant sitting!',
      'validity': 'Valid until: 30 June 2025',
    },
    {
      'code': 'GREEN20',
      'description': '20% off for 3 or more bookings.',
      'validity': 'Valid until: 15 July 2025',
    },
    {
      'code': 'PLANTLOVE',
      'description': 'Flat \$5 off on any booking.',
      'validity': 'Valid until: 10 August 2025',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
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
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(screenWidth * 0.03),
        itemCount: coupons.length,
        itemBuilder: (context, index) {
          final coupon = coupons[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            color: AppColors.neutralBeige,
            margin: EdgeInsets.only(bottom: screenHeight * 0.015),
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.03),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon['code']!,
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Text(
                    coupon['description']!,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Text(
                    coupon['validity']!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
