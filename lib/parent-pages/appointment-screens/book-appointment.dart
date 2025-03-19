import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/filters.dart';

class BookAppointmnet extends StatefulWidget {
  const BookAppointmnet({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _BookAppointmnetState createState() => _BookAppointmnetState();
}

class _BookAppointmnetState extends State<BookAppointmnet> {
  bool showInfoBox = true;
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Book an Appointment",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
              color: AppColors.darkGreen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row(
                  //   children: [
                  //     IconButton(
                  //       icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                  //       onPressed: () => Navigator.pop(context),
                  //     ),
                  //     Padding(
                  //       padding: const EdgeInsets.only(left: 10.0),
                  //       child: Text(
                  //         "Book an Appointment",
                  //         style: TextStyle(
                  //           color: Colors.white,
                  //           fontSize: 20,
                  //           fontWeight: FontWeight.bold,
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  Text(
                    "Your Location",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontFamily: 'Outfit-Medium',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Text(
                    "Click on edit to add your location",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontFamily: 'Outfit-Medium',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search',
                            hintStyle: TextStyle(
                              color: AppColors.gray,
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                              // fontWeight: FontWeight.w900,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.black54,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      // Container(
                      //   padding: EdgeInsets.all(10),
                      //   decoration: BoxDecoration(
                      //     color: Colors.white,
                      //     borderRadius: BorderRadius.circular(10),
                      //   ),
                      //   child: Icon(Icons.tune, color: Colors.black54),
                      // ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => FilterScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(10),
                          child: Icon(
                            Icons.tune,
                            color: Colors.white,
                            size: screenWidth * 0.07,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                ],
              ),
            ),
            if (showInfoBox)
              Container(
                padding: EdgeInsets.all(screenWidth * 0.03),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppColors.darkGreen),
                    SizedBox(width: screenWidth * 0.02),
                    Expanded(
                      child: Text(
                        'Be sure to select a saved address to use your saved entry instructions! Otherwise, you\'ll need to tell your sitter via chat how to enter your property.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.darkGreen,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          showInfoBox = false;
                        });
                      },
                      child: Icon(
                        Icons.close,
                        color: Colors.black,
                        size: screenWidth * 0.06,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
