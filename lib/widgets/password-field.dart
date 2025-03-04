import 'package:flutter/material.dart';

class PasswordField extends StatefulWidget {
  final String hintText;

  const PasswordField({Key? key, this.hintText = "Password*"})
    : super(key: key);

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _passwordVisible = false;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      height: screenHeight * 0.06,
      width: screenWidth * 0.88,
      margin: EdgeInsets.only(top: screenHeight * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.035),
        border: Border.all(
          color: Color(0xFF304D0A),
          width: screenWidth * 0.0035,
        ),
      ),
      padding: EdgeInsets.only(right: screenWidth * 0.03),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              obscureText: !_passwordVisible,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(color: Colors.grey, fontSize: 18),
                contentPadding: EdgeInsets.only(left: screenWidth * 0.03),
                border: InputBorder.none,
              ),
              style: const TextStyle(fontSize: 20),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _passwordVisible = !_passwordVisible;
              });
            },
            child:
            // Icon(
            //   _passwordVisible ? Icons.visibility : Icons.visibility_off,
            // ),
            Text(
              _passwordVisible ? 'Hide' : 'Show',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w300,
                decoration: TextDecoration.underline,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
