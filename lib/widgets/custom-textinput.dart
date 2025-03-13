import 'package:flutter/material.dart';

class CustomTextInput extends StatelessWidget {
  final String placeholder;
  final TextEditingController? controller;
  final bool hasError;

  const CustomTextInput({
    super.key,
    required this.placeholder,
    this.controller,
    this.hasError = false,
    required TextInputType keyboardType,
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
          color: hasError ? Colors.red : const Color(0xFF304D0A),
          width: size.width * 0.003,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
          contentPadding: EdgeInsets.only(left: size.width * 0.03),
          border: InputBorder.none,
        ),
        style: TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontFamily: 'Outfit',
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
