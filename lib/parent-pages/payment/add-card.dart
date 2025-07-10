import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/utils/card-validators.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:dio/dio.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/services/card_service.dart';
import 'package:leaf_em/services/stripe_service.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'dart:async';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';

class AddCardBottomSheet extends StatefulWidget {
  final BuildContext parentContext;
  final Function(String)? onError;
  final VoidCallback? onSuccess;

  const AddCardBottomSheet({
    super.key,
    required this.parentContext,
    this.onError,
    this.onSuccess,
  });

  @override
  _AddCardBottomSheetState createState() => _AddCardBottomSheetState();
}

class _AddCardBottomSheetState extends State<AddCardBottomSheet> {
  bool isCheckedDefault = false;
  bool isCheckedTerms = false;
  bool isLoading = false;
  final TextEditingController _cardHolderController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Validation state variables
  String? cardHolderError;
  String? cardNumberError;
  String? expiryDateError;
  String? cvvError;
  String? _formError; // Add form-level error state

  // Debounce timer for validation
  Timer? _validationTimer;

  @override
  void initState() {
    super.initState();
    _setupListeners();
  }

  void _setupListeners() {
    // Add listener to format card number with debounced validation
    _cardNumberController.addListener(() {
      final text = _cardNumberController.text.replaceAll(' ', '');
      if (text.length <= 16) {
        final oldText = _cardNumberController.text;
        final oldSelection = _cardNumberController.selection;
        final formatted = CardValidator.formatCardNumber(text);

        if (formatted != oldText) {
          // Calculate new cursor position
          final oldSpacesBeforeCursor =
              ' '.allMatches(oldText.substring(0, oldSelection.start)).length;
          final newSpacesBeforeCursor =
              ' '
                  .allMatches(
                    formatted.substring(
                      0,
                      min(oldSelection.start, formatted.length),
                    ),
                  )
                  .length;
          final cursorOffset = newSpacesBeforeCursor - oldSpacesBeforeCursor;

          _cardNumberController.value = TextEditingValue(
            text: formatted,
            selection: TextSelection.collapsed(
              offset: min(oldSelection.start + cursorOffset, formatted.length),
            ),
          );
        }
      }
      _debouncedValidation(() => _validateCardNumber());
    });

    // Add listener to format expiry date
    _expiryDateController.addListener(() {
      String text = _expiryDateController.text.replaceAll('/', '');
      if (text.length > 4) text = text.substring(0, 4);
      String formatted = text;
      final oldText = _expiryDateController.text;
      final oldSelection = _expiryDateController.selection;

      if (text.length > 2) {
        formatted = '${text.substring(0, 2)}/${text.substring(2)}';
      }

      if (formatted != oldText) {
        // Calculate new cursor position
        final oldSlashBeforeCursor =
            oldText.substring(0, oldSelection.start).contains('/') ? 1 : 0;
        final newSlashBeforeCursor =
            formatted
                    .substring(0, min(oldSelection.start, formatted.length))
                    .contains('/')
                ? 1
                : 0;
        final cursorOffset = newSlashBeforeCursor - oldSlashBeforeCursor;

        _expiryDateController.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(
            offset: min(oldSelection.start + cursorOffset, formatted.length),
          ),
        );
      }
      _debouncedValidation(() => _validateExpiryDate());
    });

