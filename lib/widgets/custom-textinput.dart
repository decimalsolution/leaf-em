import 'package:flutter/material.dart';

typedef ValidationFunction = String? Function(String?);

class CustomTextInput extends StatelessWidget {
  final String placeholder;
  final TextEditingController? controller;
  final bool hasError;
  final TextInputType keyboardType;
  final ValidationFunction? validator;
  final String? errorText;
  final Function(String)? onChanged;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Function()? onEditingComplete;

  const CustomTextInput({
    super.key,
    required this.placeholder,
    this.controller,
    this.hasError = false,
    required this.keyboardType,
    this.validator,
    this.errorText,
    this.onChanged,
    this.focusNode,
    this.textInputAction,
    this.onEditingComplete,
  });

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: size.height * 0.02),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          focusNode: focusNode,
          textInputAction: textInputAction,
          onEditingComplete: onEditingComplete,
          onChanged: onChanged,
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontFamily: 'Outfit',
            fontWeight: FontWeight.w900,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(color: Colors.grey, fontSize: 18),
            contentPadding: EdgeInsets.symmetric(
              vertical:
                  size.height *
                  0.015, // For height similar to the original container
              horizontal: size.width * 0.03,
            ),
            constraints: BoxConstraints(
              maxHeight: size.height * 0.06,
              maxWidth: size.width * 0.88,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(size.width * 0.035),
              borderSide: BorderSide(
                color: const Color(0xFF304D0A),
                width: size.width * 0.003,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(size.width * 0.035),
              borderSide: BorderSide(
                color: hasError ? Colors.red : const Color(0xFF304D0A),
                width: size.width * 0.003,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(size.width * 0.035),
              borderSide: BorderSide(
                color: hasError ? Colors.red : const Color(0xFF304D0A),
                width: size.width * 0.003,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(size.width * 0.035),
              borderSide: BorderSide(
                color: Colors.red,
                width: size.width * 0.003,
              ),
            ),
            isDense: true,
          ),
        ),
        if (hasError && errorText != null)
          Padding(
            padding: EdgeInsets.only(left: size.width * 0.03, top: 4),
            child: Text(
              errorText!,
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontFamily: 'Outfit',
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
      ],
    );
  }
}
