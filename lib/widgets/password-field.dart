import 'package:flutter/material.dart';

class PasswordField extends StatefulWidget {
  final String hintText;

  const PasswordField({
    Key? key,
    this.hintText = 'Password',
    required TextEditingController controller,
  }) : super(key: key);

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _passwordVisible = false;
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
          width: screenWidth * 0.003,
        ),
      ),
      padding: EdgeInsets.only(right: screenWidth * 0.03),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              obscureText: !_passwordVisible,
              keyboardType: TextInputType.visiblePassword,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  fontFamily: 'Outfit',
                  color: Colors.grey,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
                contentPadding: EdgeInsets.only(left: screenWidth * 0.03),
                border: InputBorder.none,
              ),
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontFamily: 'Outfit',
                fontWeight: FontWeight.w900,
              ),
              onChanged: (value) {
                setState(() {
                  _controller.text = value;
                });
              },
            ),
          ),
          if (_controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                setState(() {
                  _passwordVisible = !_passwordVisible;
                });
              },
              child: Text(
                _passwordVisible ? 'Hide' : 'Show',
                style: const TextStyle(
                  color: Colors.black,
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w900,
                  decoration: TextDecoration.underline,
                  fontSize: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