    // Add validation listeners with debouncing
    _cardHolderController.addListener(
      () => _debouncedValidation(() => _validateCardHolder()),
    );
    _cvvController.addListener(
      () => _debouncedValidation(() => _validateCVV()),
    );
  }

  void _debouncedValidation(VoidCallback validationFunction) {
    _validationTimer?.cancel();
    _validationTimer = Timer(
      const Duration(milliseconds: 100),
      validationFunction,
    );
  }

  void _validateCardHolder() {
    final error = CardValidator.validateCardHolder(_cardHolderController.text);
    if (cardHolderError != error) {
      setState(() {
        cardHolderError = error;
        // Clear form error when user starts making changes
        if (_formError != null) _formError = null;
      });
    }
  }

  void _validateCardNumber() {
    final error = CardValidator.validateCardNumber(
      _cardNumberController.text,
      _cvvController.text,
    );
    if (cardNumberError != error) {
      setState(() {
        cardNumberError = error;
        // Clear form error when user starts making changes
        if (_formError != null) _formError = null;
      });
    }
  }

  void _validateExpiryDate() {
    final error = CardValidator.validateExpiryDate(_expiryDateController.text);
    if (expiryDateError != error) {
      setState(() {
        expiryDateError = error;
        // Clear form error when user starts making changes
        if (_formError != null) _formError = null;
      });
    }
  }

  void _validateCVV() {
    final error = CardValidator.validateCVV(
      _cvvController.text,
      _cardNumberController.text,
    );
    if (cvvError != error) {
      setState(() {
        cvvError = error;
        // Clear form error when user starts making changes
        if (_formError != null) _formError = null;
      });
    }
  }

  void _validateAllFields() {
    _validateCardHolder();
    _validateCardNumber();
    _validateExpiryDate();
    _validateCVV();
  }

  @override
  void dispose() {
    _validationTimer?.cancel();
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _addCard() async {
    if (isLoading) return;

    // Validate all fields first
    _validateAllFields();

    // Check terms acceptance
    if (!isCheckedTerms) {
      setState(() {
        _formError = 'Please accept the Terms of Service and Privacy Policy';
      });
      widget.onError?.call(
        'Please accept the Terms of Service and Privacy Policy',
      );
      return;
    }

    // Check if there are any validation errors
    if (cardHolderError != null ||
        cardNumberError != null ||
        expiryDateError != null ||
        cvvError != null) {
      setState(() {
        _formError = 'Please fix the errors above before proceeding';
      });
      return;
    }

    // Clear any form errors before proceeding
    setState(() {
      _formError = null;
    });

    // Parse expiry date (MM/YY)
    String expMonth = '';
    String expYear = '';
    if (_expiryDateController.text.contains('/')) {
      final parts = _expiryDateController.text.split('/');
      if (parts.length == 2) {
        expMonth = parts[0].replaceFirst(RegExp(r'^0+'), '');
        expYear = parts[1];
        if (expYear.length == 4) {
          expYear = expYear.substring(2, 4);
        }
      }
    }

    setState(() {
      isLoading = true;
    });

    try {
      final stripeService = StripeService();
      final token = await stripeService.getToken(
        cardNumber: _cardNumberController.text.replaceAll(' ', ''),
        expMonth: expMonth,
        expYear: expYear,
        cvc: _cvvController.text,
      );

      final cardService = CardService();
      final result = await cardService.addCard(
        token: token,
        name: _cardHolderController.text.trim(),
        isDefault: isCheckedDefault,
      );

      if (result['success'] == true) {
        final cardProvider = Provider.of<PaymentCardProvider>(
          context,
          listen: false,
        );
        final cardData = result['data']['card'];
        final newCard = PaymentCard.fromJson(cardData);
        cardProvider.addCard(newCard);

        // Update SetupProgressCubit for 'card' step
        final steps = context.read<SetupProgressCubit>().state;
        if (!steps.contains('card')) {
          steps.add('card');
          if (mounted) {
            context.read<SetupProgressCubit>().setCompletedSteps(steps);
          }
        }

        if (mounted) {
          Navigator.pop(context);
          // Call success callback if provided
          widget.onSuccess?.call();
          ScaffoldMessenger.of(widget.parentContext).showSnackBar(
            SnackBar(
              content: const Text('Card added successfully'),
              backgroundColor: AppColors.darkGreen,
            ),
          );
        }
      } else {
        if (mounted) {
          Navigator.pop(context);
          // Call error callback if provided
          widget.onError?.call('Failed to add card: ${result['message']}');
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        // Call error callback if provided
        widget.onError?.call('Failed to add card: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget _buildInputField({
    required String label,
    required String placeholder,
    required TextEditingController controller,
    required TextInputType keyboardType,
    String? errorText,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Outfit-Light',
            color: AppColors.gray,
          ),
        ),
        SizedBox(height: screenHeight * 0.01),
        CustomTextInput(
          placeholder: placeholder,
          maxLines: maxLines,
          keyboardType: keyboardType,
          controller: controller,
          hasError: errorText != null,
          errorText: errorText,
          inputFormatters: inputFormatters,
          errorTextSize: 12,
        ),
        // Always reserve space for error message to prevent layout shifts
        SizedBox(height: screenHeight * 0.015),
      ],
    );
  }

  void _openTermsOfService() async {
    final Uri url = Uri.parse('https://leafemapp.com/terms-conditions/');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open Terms of Service'),
            backgroundColor: AppColors.coral,
          ),
        );
      }
    }
  }

  void _openPrivacyPolicy() async {
    final Uri url = Uri.parse('https://leafemapp.com/privacy-policy/');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open Privacy Policy'),
            backgroundColor: AppColors.coral,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.6,
      maxChildSize: 1.0,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(screenWidth * 0.05),
            ),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.of(context).viewInsets.bottom +
                  screenHeight * 0.02,
              left: screenWidth * 0.05,
              right: screenWidth * 0.05,
              top: screenHeight * 0.03,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with drag indicator
                  Center(
                    child: Container(
                      width: screenWidth * 0.15,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.gray.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // Title and subtitle
                  Text(
                    "Add New Payment Method",
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Outfit-Medium',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    "Please enter details to add a new payment method.",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // Error banner
                  if (_formError != null) ...[
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.coral.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.coral.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: AppColors.coral,
                            size: 20,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _formError!,
                              style: TextStyle(
                                color: AppColors.coral,
                                fontSize: 14,
                                fontFamily: 'Outfit-Medium',
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _formError = null;
                              });
                            },
                            icon: Icon(
                              Icons.close,
                              color: AppColors.coral,
                              size: 20,
                            ),
                            constraints: BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Card Holder Name
                  _buildInputField(
                    label: "Card Holder Name",
                    placeholder: "Enter full name as on card",
                    controller: _cardHolderController,
                    keyboardType: TextInputType.text,
                    errorText: cardHolderError,
                  ),

                  // Card Number
                  _buildInputField(
                    label: "Card Number",
                    placeholder: "1234 5678 9012 3456",
                    controller: _cardNumberController,
                    keyboardType: TextInputType.number,
                    errorText: cardNumberError,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(19),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),

                  // Expiry Date and CVV Row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Expiry Date",
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Outfit-Light',
                                color: AppColors.gray,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            CustomTextInput(
                              placeholder: 'MM/YY',
                              maxLines: 1,
                              keyboardType: TextInputType.datetime,
                              controller: _expiryDateController,
                              hasError: expiryDateError != null,
                              errorText: expiryDateError,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(5),
                                FilteringTextInputFormatter.digitsOnly,
                                _ExpiryDateFormatter(),
                              ],
                              errorTextSize: 12,
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "CVV",
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Outfit-Light',
                                color: AppColors.gray,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            CustomTextInput(
                              placeholder: '123',
                              maxLines: 1,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(4),
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              controller: _cvvController,
                              hasError: cvvError != null,
                              errorText: cvvError,
                              errorTextSize: 12,
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Checkboxes section
                  SizedBox(height: screenHeight * 0.01),

                  // Set as Default checkbox
                  InkWell(
                    onTap: () {
                      setState(() {
                        isCheckedDefault = !isCheckedDefault;
                      });
                    },
                    child: Row(
                      children: [
                        Checkbox(
                          activeColor: AppColors.primaryButton,
                          side: BorderSide(color: AppColors.gray, width: 1.5),
                          value: isCheckedDefault,
                          onChanged: (value) {
                            setState(() {
                              isCheckedDefault = value!;
                            });
                          },
                        ),
                        Text(
                          "Set as Default",
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Regular',
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Terms checkbox
                  InkWell(
                    onTap: () {
                      setState(() {
                        isCheckedTerms = !isCheckedTerms;
                      });
                    },
                    child: Row(
                      children: [
                        Checkbox(
                          activeColor: AppColors.primaryButton,
                          side: BorderSide(color: AppColors.gray, width: 1.5),
                          value: isCheckedTerms,
                          onChanged: (value) {
                            setState(() {
                              isCheckedTerms = value!;
                            });
                          },
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text: "By adding card details, I accept the ",
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit-Regular',
                                color: Colors.black,
                              ),
                              children: [
                                WidgetSpan(
                                  child: GestureDetector(
                                    onTap: _openTermsOfService,
                                    child: Text(
                                      "Terms of Service",
                                      style: TextStyle(
                                        color: AppColors.coral,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: 'Outfit-Medium',
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                TextSpan(
                                  text: " and ",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Regular',
                                    color: Colors.black,
                                  ),
                                ),
                                WidgetSpan(
                                  child: GestureDetector(
                                    onTap: _openPrivacyPolicy,
                                    child: Text(
                                      "Privacy Policy",
                                      style: TextStyle(
                                        color: AppColors.coral,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: 'Outfit-Medium',
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.04),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppColors.darkGreen,
                              width: 1.5,
                            ),
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.darkGreen,
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.015,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.02,
                              ),
                            ),
                          ),
                          onPressed:
                              isLoading ? null : () => Navigator.pop(context),
                          child: Text(
                            "CANCEL",
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Bold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor:
                                isCheckedTerms && !isLoading
                                    ? AppColors.primaryButton
                                    : AppColors.neutralBeige,
                            foregroundColor:
                                isCheckedTerms ? Colors.white : Colors.black54,
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.015,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.02,
                              ),
                            ),
                          ),
                          onPressed: isLoading ? null : _addCard,
                          child:
                              isLoading
                                  ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Text(
                                    "ADD CARD",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Bold',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                        ),
                      ),
                    ],
                  ),

                  // Bottom padding for safe area
                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll('/', '');
    if (text.length >= 2) {
      final formatted = '${text.substring(0, 2)}/${text.substring(2)}';
      final oldSlashBeforeCursor =
          oldValue.text.substring(0, oldValue.selection.start).contains('/')
              ? 1
              : 0;
      final newSlashBeforeCursor =
          formatted
                  .substring(0, min(oldValue.selection.start, formatted.length))
                  .contains('/')
              ? 1
              : 0;
      final cursorOffset = newSlashBeforeCursor - oldSlashBeforeCursor;

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(
          offset: min(
            oldValue.selection.start + cursorOffset,
            formatted.length,
          ),
        ),
      );
    }
    return newValue;
  }
}
