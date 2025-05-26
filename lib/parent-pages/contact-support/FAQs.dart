import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class FAQsScreen extends StatefulWidget {
  const FAQsScreen({super.key});

  @override
  _FAQsScreenState createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  final List<Map<String, String>> faqs = [
    {
      "question": "How do I reset my password?",
      "answer":
          "Go to settings, click on 'Change Password', and follow the instructions.",
    },
    {
      "question": "How can I contact customer support?",
      "answer":
          "You can contact us through email or the 'Contact Support' section in the app.",
    },
    {
      "question": "Can I delete my account?",
      "answer":
          "Yes, go to 'Account Settings' and select 'Delete Account'. Note: This action is irreversible.",
    },
    {
      "question": "How do I update my payment method?",
      "answer":
          "Navigate to 'Payment Settings' and update your card details securely.",
    },
  ];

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
        titleSpacing: screenWidth * -0.03,
        title: Text(
          "FAQs",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.038),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "How can we help you?",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w400,
                fontFamily: 'Outfit-Medium',
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              "General",
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Outfit-Medium',
                color: Colors.grey[900],
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: faqs.length,
                itemBuilder: (context, index) {
                  return FAQItem(
                    question: faqs[index]["question"]!,
                    answer: faqs[index]["answer"]!,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FAQItem extends StatefulWidget {
  final String question;
  final String answer;

  const FAQItem({super.key, required this.question, required this.answer});

  @override
  _FAQItemState createState() => _FAQItemState();
}

class _FAQItemState extends State<FAQItem> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
      child: ExpansionTile(
        title: Text(
          widget.question,
          style: TextStyle(
            fontSize: 16,
            color: Colors.black,
            fontFamily: 'Outfit-Medium',
          ),
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.02),
            child: Container(
              padding: EdgeInsets.all(screenWidth * 0.02),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Text(
                widget.answer,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontFamily: 'Outfit-Light',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
