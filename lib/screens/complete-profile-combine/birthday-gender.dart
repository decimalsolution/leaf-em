import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';
import 'package:image_picker/image_picker.dart';

class BirthdayScreen extends StatefulWidget {
  final String userType;

  const BirthdayScreen({super.key, required this.userType});

  @override
  _BirthdayScreenState createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends State<BirthdayScreen> {
  DateTime? selectedDate;
  String? selectedGender;

  void _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  File? _image;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.05,
            vertical: size.height * 0.02,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Spacer(),
                  Text(
                    widget.userType == 'Plant Parent'
                        ? 'Parent Profile Compeletion'
                        : 'Sitter Profile Compeletion',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.green[600],
                    ),
                  ),
                  Spacer(),
                  // InkWell(
                  //   onTap: () {
                  //     Navigator.of(context).push(
                  //       MaterialPageRoute(
                  //         builder:
                  //             (context) => AddresstoCompleteProfile(
                  //               userType: widget.userType,
                  //             ),
                  //       ),
                  //     );
                  //   },
                  //   child: Align(
                  //     alignment: Alignment.topRight,
                  //     child: Text(
                  //       "SKIP",
                  //       style: TextStyle(
                  //         color: Colors.green[700],
                  //         fontWeight: FontWeight.w700,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              SizedBox(height: size.height * 0.013),
              // ProfileStepper(userType: widget.userType),
              Divider(
                color: Color(0xFFC45632),
                thickness: size.height * 0.002,
                endIndent: size.width * 0.43,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Set your profile picture",
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: const Color.fromARGB(255, 68, 163, 69),
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.01),
              Text(
                "This photo will be added to your profile and shared with others during appointments.",
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: size.height * 0.02),
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: SizedBox(
                    width: size.width * 0.4,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(size.width * 0.2),
                          child:
                              _image != null
                                  ? Image.file(
                                    _image!,
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                  : Container(
                                    width: 120,
                                    height: 120,
                                    color: Colors.grey[300],
                                    child: Icon(
                                      Icons.person_sharp,
                                      size: size.width * 0.2,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                        ),
                        Positioned(
                          bottom: -size.height * 0.01,
                          right: size.width * 0.08,
                          child: CircleAvatar(
                            backgroundColor: Color(0xFFC45600),
                            radius: 20,
                            child: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Container(
                padding: EdgeInsets.only(
                  left: size.width * 0.035,
                  right: size.width * 0.035,
                  top: size.height * 0.03,
                  bottom: size.height * 0.03,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "How do you identify?",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    DropdownButtonFormField<String>(
                      menuMaxHeight: size.height * 0.2,
                      dropdownColor: Colors.white,
                      value: selectedGender,
                      hint: Text(
                        'Gender',
                        style: TextStyle(fontSize: 18, fontFamily: 'Unbounded'),
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.green[900]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.green[900]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.03,
                          vertical: size.height * 0.015,
                        ),
                      ),
                      items:
                          [
                            "Male",
                            "Female",
                            "Transgender Male",
                            "Transgender Female",
                            "Non-Binary",
                            "Gender not listed",
                            "Prefer not to share",
                          ].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                value,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Unbounded',
                                ),
                              ),
                            );
                          }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          selectedGender = newValue;
                        });
                      },
                      icon: Icon(Icons.expand_more, color: Colors.black54),
                      style: TextStyle(fontSize: 18, color: Colors.black),
                    ),
                  ],
                ),
              ),
              SizedBox(height: size.height * 0.02),
              Container(
                padding: EdgeInsets.only(
                  left: size.width * 0.035,
                  right: size.width * 0.035,
                  top: size.height * 0.03,
                  bottom: size.height * 0.03,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Tell us your birthday",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    GestureDetector(
                      onTap: () => _selectDate(context),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: size.height * 0.015,
                          horizontal: size.width * 0.03,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green[900]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedDate == null
                                  ? "Birth Date"
                                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                              ),
                            ),
                            Icon(
                              Icons.calendar_today_outlined,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: size.height * 0.02),
              Spacer(),
              ButtonAble(
                text: "Next",
                onPressed:
                    selectedDate != null && selectedGender != null
                        ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => AddresstoCompleteProfile(
                                    userType: widget.userType,
                                  ),
                            ),
                          );
                        }
                        : null,
              ),
              SizedBox(height: size.height * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}
