import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';

typedef ValidationFunction = String? Function(String?);

class CustomTextInput extends StatefulWidget {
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
  final bool? enabled;
  final bool readOnly;
  final int? errorTextSize;
  final bool? applyConstraints;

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
    this.enabled = true,
    this.readOnly = false,
    this.errorTextSize = 14,
    this.applyConstraints = true,
  });

  @override
  State<CustomTextInput> createState() => _CustomTextInputState();
}

class _CustomTextInputState extends State<CustomTextInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleTextChanged() {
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
          enabled: widget.enabled,
          controller: _controller,
          keyboardType: widget.keyboardType,
          focusNode: widget.focusNode,
          textInputAction: widget.textInputAction,
          onEditingComplete: widget.onEditingComplete,
          onChanged: widget.onChanged,
          validator: widget.validator,
          maxLines: widget.maxLines,
          inputFormatters: widget.inputFormatters,
          readOnly: widget.readOnly,
          style: TextStyle(
            color: widget.enabled == false ? Colors.grey[600] : Colors.black,
            fontSize: 16,
            fontFamily: 'Outfit-Medium',
            fontWeight: FontWeight.w500,
            height: 1.4, // Increased line height for better text visibility
          ),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.018, // Increased vertical padding
              horizontal: screenWidth * 0.04,
            ),
            floatingLabelBehavior: FloatingLabelBehavior.never,
            alignLabelWithHint: widget.maxLines > 1 ? true : false,
            label:
                widget.placeholder.contains('*')
                    ? RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: widget.placeholder.replaceAll('*', '').trim(),
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 16,
                              fontFamily: 'Outfit-Regular',
                              fontWeight: FontWeight.w400,
                              height: 1.4, // Improved line height
                            ),
                          ),
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: AppColors.coral,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              height: 1.4, // Improved line height
                            ),
                          ),
                        ],
                      ),
                    )
                    : Text(
                      widget.placeholder,
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 16,
                        fontFamily: 'Outfit-Regular',
                        fontWeight: FontWeight.w400,
                        height: 1.4, // Improved line height
                      ),
                    ),
            // Removed restrictive height constraints to prevent text cutoff
            constraints:
                widget.applyConstraints == true
                    ? BoxConstraints(
                      minHeight:
                          screenHeight * 0.055, // Set minimum height only
                      maxWidth: screenWidth * 0.88,
                    )
                    : null,
            filled: true,
            fillColor:
                widget.enabled == false ? Colors.grey[100] : Colors.white,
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
            // Removed isDense to allow proper height allocation
          ),
        ),
        if (widget.hasError && widget.errorText != null)
          Padding(
            padding: EdgeInsets.only(left: screenWidth * 0.03, top: 4),
            child: Text(
              widget.errorText!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: widget.errorTextSize!.toDouble(),
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
      ],
    );
  }
}
