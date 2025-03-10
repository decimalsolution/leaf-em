import 'package:flutter/material.dart';
import 'package:leaf_em/screens/complete-profile-combine/profile-picture.dart';
import 'package:leaf_em/widgets/button-able-disable.dart';

class BirthdayScreen extends StatefulWidget {
  final String userType; // Already defined to receive userType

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
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) => ProfilePictureScreen(
                            userType: widget.userType,
                          ), // Pass userType
                    ),
                  );
                },
                child: Align(
                  alignment: Alignment.topRight,
                  child: Text(
                    "SKIP",
                    style: TextStyle(
                      color: Colors.green[700],
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.02),
              Divider(
                color: Colors.amber,
                thickness: size.height * 0.002,
                endIndent: size.width * 0.67,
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
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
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
                                color: Colors.green[900],
                                fontSize: 18,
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
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    DropdownButtonFormField<String>(
                      menuMaxHeight: size.height * 0.2,
                      dropdownColor: Colors.white,
                      value: selectedGender,
                      hint: Text('Gender'),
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
                                style: TextStyle(fontSize: 18),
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
              Spacer(),
              ButtonAble(
                text: "Next",
                onPressed:
                    selectedDate != null && selectedGender != null
                        ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => ProfilePictureScreen(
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
