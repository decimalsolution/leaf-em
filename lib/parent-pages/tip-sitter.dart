import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class TipScreen extends StatefulWidget {
  const TipScreen({super.key});

  @override
  State<TipScreen> createState() => _TipScreenState();
}

class _TipScreenState extends State<TipScreen> {
  String selectedTip = "15%";
  final TextEditingController _customTipController = TextEditingController();
  final double serviceCost = 100.0;

  @override
  void dispose() {
    _customTipController.dispose();
    super.dispose();
  }

  double calculateTipAmount() {
    if (selectedTip == "Other") {
      if (_customTipController.text.isEmpty) return 0.0;
      try {
        return double.parse(_customTipController.text);
      } catch (e) {
        return 0.0;
      }
    } else {
      double percentage = double.parse(selectedTip.replaceAll('%', '')) / 100;
      return serviceCost * percentage;
    }
  }

  String getTipPercentage() {
    if (selectedTip == "Other" && _customTipController.text.isNotEmpty) {
      try {
        double customAmount = double.parse(_customTipController.text);
        double percentage = (customAmount / serviceCost) * 100;
        return "${percentage.toStringAsFixed(1)}%";
      } catch (e) {
        return "0%";
      }
    } else {
      return selectedTip;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final tipAmount = calculateTipAmount();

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
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: Column(
          children: [
            SingleChildScrollView(
              child: Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: screenHeight * 0.05),
                    Image.asset(
                      'assets/images/tip-illustration.png',
                      width: screenWidth * 0.35,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      "Do you want to leave a tip for \n Sitter Name?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'Outfit-Medium',
                      ),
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
                    if (selectedTip == "Other")
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.1,
                        ),
                        child: TextField(
                          controller: _customTipController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Outfit-Thin',
                            fontWeight: FontWeight.w900,
                          ),
                          decoration: InputDecoration(
                            hintText: "Enter custom tip amount (\$)",
                            hintStyle: TextStyle(
                              color: AppColors.gray,
                              fontSize: 16,
                              fontFamily: 'Outfit-Thin',
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.02,
                              horizontal: screenWidth * 0.04,
                            ),
                            constraints: BoxConstraints(
                              maxHeight: screenHeight * 0.06,
                              maxWidth: screenWidth * 0.88,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.025,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.025,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.025,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.025,
                              ),
                              borderSide: BorderSide(
                                color: Colors.red,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            prefixIcon: Icon(Icons.attach_money),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {});
                          },
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.02,
                      ),
                      child: Text(
                        "Tip amount: \$${tipAmount.toStringAsFixed(2)} (${getTipPercentage()})",
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.mediumGreen,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                    ),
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
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.credit_card,
                                color: AppColors.mediumGreen,
                              ),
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
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(height: screenHeight * 0.02),
            Divider(color: Colors.grey, thickness: screenWidth * 0.003),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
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
                            return MainScreen(initialIndex: 0, userType: '');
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
          if (tipAmount != "Other") {
            _customTipController.clear();
          }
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
