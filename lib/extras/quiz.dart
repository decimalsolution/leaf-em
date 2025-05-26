// Row(
//   children: [
//     Expanded(
//   child: TextField(
//     decoration: InputDecoration(
//       hintText: 'Search',
//       hintStyle: TextStyle(
//         color: AppColors.gray,
//         fontSize: 16,
//         fontFamily: 'Outfit-Medium',
//       ),
//       filled: true,
//       fillColor: Colors.white,
//       prefixIcon: Icon(
//         Icons.search,
//         color: Colors.black54,
//       ),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(
//           screenWidth * 0.03,
//         ),
//         borderSide: BorderSide.none,
//       ),
//     ),
//     onChanged: (value) {
//       setState(() {
//         selectedLocation =
//             value.isEmpty ? "Location" : value;
//       });
//     },
//   ),
// ),
//     SizedBox(width: screenWidth * 0.02),
//     IconButton(
//       onPressed: () {
//         showModalBottomSheet(
//           context: context,
//           isScrollControlled: true,
//           backgroundColor: Colors.transparent,
//           builder: (context) => FilterScreen(),
//         ).then((result) {
//           if (result != null) {
//             setState(() {
//               if (result is Map) {
//                 selectedServices =
//                     (result['services'] as List<dynamic>)
//                         .cast<String>();
//                 if (result['location'] != null) {
//                   selectedLocation =
//                       result['location'] as String;
//                 }
//               } else {
//                 selectedServices = result as List<String>;
//               }
//             });
//           }
//         });
//       },
//       icon: Image.asset(
//         'assets/icons/Filter.png',
//         width: screenWidth * 0.07,
//         height: screenHeight * 0.04,
//       ),
//     ),
//   ],
// ),

import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/quiz-screens/test-screen.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class Quiz extends StatefulWidget {
  final String userType;
  const Quiz({super.key, required this.userType});

  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        title: Text(
          'Ready to take the Quiz?',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Text(
            //   'Ready to take the quiz?',
            //   style: TextStyle(
            //     fontSize: 18,
            //     color: AppColors.lightGreen,
            //     fontFamily: 'Outfit-Bold',
            //   ),
            // ),
            Image.asset(
              'assets/images/plants.png',
              height: screenHeight * 0.25,
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              'Test your knowledge with a quiz!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.mediumGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              'You need to score at least 80% to pass the quiz and start accepting appointments. You can retake the quiz only three times!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontFamily: 'Outfit-Thin',
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.1,
                vertical: screenHeight * 0.02,
              ),
              child: CustomButton(
                text: 'START QUIZ',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TestScreen()),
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
