import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/completed-appointmnet.dart';

class TipScreen extends StatefulWidget {
  const TipScreen({Key? key}) : super(key: key);

  @override
  State<TipScreen> createState() => _TipScreenState();
}

class _TipScreenState extends State<TipScreen> {
  String selectedTip = "20%";

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: -screenWidth * 0.02,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.green[800]),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Tip your Sitter",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: screenHeight * 0.05),
            Image.asset(
              'assets/images/tip-illustration.png',
              width: screenWidth * 0.35,
            ),
            SizedBox(height: screenHeight * 0.02),
            // Tip description
            Text(
              "Do you want to leave a tip for \n Sitter Name?",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontFamily: 'Outfit-Medium'),
            ),
            SizedBox(height: screenHeight * 0.008),
            const Text(
              "Tip your plant sitter to appreciate their care and dedication.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
                fontFamily: 'Outfit-Medium',
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            // Tip options
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTipButton("15%", context),
                _buildTipButton("20%", context),
                _buildTipButton("30%", context),
                _buildTipButton("Other", context),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            // Payment method
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Payment Method",
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        "Change",
                        style: TextStyle(
                          color: AppColors.primaryButton,
                          fontFamily: 'Outfit-Medium',
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.03,
                    vertical: screenHeight * 0.02,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.credit_card, color: AppColors.mediumGreen),
                      SizedBox(width: screenWidth * 0.03),
                      const Expanded(
                        child: Text(
                          "•••• •••• •••• 4865",
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                      Icon(
                        Icons.radio_button_checked,
                        color: AppColors.primaryButton,
                        size: screenWidth * 0.05,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.neutralBeige,
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.015,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.01),
                      ),
                    ),
                    child: const Text(
                      "CANCEL",
                      style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 14),
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.02),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            "Tip sent successfully!",
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              fontSize: 16,
                            ),
                          ),
                          backgroundColor: AppColors.lightGreen,
                        ),
                      );
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return CompletedAppointmnet();
                          },
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.015,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.01),
                      ),
                    ),
                    child: const Text(
                      "SEND TIP",
                      style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }

  Widget _buildTipButton(String tipAmount, BuildContext context) {
    final isSelected = selectedTip == tipAmount;
    final screenWidth = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTip = tipAmount;
        });
      },
      child: Container(
        width: screenWidth * 0.13,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryButton : Colors.white,
          border: Border.all(
            color:
                isSelected ? AppColors.primaryButton : AppColors.primaryButton,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          tipAmount,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}
