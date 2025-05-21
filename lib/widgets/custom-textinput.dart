import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';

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
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;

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
    required this.maxLines,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.centerLeft,
          children: [
            TextField(
              controller: controller,
              keyboardType: keyboardType,
              focusNode: focusNode,
              textInputAction: textInputAction,
              onEditingComplete: onEditingComplete,
              onChanged: onChanged,
              maxLines: maxLines,
              inputFormatters: inputFormatters,
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontFamily: 'Outfit-Thin',
                fontWeight: FontWeight.w900,
              ),
              decoration: InputDecoration(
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
                    color: AppColors.darkGreen,
                    width: screenWidth * 0.003,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.025),
                  borderSide: BorderSide(
                    color: hasError ? AppColors.coral : AppColors.darkGreen,
                    width: screenWidth * 0.003,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.025),
                  borderSide: BorderSide(
                    color: hasError ? AppColors.coral : AppColors.darkGreen,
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
                isDense: true,
              ),
            ),
            if ((controller?.text.isEmpty ?? true))
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: placeholder.replaceAll('*', '').trim(),
                        style: TextStyle(
                          color: AppColors.gray,
                          fontSize: 16,
                          fontFamily: 'Outfit-Thin',
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (placeholder.contains('*'))
                        TextSpan(
                          text: ' *',
                          style: TextStyle(
                            color: AppColors.coral,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (hasError && errorText != null)
          Padding(
            padding: EdgeInsets.only(left: screenWidth * 0.03, top: 4),
            child: Text(
              errorText!,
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
