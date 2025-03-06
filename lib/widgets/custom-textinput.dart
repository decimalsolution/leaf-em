import 'package:flutter/material.dart';

class CustomTextInput extends StatelessWidget {
  final String placeholder;
  final TextEditingController? controller;

  const CustomTextInput({
    super.key,
    required this.placeholder,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Container(
      height: size.height * 0.06,
      width: size.width * 0.88,
      margin: EdgeInsets.only(top: size.height * 0.02),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.035),
        border: Border.all(
          color: const Color(0xFF304D0A),
          width: size.width * 0.0035,
        ),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 18),
          contentPadding: EdgeInsets.only(left: size.width * 0.03),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
