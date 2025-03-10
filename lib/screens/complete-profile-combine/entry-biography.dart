import 'package:flutter/material.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class EnteryInst extends StatefulWidget {
  final String userType;

  const EnteryInst({super.key, required this.userType});

  @override
  _EnteryInstState createState() => _EnteryInstState();
}

class _EnteryInstState extends State<EnteryInst> {
  final TextEditingController apartmentNumberController =
      TextEditingController();
  final TextEditingController entryInstructionsController =
      TextEditingController();
  final TextEditingController sitterBioController = TextEditingController();
  final TextEditingController sitterExperienceController =
      TextEditingController();

  final List<String> availableSkills = [
    'Watering',
    'Pruning',
    'Repotting',
    'Pest Control',
    'Fertilizing',
    'Indoor Plants',
    'Outdoor Plants',
  ];
  List<String> selectedSkills = [];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.green[900]),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return MainScreen(userType: widget.userType);
                  },
                ),
              );
            },
            child: Text(
              "SKIP",
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Leaf\'',
                      style: TextStyle(
                        fontSize: 30,
                        color: Colors.green[900],
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      ' Em',
                      style: TextStyle(
                        fontSize: 30,
                        color: Colors.green[500],
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                Center(
                  child: Text(
                    widget.userType == 'Plant Parent'
                        ? 'Add Entry Instructions'
                        : 'Sitter Profile',
                    style: TextStyle(
                      fontSize: 30,
                      color: Colors.green[600],
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                if (widget.userType == 'Plant Parent') ...[
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextInput(
                          placeholder: 'Apartment Number',
                          controller: apartmentNumberController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'Entry Instructions',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'This will be kept confidential until the day of your appointment, and be hidden again afterwards to protect your privacy.',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  TextField(
                    controller: entryInstructionsController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText:
                          'Let your sitter know how to get into your home. Please include any gate codes, alarm codes, key locations, or anything else that will help them get in.',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.05),
                        borderSide: BorderSide(
                          color: Color(0xFF304D0A),
                          width: screenWidth * 0.005,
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
                ] else if (widget.userType == 'Plant Sitter') ...[
                  // Biography
                  Text(
                    'Biography',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextField(
                    controller: sitterBioController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText:
                          'Write a brief bio about your experience with plants.',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.05),
                        borderSide: BorderSide(
                          color: Color(0xFF304D0A),
                          width: screenWidth * 0.005,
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
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'Years of Experience',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  CustomTextInput(
                    placeholder: 'Enter years of experience (e.g., 3)',
                    controller: sitterExperienceController,
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  // Skills Selection
                  Text(
                    'Select Skills',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  CustomSearchableDropdown(
                    items: availableSkills,
                    selectedItems: selectedSkills,
                    onChanged: (value) {
                      setState(() {
                        selectedSkills = value as List<String>;
                      });
                    },
                    hintText: 'Select Skills',
                  ),
                ],
                SizedBox(height: screenHeight * 0.05),
                CustomButton(
                  text: 'SAVE AND CONTINUE',
                  onPressed: () {
                    if (widget.userType == 'Plant Sitter') {
                      if (sitterBioController.text.isEmpty ||
                          sitterExperienceController.text.isEmpty ||
                          selectedSkills.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Please fill in all fields')),
                        );
                        return;
                      }
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return MainScreen(userType: widget.userType);
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
