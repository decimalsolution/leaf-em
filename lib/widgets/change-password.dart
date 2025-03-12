import 'package:flutter/material.dart';
import 'package:leaf_em/widgets/password-field.dart';

class ChangePasswordWidget extends StatefulWidget {
  @override
  _ChangePasswordWidgetState createState() => _ChangePasswordWidgetState();
}

class _ChangePasswordWidgetState extends State<ChangePasswordWidget> {
  bool isExpanded = false;
  bool isChanging = false;

  TextEditingController oldPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  void toggleExpand() {
    setState(() {
      if (isChanging) return;
      isExpanded = !isExpanded;
    });
  }

  void startEditing() {
    setState(() {
      isChanging = true;
    });
  }

  void cancelEditing() {
    setState(() {
      isChanging = false;
    });
  }

  void saveChanges() {
    setState(() {
      isChanging = false;
      isExpanded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.02),
      ),
      child: Column(
        children: [
          ListTile(
            title: GestureDetector(
              onTap: toggleExpand,
              child: Text(
                isChanging ? "Change Password" : "Password Setting",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
              ),
            ),
            trailing:
                isExpanded && !isChanging
                    ? TextButton(
                      onPressed: startEditing,
                      child: Text(
                        "Change",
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
                children:
                    isChanging
                        ? [
                          Text(
                            "Forget your password? Logout, and follow the 'forgot password' steps from the login screen.",
                          ),
                          PasswordField(
                            hintText: "Current Password*",
                            controller: oldPasswordController,
                          ),
                          PasswordField(
                            hintText: "New Password*",
                            controller: newPasswordController,
                          ),
                          PasswordField(
                            hintText: "Confirm New Password*",
                            controller: confirmPasswordController,
                          ),
                        ]
                        : [buildReadOnlyField("Current Password", "*********")],
              ),
            ),
          if (isChanging)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                    onPressed: cancelEditing,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }

  Widget buildPasswordField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: controller,
        obscureText: true,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
