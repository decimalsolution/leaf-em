import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/dialogue-boxes/submit-review.dart';
import 'package:leaf_em/parent-pages/tip-sitter.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class WriteReviewScreen extends StatefulWidget {
  final String userType;

  const WriteReviewScreen({super.key, required this.userType});
  @override
  _WriteReviewScreenState createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  int _rating = 0;
  final TextEditingController _feedbackController = TextEditingController();

  void _setRating(int rating) {
    setState(() {
      _rating = rating;
    });
  }

  void _submitReview() {
    showDialog(context: context, builder: (context) => SubmitReview());
    if (widget.userType == 'parent') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => TipScreen()),
      );
    } else if (widget.userType == 'sitter') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MainScreen(userType: '')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppColors.darkGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Write a Review',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontSize: 20,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          children: [
            SingleChildScrollView(
              child: Expanded(
                child: Column(
                  children: [
                    Container(
                      width: screenWidth * 0.35,
                      height: screenWidth * 0.35,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4.0,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        child: Image.asset(
                          'assets/images/profile.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      'How was your experience with\n Sitter/Parent Name?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < _rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: screenWidth * 0.07,
                          ),
                          onPressed: () => _setRating(index + 1),
                        );
                      }),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'How did we do?',
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          fontSize: 16,
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    TextField(
                      controller: _feedbackController,
                      maxLines: 5,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontFamily: 'Outfit-Thin',
                        fontWeight: FontWeight.w900,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Type here...',
                        hintStyle: TextStyle(
                          color: AppColors.gray,
                          fontSize: 16,
                          fontFamily: 'Outfit-Thin',
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                          borderSide: BorderSide(color: AppColors.darkGreen),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                          borderSide: BorderSide(color: AppColors.darkGreen),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Spacer(),
            Divider(
              color: Colors.grey.shade300,
              thickness: screenWidth * 0.005,
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: screenWidth * 0.4,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.1,
                        vertical: screenHeight * 0.013,
                      ),
                      side: BorderSide(color: AppColors.darkGreen),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: AppColors.darkGreen),
                        borderRadius: BorderRadius.circular(screenWidth * 0.02),
                      ),
                    ),
                    child: Text(
                      'CANCEL',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.05),
                SizedBox(
                  width: screenWidth * 0.4,
                  child: CustomButton(
                    text: 'SUBMIT',
                    onPressed: () {
                      _submitReview();
                    },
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
}
