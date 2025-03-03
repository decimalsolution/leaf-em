import 'package:flutter/material.dart';

class EditProfileWidget extends StatefulWidget {
  @override
  _EditProfileWidgetState createState() => _EditProfileWidgetState();
}

class _EditProfileWidgetState extends State<EditProfileWidget> {
  bool isExpanded = false;
  bool isEditing = false;
  String? selectedGender;
  DateTime? selectedDate;

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController dobController = TextEditingController();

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

  void toggleExpand() {
    setState(() {
      if (isEditing) {
        return;
      }
      isExpanded = !isExpanded;
    });
  }

  void startEditing() {
    setState(() {
      isEditing = true;
    });
  }

  void cancelEditing() {
    setState(() {
      isEditing = false;
    });
  }

  void saveChanges() {
    setState(() {
      isEditing = false;
      isExpanded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          ListTile(
            title: GestureDetector(
              onTap: toggleExpand,
              child: Text(
                isEditing ? "Edit Profile Information" : "Profile Information",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
              ),
            ),
            trailing:
                isExpanded && !isEditing
                    ? TextButton(
                      onPressed: startEditing,
                      child: Text(
                        "Edit",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.green[900],
                        ),
                      ),
                    )
                    : (!isExpanded
                        ? IconButton(
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            size: screenWidth * 0.05,
                          ),
                          onPressed: toggleExpand,
                        )
                        : SizedBox()),
          ),
          if (isExpanded)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.03,
                vertical: screenHeight * 0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                    isEditing
                        ? [
                          Text('First Name', style: TextStyle(fontSize: 16)),
                          SizedBox(height: screenHeight * 0.006),
                          buildEditableField("First Name", nameController),
                          Text('Last Name', style: TextStyle(fontSize: 16)),
                          SizedBox(height: screenHeight * 0.006),
                          buildEditableField("Last Name", nameController),
                          Text('Email', style: TextStyle(fontSize: 16)),
                          SizedBox(height: screenHeight * 0.006),
                          buildEditableField("Email", emailController),
                          Text(
                            'Contact Number',
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          buildEditableField(
                            "Contact Number",
                            contactController,
                          ),
                          Text('Gender', style: TextStyle(fontSize: 16)),
                          SizedBox(height: screenHeight * 0.006),
                          buildGenderfield(),
                          SizedBox(height: screenHeight * 0.006),
                          Text('Date of Birth', style: TextStyle(fontSize: 16)),
                          SizedBox(height: screenHeight * 0.006),
                          buildbirthdayfield(),
                        ]
                        : [
                          Text(
                            'Name',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          buildReadOnlyField("Full Name", nameController.text),
                          SizedBox(height: screenHeight * 0.006),
                          Text(
                            'Email',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          buildReadOnlyField(
                            "Email Address",
                            emailController.text,
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          Text(
                            'Contact Number',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          buildReadOnlyField(
                            "Contact ",
                            contactController.text,
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          Text(
                            'Gender',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          buildReadOnlyField("Gender", genderController.text),
                          SizedBox(height: screenHeight * 0.006),
                          Text(
                            'Date of Birth',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          buildReadOnlyField(
                            "Date of Birth",
                            dobController.text,
                          ),
                          SizedBox(height: screenHeight * 0.03),
                        ],
              ),
            ),
          if (isEditing)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.01,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: cancelEditing,
                    child: Text(
                      "CANCEL",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: saveChanges,
                    child: Text(
                      "SAVE CHANGES",
                      style: TextStyle(
                        color: Colors.green[900],
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget buildReadOnlyField(String label, String value) {
    final double screenHeight = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.001),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          Text(value, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget buildEditableField(String label, TextEditingController controller) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.008),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: BorderSide(
              color: Colors.green.shade900,
              width: screenWidth * 0.003,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: BorderSide(
              color: Colors.green.shade900,
              width: screenWidth * 0.0045,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: BorderSide(
              color: Colors.green.shade900,
              width: screenWidth * 0.003,
            ),
          ),
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            vertical: screenHeight * 0.025,
            horizontal: screenWidth * 0.025,
          ),
          hintText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            borderSide: BorderSide(
              color: Colors.green.shade700,
              width: screenWidth * 0.003,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildGenderfield() {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return DropdownButtonFormField<String>(
      menuMaxHeight: screenHeight * 0.2,
      dropdownColor: Colors.white,
      value: selectedGender,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.green[900]!),
          borderRadius: BorderRadius.circular(8),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
          borderSide: BorderSide(
            color: Colors.green.shade900,
            width: screenWidth * 0.003,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
          borderSide: BorderSide(
            color: Colors.green.shade900,
            width: screenWidth * 0.0045,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
          borderSide: BorderSide(
            color: Colors.green.shade900,
            width: screenWidth * 0.003,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          vertical: screenHeight * 0.025,
          horizontal: screenWidth * 0.025,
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
              child: Text(value, style: TextStyle(fontSize: 18)),
            );
          }).toList(),
      onChanged: (newValue) {
        setState(() {
          selectedGender = newValue;
        });
      },
      icon: Icon(Icons.expand_more, color: Colors.black54),
      style: TextStyle(fontSize: 18, color: Colors.black),
    );
  }

  Widget buildbirthdayfield() {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: screenHeight * 0.023,
          horizontal: screenWidth * 0.03,
        ),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.green.shade900,
            width: screenWidth * 0.003,
          ),
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedDate == null
                  ? "Birth Date"
                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
              style: TextStyle(color: Colors.green[900], fontSize: 18),
            ),
            Icon(Icons.calendar_today_outlined, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}
