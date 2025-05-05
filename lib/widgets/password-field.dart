import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

typedef ValidationFunction = String? Function(String?);

class PasswordField extends StatefulWidget {
  final String hintText;
  final TextEditingController controller;
  final bool hasError;
  final String? errorText;
  final ValidationFunction? validator;
  final Function(String)? onChanged;
  final TextInputAction? textInputAction;
  final Function()? onEditingComplete;
  final FocusNode? focusNode;

  const PasswordField({
    Key? key,
    this.hintText = 'Password',
    required this.controller,
    this.hasError = false,
    this.errorText,
    this.validator,
    this.onChanged,
    this.textInputAction,
    this.onEditingComplete,
    this.focusNode,
  }) : super(key: key);

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _passwordVisible = false;
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: screenHeight * 0.02),
        TextField(
          controller: widget.controller,
          obscureText: !_passwordVisible,
          keyboardType: TextInputType.visiblePassword,
          focusNode: widget.focusNode,
          textInputAction: widget.textInputAction,
          onEditingComplete: widget.onEditingComplete,
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontFamily: 'Outfit-Thin',
            fontWeight: FontWeight.w900,
          ),
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              fontFamily: 'Outfit-Thin',
              color: Color(0xff6C6963),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
            contentPadding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.02,
              horizontal: screenWidth * 0.04,
            ),
            constraints: BoxConstraints(
              maxHeight: screenHeight * 0.06,
              maxWidth: screenWidth * 0.88,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: const Color(0xFF304D0A),
                width: screenWidth * 0.003,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: widget.hasError ? Colors.red : const Color(0xFF304D0A),
                width: screenWidth * 0.003,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: widget.hasError ? Colors.red : const Color(0xFF304D0A),
                width: screenWidth * 0.003,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: Colors.red,
                width: screenWidth * 0.003,
              ),
            ),
            // isDense: true,
            suffixIcon:
                widget.controller.text.isNotEmpty
                    ? GestureDetector(
                      onTap: () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.02,
                          horizontal: screenWidth * 0.04,
                        ),
                        child: Text(
                          _passwordVisible ? 'Hide' : 'Show',
                          style: const TextStyle(
                            color: Colors.black,
                            fontFamily: 'Outfit-Thin',
                            fontWeight: FontWeight.w900,
                            decoration: TextDecoration.underline,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    )
                    : null,
          ),
        ),
        if (widget.hasError && widget.errorText != null)
          Padding(
            padding: EdgeInsets.only(left: screenWidth * 0.03, top: 4),
            child: Text(
              widget.errorText!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
      ],
    );
  }
}
