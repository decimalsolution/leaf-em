import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class Summary extends StatelessWidget {
  const Summary({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      //   titleSpacing: -screenWidth * 0.02,
      //   title: Text(
      //     'Summary',
      //     style: TextStyle(
      //       color: AppColors.lightGreen,
      //       fontSize: 24,
      //       fontFamily: 'Unbounded-Bold',
      //     ),
      //   ),
      //   leading: IconButton(
      //     icon: Icon(
      //       Icons.arrow_back_ios,
      //       color: AppColors.mediumGreen,
      //       size: screenWidth * 0.04,
      //     ),
      //     onPressed: () {
      //       Navigator.pop(context);
      //     },
      //   ),
      // ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Summary',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.lightGreen,
                      fontFamily: 'Unbounded-Medium',
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              ProgressDivider(currentStep: 6, totalSteps: 6),
              SizedBox(height: screenHeight * 0.02),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EQUIPMENT/CHEMICALS',
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'Equipments & Chemicals',
                        style: TextStyle(
                          color: AppColors.gray,
                          fontSize: 14,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'POTTED',
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const SummaryItem(title: '6-10 Plants', price: '\$5.00'),
                      const SummaryItem(
                        title: 'Indoor Potted',
                        price: '\$5.00',
                      ),
                      const SummaryItem(
                        title: 'Dust Leaves (05 Plants)',
                        price: '\$5.00',
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'BEDS & GARDEN',
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const SummaryItem(
                        title: '1-100 Sq.ft.',
                        price: '\$10.00',
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'OUTDOOR GARDEN',
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.mediumGreen,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const SummaryItem(
                        title: 'Harvesting (0100 Sq/FT)',
                        price: '\$5.00',
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const SummaryItem(
                        title: 'SUBTOTAL',
                        price: '\$35.00',
                        isBold: true,
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const SummaryItem(
                        title: 'Platform Service Fee',
                        price: '\$3.50',
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const SummaryItem(
                        title: 'TOTAL',
                        price: '\$38.50',
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ),
              Spacer(),
              CustomButton(
                text: 'SEND YOUR REQUEST',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.05,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.05),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/images/appointment-request-illustration.png',
                                height: screenHeight * 0.2,
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              Text(
                                'Your request to Sitter \nName has been sent!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'Unbounded-Bold',
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomButton(
                                text: 'SEE MY REQUESTS',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              const RequestedAppointment(),
                                    ),
                                  );
                                },
                              ),
                              // Container(
                              //   width: double.infinity,
                              //   padding: const EdgeInsets.symmetric(
                              //     vertical: 14,
                              //   ),
                              //   decoration: BoxDecoration(
                              //     color: Color(0xFFE6B8B8),
                              //     borderRadius: BorderRadius.circular(10),
                              //   ),
                              //   child: Center(
                              //     child: Text(
                              //       'SEE MY REQUESTS',
                              //       style: TextStyle(
                              //         color: Colors.white.withOpacity(0.7),
                              //         fontWeight: FontWeight.bold,
                              //         letterSpacing: 1,
                              //       ),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SummaryItem extends StatelessWidget {
  final String title;
  final String price;
  final bool isBold;

  const SummaryItem({
    super.key,
    required this.title,
    required this.price,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          price,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontFamily: 'Outfit',
          ),
        ),
      ],
    );
  }
}
