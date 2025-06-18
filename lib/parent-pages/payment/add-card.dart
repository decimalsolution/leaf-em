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

class AddCardBottomSheet extends StatefulWidget {
  final BuildContext parentContext;
  const AddCardBottomSheet({super.key, required this.parentContext});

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

  @override
  void initState() {
    super.initState();
    // Add listener to format card number
    _cardNumberController.addListener(() {
      final text = _cardNumberController.text.replaceAll(' ', '');
      if (text.length <= 16) {
        final formatted = CardValidator.formatCardNumber(text);
        if (formatted != _cardNumberController.text) {
          _cardNumberController.value = TextEditingValue(
            text: formatted,
            selection: TextSelection.collapsed(offset: formatted.length),
          );
        }
      }
      _validateCardNumber();
    });

    // Add validation listeners
    _cardHolderController.addListener(_validateCardHolder);
    _expiryDateController.addListener(_validateExpiryDate);
    _cvvController.addListener(_validateCVV);
  }

  void _validateCardHolder() {
    setState(() {
      cardHolderError = CardValidator.validateCardHolder(
        _cardHolderController.text,
      );
    });
  }

  void _validateCardNumber() {
    setState(() {
      cardNumberError = CardValidator.validateCardNumber(
        _cardNumberController.text,
        _cvvController.text,
      );
    });
  }

  void _validateExpiryDate() {
    setState(() {
      expiryDateError = CardValidator.validateExpiryDate(
        _expiryDateController.text,
      );
    });
  }

  void _validateCVV() {
    setState(() {
      cvvError = CardValidator.validateCVV(
        _cvvController.text,
        _cardNumberController.text,
      );
    });
    // Add listener to format expiry date as MM/YY
    _expiryDateController.addListener(() {
      String text = _expiryDateController.text.replaceAll('/', '');
      if (text.length > 4) text = text.substring(0, 4);
      String formatted = text;
      if (text.length > 2) {
        formatted = text.substring(0, 2) + '/' + text.substring(2);
      }
      if (formatted != _expiryDateController.text) {
        _expiryDateController.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }
    });
  }

