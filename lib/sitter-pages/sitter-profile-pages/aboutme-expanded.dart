import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/multiple-selection-field.dart';

class AboutMeExpanded extends StatefulWidget {
  const AboutMeExpanded({super.key});

  @override
  _AboutMeExpandedState createState() => _AboutMeExpandedState();
}

class _AboutMeExpandedState extends State<AboutMeExpanded> {
  bool isProfileExpanded = false;
  bool isPasswordExpanded = false;
  bool isAboutMeExpanded = false;
  bool isEditingAboutMe = false;

  TextEditingController biographyController = TextEditingController();
  TextEditingController experienceController = TextEditingController();
  String? selectedSkill;

  List<String> skillOptions = [
    'Watering',
    'Pruning',
    'Repotting',
    'Pest Control',
    'Fertilizing',
    'Indoor Plants',
    'Outdoor Plants',
    'Plant Identification',
  ];

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.02),
      ),
      child: ExpansionTile(
        title: Text(
          "About Me",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            fontFamily: 'Outfit-Medium',
          ),
        ),
        initiallyExpanded: isAboutMeExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            isAboutMeExpanded = expanded;
            if (!expanded) {
              isEditingAboutMe = false;
            }
          });
        },
        trailing:
            isAboutMeExpanded
                ? isEditingAboutMe
                    ? SizedBox.shrink()
                    : TextButton(
                      onPressed: () {
                        setState(() {
                          isEditingAboutMe = true;
                        });
                      },
                      child: Text(
                        "Edit",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          fontFamily: 'Outfit-Light',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    )
                : IconButton(
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    size: screenWidth * 0.05,
                    color: AppColors.darkGreen,
                  ),
                  onPressed: () {
                    setState(() {
                      isAboutMeExpanded = !isAboutMeExpanded;
                    });
                  },
                ),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: screenHeight * 0,
            ),
            child:
                isEditingAboutMe
                    ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextInput(
                          placeholder: 'Biography',
                          keyboardType: TextInputType.text,
                          controller: biographyController,
                          maxLines: 3,
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        MultipleSelectionField(
                          hintText: "Skills",
                          items: skillOptions,
                          selectedItems:
                              selectedSkill != null
                                  ? selectedSkill!.split(", ")
                                  : [],
                          onChanged: (selectedItems) {
                            setState(() {
                              selectedSkill = selectedItems.join(", ");
                            });
                          },
                        ),
                        // DropdownButtonFormField<String>(
                        //   value: selectedSkill,
                        //   onChanged: (String? newValue) {
                        //     setState(() {
                        //       selectedSkill = newValue!;
                        //     });
                        //   },
                        //   items:
                        //       skillOptions.map((String skill) {
                        //         return DropdownMenuItem<String>(
                        //           value: skill,
                        //           child: Text(
                        //             skill,
                        //             style: TextStyle(
                        //               fontSize: 18,
                        //               fontFamily: 'Outfit-Light',
                        //               color: Colors.black,
                        //             ),
                        //           ),
                        //         );
                        //       }).toList(),
                        //   decoration: InputDecoration(
                        //     hintText: "Skills",
                        //     hintStyle: TextStyle(
                        //       fontSize: 18,
                        //       fontFamily: 'Outfit-Light',
                        //       color: Colors.black,
                        //     ),
                        //     border: OutlineInputBorder(),
                        //   ),
                        // ),
                        SizedBox(height: screenHeight * 0.02),
                        CustomTextInput(
                          placeholder: 'Years of Experience',
                          keyboardType: TextInputType.number,
                          controller: experienceController,
                          maxLines: 1,
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.01,
                            vertical: screenHeight * 0.01,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    isEditingAboutMe = false;
                                  });
                                },
                                child: Text(
                                  "CANCEL",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGray,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    isEditingAboutMe = false;
                                    isAboutMeExpanded = false;
                                  });
                                },
                                child: Text(
                                  "SAVE CHANGES",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildReadOnlyField("Biography", "------"),
                        SizedBox(height: 16),
                        buildReadOnlyField("Skills", "------"),
                        SizedBox(height: 16),
                        buildReadOnlyField("Years of Experience", "------"),
                      ],
                    ),
          ),
        ],
      ),
    );
  }

  Widget buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-Light',
              color: Colors.black,
            ),
          ),
        ),
        SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-Light',
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}
