import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:leaf_em/app-colors.dart';

class IntlPhoneInput extends StatefulWidget {
  final String? initialValue;
  final String hintText;
  final Function(PhoneNumber)? onInputChanged;
  final Function(bool)? onInputValidated;
  final bool hasError;
  final String? errorText;
  final bool enabled;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  const IntlPhoneInput({
    super.key,
    this.initialValue,
    this.hintText = 'Phone Number',
    this.onInputChanged,
    this.onInputValidated,
    this.hasError = false,
    this.errorText,
    this.enabled = true,
    this.controller,
    this.focusNode,
  });

  @override
  State<IntlPhoneInput> createState() => _IntlPhoneInputState();
}

class _IntlPhoneInputState extends State<IntlPhoneInput> {
  PhoneNumber? phoneNumber;
  bool isValidNumber = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null && widget.initialValue!.isNotEmpty) {
      phoneNumber = PhoneNumber(
        phoneNumber: widget.initialValue,
        isoCode: 'US',
      );
    } else {
      phoneNumber = PhoneNumber(isoCode: 'US');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(screenWidth * 0.025),
            border: Border.all(
              color: widget.hasError ? AppColors.coral : AppColors.darkGreen,
              width: screenWidth * 0.003,
            ),
            color: widget.enabled ? Colors.white : Colors.grey[100],
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              textTheme: Theme.of(context).textTheme.copyWith(
                bodyLarge: TextStyle(
                  fontFamily: 'Outfit-Regular',
                  fontSize: 16,
                  color: Colors.black,
                ),
                bodyMedium: TextStyle(
                  fontFamily: 'Outfit-Regular',
                  fontSize: 16,
                  color: Colors.black,
                ),
                titleLarge: TextStyle(
                  fontFamily: 'Outfit-Medium',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              bottomSheetTheme: BottomSheetThemeData(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
            ),
            child: InternationalPhoneNumberInput(
              onInputChanged: (PhoneNumber number) {
                setState(() {
                  phoneNumber = number;
                });
                widget.onInputChanged?.call(number);
              },
              onInputValidated: (bool value) {
                setState(() {
                  isValidNumber = value;
                });
                widget.onInputValidated?.call(value);
              },
              validator: (String? value) {
                return null; // We'll handle validation through onInputValidated
              },
              selectorConfig: SelectorConfig(
                selectorType: PhoneInputSelectorType.DROPDOWN,
                setSelectorButtonAsPrefixIcon: true,
                leadingPadding: screenWidth * 0.04,
                trailingSpace: false,
                showFlags: true,
              ),
              countries: ['US'],
              ignoreBlank: false,
              autoValidateMode: AutovalidateMode.disabled,
              selectorTextStyle: TextStyle(
                color: Colors.black,
                fontFamily: 'Outfit-Medium',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              textStyle: TextStyle(
                color: widget.enabled ? Colors.black : Colors.grey[600],
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              initialValue: phoneNumber ?? PhoneNumber(isoCode: 'US'),
              textFieldController: widget.controller,
              focusNode: widget.focusNode,
              formatInput: true,
              autoFocus: false,
              keyboardType: TextInputType.phone,
              inputDecoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  color: Colors.grey[500],
                  fontFamily: 'Outfit-Regular',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  vertical: screenHeight * 0.018,
                  horizontal: screenWidth * 0.04,
                ),
                enabled: widget.enabled,
              ),
              onSaved: (PhoneNumber number) {
                phoneNumber = number;
              },
              spaceBetweenSelectorAndTextField: 8,
              locale: 'en',
              countrySelectorScrollControlled: true,
            ),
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

  PhoneNumber? get currentPhoneNumber => phoneNumber;
}
