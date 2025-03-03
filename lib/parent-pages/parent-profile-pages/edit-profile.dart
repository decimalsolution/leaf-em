import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class EditProfileWidget extends StatefulWidget {
  @override
  _EditProfileWidgetState createState() => _EditProfileWidgetState();
}

class _EditProfileWidgetState extends State<EditProfileWidget> {
  bool isExpanded = false;
  bool isEditing = false;

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController dobController = TextEditingController();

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
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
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
                          buildEditableField("Gender", genderController),
                          Text('Date of Birth', style: TextStyle(fontSize: 16)),
                          SizedBox(height: screenHeight * 0.006),
                          buildEditableField("Date of Birth", dobController),
                        ]
                        : [
                          buildReadOnlyField("Full Name", nameController.text),
                          buildReadOnlyField("Email", emailController.text),
                          buildReadOnlyField(
                            "Contact Number",
                            contactController.text,
                          ),
                          buildReadOnlyField("Gender", genderController.text),
                          buildReadOnlyField(
                            "Date of Birth",
                            dobController.text,
                          ),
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
                        color: Colors.black,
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
                        color: Color(0xFFC45632),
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
}
