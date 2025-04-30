import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/stripe-account.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class AppointmentOverview extends StatefulWidget {
  const AppointmentOverview({super.key});

  @override
  State<AppointmentOverview> createState() => _AppointmentOverviewState();
}

class _AppointmentOverviewState extends State<AppointmentOverview> {
  bool hasacceptedAppointment = true;
  bool isaccepted = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.03,
        title: Text(
          'Appointment Overview',
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
            size: screenWidth * 0.035,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: AppColors.mediumGreen,
                    size: screenWidth * 0.06,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    'Appointment Address',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.mediumGreen,
                      fontFamily: 'Unbounded-Medium',
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: screenHeight * 0.2,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Map Placeholder',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'Address',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    color: AppColors.mediumGreen,
                    size: screenWidth * 0.06,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    'Appointment Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Unbounded-Medium',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: screenWidth * 0.06,
                            backgroundColor: Colors.grey,
                            child: Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Appointment No: 96',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                  color: Colors.grey,
                                ),
                              ),
                              const Text(
                                'Sitter Name',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, color: Colors.grey),
                          SizedBox(width: screenWidth * 0.02),
                          Text(
                            '02/07/2025',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Icon(Icons.access_time, color: Colors.grey),
                          SizedBox(width: screenWidth * 0.02),
                          Text(
                            '12:00 AM – 11:00 PM',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const Text(
                        'Services',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      const Text(
                        '6–10 Plants',
                        style: TextStyle(fontSize: 14, fontFamily: 'Outfit'),
                      ),
                      const Text(
                        'Indoor Potted',
                        style: TextStyle(fontSize: 14, fontFamily: 'Outfit'),
                      ),
                      const Text(
                        '• Dust Leaves (5 Plants)',
                        style: TextStyle(fontSize: 14, fontFamily: 'Outfit'),
                      ),
                      const Text(
                        '1–100 Sq.Ft.',
                        style: TextStyle(fontSize: 14, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                children: [
                  Icon(
                    Icons.payment_outlined,
                    color: AppColors.mediumGreen,
                    size: screenWidth * 0.06,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Text(
                    'Payment Summary',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Unbounded-Medium',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.02),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    children: [
                      _buildPaymentItem('6–10 Plants', '\$15.00'),
                      _buildPaymentItem('INDOOR POTTED', '\$5.00'),
                      _buildPaymentItem('Dust Leaves (5 Plants)', '5.00'),
                      _buildPaymentItem('1–100 SQ.FT.', '\$10.00'),
                      _buildPaymentItem('OUTDOOR GARDEN', '\$5.00'),
                      _buildPaymentItem('Harvesting (100 Sq/FT)', '5.00'),
                      const Divider(),
                      _buildPaymentItem('SUB TOTAL', '\$35.50', isBold: true),
                      _buildPaymentItem('Platform Fees', '\$3.50'),
                      const Divider(),
                      _buildPaymentItem('TOTAL', '\$38.50', isBold: true),
                    ],
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              isaccepted
                  ? CustomButton(
                    text: 'MAKE PAYMENT',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const StripeAccount(),
                        ),
                      );
                    },
                  )
                  : Container(
                    padding: EdgeInsets.all(screenWidth * 0.05),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/icons/infoBadg.png',
                          width: screenWidth * 0.04,
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        Expanded(
                          child: Text(
                            "Waiting for sitter to accept your appointment request. You'll be able to make payment once they confirm.",
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.justify,
                          ),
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

  Widget _buildPaymentItem(String title, String price, {bool isBold = false}) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Outfit',
            ),
          ),
          Text(
            price,
            style: TextStyle(
              fontSize: 18,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Outfit',
            ),
          ),
        ],
      ),
    );
  }
}
