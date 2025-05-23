import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:ticket_clippers/ticket_clippers.dart';

class CouponCode extends StatelessWidget {
  const CouponCode({super.key});

  final List<Map<String, String>> coupons = const [
    {
      'code': 'LEAF10',
      'description': '10% off \non your first plant sitting!',
      'validity': 'Valid until: 30 June 2025',
    },
    {
      'code': 'GREEN20',
      'description': '20% off \nfor 3 or more bookings.',
      'validity': 'Valid until: 15 July 2025',
    },
    {
      'code': 'PLANTLOVE',
      'description': '\$5 off \non any booking.',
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
          return TicketClipper(
            clipper: TicketRoundedEdgeClipper(
              edge: Edge.horizontal,
              position: 50,
              radius: 30,
            ),
            child: ClipRRect(
              child: Card(
                color: AppColors.beige,
                margin: EdgeInsets.only(bottom: screenHeight * 0.015),
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.05),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        coupon['code']!,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Outfit-Bold',
                          color: AppColors.darkGreen,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.05),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(7, (index) {
                          return Container(
                            width: screenWidth * 0.005,
                            height: screenHeight * 0.005,
                            margin: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.002,
                            ),
                            color: Colors.grey,
                          );
                        }),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            coupon['description']!,
                            textAlign: TextAlign.center,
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
                              color: Colors.black45,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ],
                      ),
                    ],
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
