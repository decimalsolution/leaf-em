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

    // final placeholderText = widget.placeholder.replaceAll('*', '').trim();
    // final isRequired = widget.placeholder.contains('*');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.centerLeft,
          children: [
            TextFormField(
              controller: _controller,
              keyboardType: widget.keyboardType,
              focusNode: widget.focusNode,
              textInputAction: widget.textInputAction,
              onEditingComplete: widget.onEditingComplete,
              onChanged: widget.onChanged,
              validator: widget.validator,
              maxLines: widget.maxLines,
              inputFormatters: widget.inputFormatters,
              style: const TextStyle(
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
                floatingLabelBehavior: FloatingLabelBehavior.never,
                label: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: widget.placeholder.replaceAll('*', '').trim(),
                        style: TextStyle(
                          color: AppColors.gray,
                          fontSize: 16,
                          fontFamily: 'Outfit-Thin',
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (widget.placeholder.contains('*'))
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
                constraints:
                    widget.maxLines == 1
                        ? BoxConstraints(
                          maxHeight: screenHeight * 0.06,
                          maxWidth: screenWidth * 0.88,
                        )
                        : BoxConstraints(
                          minHeight: screenHeight * 0.06,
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
                    color:
                        widget.hasError ? AppColors.coral : AppColors.darkGreen,
                    width: screenWidth * 0.003,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.025),
                  borderSide: BorderSide(
                    color:
                        widget.hasError ? AppColors.coral : AppColors.darkGreen,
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
            // if (_controller.text.isEmpty)
            //   Padding(
            //     padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
            //     child: RichText(
            //       text: TextSpan(
            //         children: [
            //           TextSpan(
            //             text: placeholderText,
            //             style: TextStyle(
            //               color: AppColors.gray,
            //               fontSize: 16,
            //               fontFamily: 'Outfit-Thin',
            //               fontWeight: FontWeight.w900,
            //             ),
            //           ),
            //           if (isRequired)
            //             TextSpan(
            //               text: ' *',
            //               style: TextStyle(
            //                 color: AppColors.coral,
            //                 fontSize: 18,
            //                 fontWeight: FontWeight.bold,
            //               ),
            //             ),
            //         ],
            //       ),
            //     ),
            //   ),
          ],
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
