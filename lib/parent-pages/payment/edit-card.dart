import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/card-validators.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:provider/provider.dart';

class EditCardBottomSheet extends StatefulWidget {
  final PaymentCard card;

  const EditCardBottomSheet({super.key, required this.card});

  @override
  _EditCardBottomSheetState createState() => _EditCardBottomSheetState();
}

class _EditCardBottomSheetState extends State<EditCardBottomSheet> {
  late TextEditingController _cardHolderController;
  late TextEditingController _cardNumberController;
  late TextEditingController _expiryDateController;
  late TextEditingController _cvvController;
  late bool isCheckedDefault;
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();
  String? _cardHolderError;
  String? _cardNumberError;
  String? _expiryDateError;
  String? _cvvError;

  @override
  void initState() {
    super.initState();
    _cardHolderController = TextEditingController(
      text: widget.card.cardHolderName,
    );
    _cardNumberController = TextEditingController(
      text: CardValidator.formatCardNumber(widget.card.cardNumber),
    );
    _expiryDateController = TextEditingController(text: widget.card.expiryDate);
    _cvvController = TextEditingController(text: widget.card.cvv);
    isCheckedDefault = widget.card.isDefault;

    // Add listeners for real-time validation
    _cardHolderController.addListener(_validateCardHolder);
    _cardNumberController.addListener(_validateCardNumber);
    _expiryDateController.addListener(_validateExpiryDate);
    _cvvController.addListener(_validateCVV);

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

  void _validateCardHolder() {
    setState(() {
      _cardHolderError = CardValidator.validateCardHolder(
        _cardHolderController.text,
      );
    });
  }

  void _validateCardNumber() {
    setState(() {
      _cardNumberError = CardValidator.validateCardNumber(
        _cardNumberController.text,
        _cvvController.text,
      );
    });
  }

  void _validateExpiryDate() {
    setState(() {
      _expiryDateError = CardValidator.validateExpiryDate(
        _expiryDateController.text,
      );
    });
  }

  void _validateCVV() {
    setState(() {
      _cvvError = CardValidator.validateCVV(
        _cvvController.text,
        _cardNumberController.text,
      );
    });
  }

  @override
  void dispose() {
    _cardHolderController.removeListener(_validateCardHolder);
    _cardNumberController.removeListener(_validateCardNumber);
    _expiryDateController.removeListener(_validateExpiryDate);
    _cvvController.removeListener(_validateCVV);
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _updateCard() async {
    // Validate all fields
    _validateCardHolder();
    _validateCardNumber();
    _validateExpiryDate();
    _validateCVV();

    if (_formKey.currentState!.validate() &&
        _cardHolderError == null &&
        _cardNumberError == null &&
        _expiryDateError == null &&
        _cvvError == null) {
      setState(() {
        isLoading = true;
      });
      try {
        final cardProvider = Provider.of<PaymentCardProvider>(
          context,
          listen: false,
        );

        final updatedCard = widget.card.copyWith(
          cardHolderName: _cardHolderController.text.trim(),
          cardNumber: _cardNumberController.text.replaceAll(' ', ''),
          expiryDate: _expiryDateController.text,
          cvv: _cvvController.text,
          isDefault: isCheckedDefault,
        );

        cardProvider.updateCard(updatedCard);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Card updated successfully'),
            backgroundColor: AppColors.darkGreen,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update card: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          isLoading = false;
        });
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
                    "Edit Payment Method",
                    style: TextStyle(fontSize: 18, fontFamily: 'Outfit-Medium'),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    "Update details of your payment method.",
                    style: TextStyle(
                      fontSize: 18,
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
                    hasError: _cardHolderError != null,
                    errorText: _cardHolderError,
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
                    placeholder: '**** **** **** 1234',
                    maxLines: 1,
                    keyboardType: TextInputType.number,
                    controller: _cardNumberController,
                    validator:
                        (value) => CardValidator.validateCardNumber(
                          value,
                          _cvvController.text,
                        ),
                    hasError: _cardNumberError != null,
                    errorText: _cardNumberError,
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
                                hasError: _expiryDateError != null,
                                errorText: _expiryDateError,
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
                                controller: _cvvController,
                                validator:
                                    (value) => CardValidator.validateCVV(
                                      value,
                                      _cardNumberController.text,
                                    ),
                                hasError: _cvvError != null,
                                errorText: _cvvError,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(3),
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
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
                  SizedBox(height: screenHeight * 0.05),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              isLoading ? null : () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.02,
                              ),
                              side: BorderSide(
                                color: AppColors.darkGreen,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Text(
                            "CANCEL",
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 14,
                              fontFamily: 'Outfit-Bold',
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _updateCard,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryButton,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.02,
                              ),
                            ),
                          ),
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
                                    "UPDATE",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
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
