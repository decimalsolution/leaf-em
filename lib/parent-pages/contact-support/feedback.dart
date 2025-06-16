import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/utils/validators.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  _FeedbackScreenState createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  TextEditingController subjectController = TextEditingController();
  TextEditingController messageController = TextEditingController();
  String? _subjectError;
  String? _messageError;

  @override
  void initState() {
    super.initState();
    subjectController.addListener(_validateSubject);
    messageController.addListener(_validateMessage);
  }

  @override
  void dispose() {
    subjectController.dispose();
    messageController.dispose();
    super.dispose();
  }

  void _validateSubject() {
    setState(() {
      _subjectError = Validators.validateFeedbackSubject(
        subjectController.text,
      );
    });
  }

  void _validateMessage() {
    setState(() {
      _messageError = Validators.validateFeedbackMessage(
        messageController.text,
      );
    });
  }

  bool _validateForm() {
    _validateSubject();
    _validateMessage();
    return _subjectError == null && _messageError == null;
  }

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
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: CustomButton(
          text: 'SUBMIT',
          onPressed: () {
            if (_validateForm()) {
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
            }
          },
        ),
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
              hasError: _subjectError != null,
              errorText: _subjectError,
              inputFormatters: [LengthLimitingTextInputFormatter(30)],
              onChanged: (value) {
                if (_subjectError != null) {
                  setState(() {
                    _subjectError = null;
                  });
                }
              },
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
            CustomTextInput(
              placeholder: 'Your thoughts here......',
              keyboardType: TextInputType.text,
              maxLines: 5,
              controller: messageController,
              hasError: _messageError != null,
              errorText: _messageError,
              onChanged: (value) {
                if (_messageError != null) {
                  setState(() {
                    _messageError = null;
                  });
                }
              },
            ),
            // SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }
}
