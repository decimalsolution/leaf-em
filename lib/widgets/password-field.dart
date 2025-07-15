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
    super.key,
    this.hintText = 'Password',
    required this.controller,
    this.hasError = false,
    this.errorText,
    this.validator,
    this.onChanged,
    this.textInputAction,
    this.onEditingComplete,
    this.focusNode,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          obscureText: !_passwordVisible,
          keyboardType: TextInputType.visiblePassword,
          focusNode: widget.focusNode,
          textInputAction: widget.textInputAction,
          onEditingComplete: widget.onEditingComplete,
          onChanged: widget.onChanged,
          validator: widget.validator,
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontFamily: 'Outfit-Medium',
            fontWeight: FontWeight.w500,
            height: 1.4, // Match CustomTextInput line height
          ),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.018, // Match CustomTextInput exactly
              horizontal: screenWidth * 0.04,
            ),
            floatingLabelBehavior: FloatingLabelBehavior.never,
            label: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: widget.hintText.replaceAll('*', '').trim(),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      fontWeight: FontWeight.w400,
                      height: 1.4, // Match CustomTextInput line height
                    ),
                  ),
                  if (widget.hintText.contains('*'))
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 16, // Match CustomTextInput font size
                        fontWeight: FontWeight.bold,
                        height: 1.4, // Match CustomTextInput line height
                      ),
                    ),
                ],
              ),
            ),
            constraints: BoxConstraints(
              minHeight:
                  screenHeight * 0.055, // Match CustomTextInput minHeight
              maxWidth: screenWidth * 0.88,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: AppColors.darkGreen,
                width: screenWidth * 0.003,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: widget.hasError ? AppColors.coral : AppColors.darkGreen,
                width: screenWidth * 0.003,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: widget.hasError ? AppColors.coral : AppColors.darkGreen,
                width: screenWidth * 0.003,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: AppColors.coral,
                width: screenWidth * 0.003,
              ),
            ),
            // Removed isDense to match CustomTextInput
            suffixIcon:
                widget.controller.text.isNotEmpty
                    ? GestureDetector(
                      onTap: () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                      },
                      child: Container(
                        width: 60, // Fixed width to prevent expansion
                        alignment: Alignment.center,
                        margin: EdgeInsets.only(right: screenWidth * 0.02),
                        child: Text(
                          _passwordVisible ? 'Hide' : 'Show',
                          style: TextStyle(
                            color: Colors.black,
                            fontFamily: 'Outfit-Medium',
                            fontWeight: FontWeight.w500,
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
                fontSize: 14, // Match CustomTextInput error text size
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
      ],
    );
  }
}
