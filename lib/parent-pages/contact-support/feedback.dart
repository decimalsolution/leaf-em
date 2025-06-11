import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  _FeedbackScreenState createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  TextEditingController subjectController = TextEditingController();
  TextEditingController messageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.darkGreen,
            size: screenWidth * 0.04,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "Feedback",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
        titleSpacing: screenWidth * -0.03,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(screenWidth * 0.038),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Heading
            Text(
              "We'd to hear from your!",
              style: TextStyle(
                color: AppColors.neutralGray,
                fontSize: 24,
                fontFamily: 'Outfit-Medium',
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Subject",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Oufit-Medium',
                color: Colors.black,
              ),
            ),
            SizedBox(height: screenWidth * 0.02),
            CustomTextInput(
              placeholder: "What's on your mind?",
              maxLines: 1,
              controller: subjectController,
              keyboardType: TextInputType.text,
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Message",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Oufit-Medium',
                color: Colors.black,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
              child: TextField(
                controller: messageController,
                maxLines: 6,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontFamily: 'Outfit-Thin',
                  fontWeight: FontWeight.w900,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Your thoughts here...",
                  hintStyle: TextStyle(
                    color: AppColors.gray,
                    fontSize: 18,
                    fontFamily: 'Outfit-Thin',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    borderSide: BorderSide(
                      color: Colors.green.shade900,
                      width: screenWidth * 0.005,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    borderSide: BorderSide(
                      color: Colors.green.shade900,
                      width: screenWidth * 0.003,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    borderSide: BorderSide(
                      color: Colors.green.shade900,
                      width: screenWidth * 0.003,
                    ),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    borderSide: BorderSide(
                      color: Colors.green.shade900,
                      width: screenWidth * 0.003,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    borderSide: BorderSide(
                      color: AppColors.coral,
                      width: screenWidth * 0.003,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            CustomButton(
              text: 'SUBMIT',
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Feedback submitted!",
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Outfit-Medium',
                        fontSize: 18,
                      ),
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
