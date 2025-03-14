import 'package:flutter/material.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-onboarding.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/radial-stepper.dart';

class SitterBackground extends StatefulWidget {
  final String userType;

  const SitterBackground({super.key, required this.userType});

  @override
  _SitterBackgroundState createState() => _SitterBackgroundState();
}

class _SitterBackgroundState extends State<SitterBackground> {
  final TextEditingController sitterBioController = TextEditingController();
  final TextEditingController sitterExperienceController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.05,
                  vertical: screenHeight * 0.02,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add Biography',
                      style: TextStyle(
                        fontSize: 30,
                        color: Colors.green[600],
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    RadialStepper(
                      currentStep: 3,
                      totalSteps: 3,
                      size: 60,
                      progressColor: Color(0xFF76AF2A),
                      backgroundColor: Colors.grey,
                      textStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.05),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Text(
              //       'Leaf\'',
              //       style: TextStyle(
              //         fontSize: 30,
              //         color: Colors.green[900],
              //         fontWeight: FontWeight.w900,
              //       ),
              //     ),
              //     Text(
              //       ' Em',
              //       style: TextStyle(
              //         fontSize: 30,
              //         color: Colors.green[500],
              //         fontWeight: FontWeight.w900,
              //       ),
              //     ),
              //   ],
              // ),
              Center(
                child: Text(
                  'Profile Information',
                  style: TextStyle(
                    fontSize: 30,
                    color: Colors.green[600],
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          'Biography',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' *',
                          style: TextStyle(color: Colors.red, fontSize: 18),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    TextField(
                      controller: sitterBioController,
                      maxLines: 4,
                      maxLength: 500,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Outfit',
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText:
                            'Write a brief bio about your experience with plants.',
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 18,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w900,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.05,
                          ),
                          borderSide: BorderSide(
                            color: Color(0xFF304D0A),
                            width: screenWidth * 0.005,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.035,
                          ),
                          borderSide: BorderSide(
                            color: Color(0xFF304D0A),
                            width: screenWidth * 0.003,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.035,
                          ),
                          borderSide: BorderSide(
                            color: Color(0xFF304D0A),
                            width: screenWidth * 0.002,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          'Years of Experience',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' *',
                          style: TextStyle(color: Colors.red, fontSize: 18),
                        ),
                      ],
                    ),
                    CustomTextInput(
                      placeholder: 'Enter years of experience (e.g. 3)',
                      controller: sitterExperienceController,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          'Select Skills',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' *',
                          style: TextStyle(color: Colors.red, fontSize: 18),
                        ),
                      ],
                    ),
                    CustomSearchableDropdown(
                      hintText: 'Select Skills',
                      items: [
                        'Watering',
                        'Pruning',
                        'Repotting',
                        'Pest Control',
                        'Fertilizing',
                        'Indoor Plants',
                        'Outdoor Plants',
                        'Plant Identification',
                      ],
                      selectedItems: [],
                      // onChanged: (value) {
                      //   setState(() {
                      //     selectedSkills = value as List<String>;
                      //   });
                      // },
                    ),
                    SizedBox(height: screenHeight * 0.05),
                    CustomButton(
                      text: 'SAVE AND CONTINUE',
                      onPressed: () {
                        // if (widget.userType == 'Plant Sitter') {
                        //   if (sitterBioController.text.isEmpty ||
                        //       sitterExperienceController.text.isEmpty ||
                        //       selectedSkills.isEmpty) {
                        //     ScaffoldMessenger.of(context).showSnackBar(
                        //       SnackBar(
                        //         content: Text('Please fill in all fields'),
                        //       ),
                        //     );
                        //     return;
                        //   }
                        // }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return SitterOnboarding();
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
            // ],
          ),
        ),
      ),
    );
  }
}