  @override
  void dispose() {
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _addCard() async {
    // Parse expiry date (MM/YY or MM/YYYY)
    String expMonth = '';
    String expYear = '';
    if (_expiryDateController.text.contains('/')) {
      final parts = _expiryDateController.text.split('/');
      if (parts.length == 2) {
        expMonth = parts[0].replaceFirst(
          RegExp(r'^0+'),
          '',
        ); // Remove leading zero if any
        expYear = parts[1];
        if (expYear.length == 4) {
          expYear = expYear.substring(2, 4);
        }
      }
    }

    _validateCardHolder();
    _validateCardNumber();
    _validateExpiryDate();
    _validateCVV();
    if (_formKey.currentState!.validate() &&
        isCheckedTerms &&
        cardHolderError == null &&
        cardNumberError == null &&
        expiryDateError == null &&
        cvvError == null) {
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
        print("token: $token");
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
          final newCard = PaymentCard(
            id: const Uuid().v4(),
            cardHolderName: _cardHolderController.text.trim(),
            cardNumber: _cardNumberController.text.replaceAll(' ', ''),
            expiryDate: _expiryDateController.text,
            cvv: _cvvController.text,
            isDefault: isCheckedDefault,
          );
          cardProvider.addCard(newCard);

          // Update SetupProgressCubit for 'card' step
          final steps = context.read<SetupProgressCubit>().state;
          if (!steps.contains('card')) {
            steps.add('card');
            if (mounted) {
              context.read<SetupProgressCubit>().setCompletedSteps(steps);
            }
          }

          Navigator.pop(context);
          ScaffoldMessenger.of(widget.parentContext).showSnackBar(
            SnackBar(
              content: Text('Card added successfully'),
              backgroundColor: AppColors.darkGreen,
            ),
          );
        } else {
          ScaffoldMessenger.of(widget.parentContext).showSnackBar(
            SnackBar(
              content: Text('Failed to add card: \\${result['message']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        print("error: $e");
        ScaffoldMessenger.of(widget.parentContext).showSnackBar(
          SnackBar(
            content: Text('Failed to add card: \\${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    } else if (!isCheckedTerms) {
      ScaffoldMessenger.of(widget.parentContext).showSnackBar(
        SnackBar(
          content: Text(
            'Please accept the Terms of Service and Privacy Policy',
          ),
          backgroundColor: Colors.red,
        ),
      );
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
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: screenWidth * 0.03,
              right: screenWidth * 0.03,
              top: screenHeight * 0.04,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Add New Payment Method",
                    style: TextStyle(fontSize: 18, fontFamily: 'Outfit-Medium'),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    "Please enter details to add a new payment method.",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  Text(
                    "Card Holder Name",
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit-Light',
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  CustomTextInput(
                    placeholder: 'Card Holder Name',
                    maxLines: 1,
                    keyboardType: TextInputType.text,
                    controller: _cardHolderController,
                    validator: CardValidator.validateCardHolder,
                    hasError: cardHolderError != null,
                    errorText: cardHolderError,
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    "Card Number",
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit-Light',
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  CustomTextInput(
                    placeholder: '4242 4242 4242 4242',
                    maxLines: 1,
                    keyboardType: TextInputType.number,
                    controller: _cardNumberController,
                    validator:
                        (value) => CardValidator.validateCardNumber(
                          value,
                          _cvvController.text,
                        ),
                    hasError: cardNumberError != null,
                    errorText: cardNumberError,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(19),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Card Expiry Date",
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Outfit-Light',
                                color: AppColors.gray,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.01,
                              ),
                              child: CustomTextInput(
                                placeholder: 'MM/YY',
                                maxLines: 1,
                                keyboardType: TextInputType.datetime,
                                controller: _expiryDateController,
                                validator: CardValidator.validateExpiryDate,
                                hasError: expiryDateError != null,
                                errorText: expiryDateError,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(5),
                                  FilteringTextInputFormatter.digitsOnly,
                                  _ExpiryDateFormatter(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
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
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.02,
                              ),
                              child: CustomTextInput(
                                placeholder: '321',
                                maxLines: 1,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(3),
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                controller: _cvvController,
                                validator:
                                    (value) => CardValidator.validateCVV(
                                      value,
                                      _cardNumberController.text,
                                    ),
                                hasError: cvvError != null,
                                errorText: cvvError,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Row(
                    children: [
                      Checkbox(
                        activeColor: AppColors.primaryButton,
                        side: BorderSide(
                          color: AppColors.gray,
                          width: screenWidth * 0.0015,
                        ),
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
                          fontFamily: 'Outfit-Light',
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Checkbox(
                        activeColor: AppColors.primaryButton,
                        side: BorderSide(
                          color: AppColors.gray,
                          width: screenWidth * 0.0015,
                        ),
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
                              fontFamily: 'Outfit-Light',
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: "Terms of Service",
                                style: TextStyle(
                                  color: AppColors.coral,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              TextSpan(text: " and "),
                              TextSpan(
                                text: "Privacy Policy",
                                style: TextStyle(
                                  color: AppColors.coral,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      SizedBox(
                        width: screenWidth * 0.4,
                        height: screenHeight * 0.05,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.0015,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.01,
                              ),
                            ),
                          ),
                          onPressed:
                              isLoading ? null : () => Navigator.pop(context),
                          child: Text(
                            "CANCEL",
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 16,
                              fontFamily: 'Outfit-Bold',
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: screenWidth * 0.45,
                        height: screenHeight * 0.05,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor:
                                isCheckedTerms && !isLoading
                                    ? AppColors.primaryButton
                                    : AppColors.neutralBeige,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(
                                color: Colors.black,
                                width: screenWidth * 0.0015,
                              ),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.01,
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
                                    "ADD",
                                    style: TextStyle(
                                      color:
                                          isCheckedTerms
                                              ? Colors.white
                                              : Colors.black54,
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Bold',
                                    ),
                                  ),
                        ),
                      ),
                    ],
                  ),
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
      return TextEditingValue(
        text: '${text.substring(0, 2)}/${text.substring(2)}',
        selection: TextSelection.collapsed(
          offset: newValue.selection.baseOffset + 1,
        ),
      );
    }
    return newValue;
  }
}
