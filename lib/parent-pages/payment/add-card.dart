import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/services/card_service.dart';
import 'package:leaf_em/services/stripe_service.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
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
  String cardNumber = '';
  String expiryDate = '';
  String cardHolderName = '';
  String cvvCode = '';
  bool isCvvFocused = false;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  void _onCreditCardModelChange(CreditCardModel creditCardModel) {
    setState(() {
      cardNumber = creditCardModel.cardNumber;
      expiryDate = creditCardModel.expiryDate;
      cardHolderName = creditCardModel.cardHolderName;
      cvvCode = creditCardModel.cvvCode;
      isCvvFocused = creditCardModel.isCvvFocused;
    });
  }

  void _addCard() async {
    print('_addCard called');
    if (isLoading) return;

    if (!isCheckedTerms) {
      print('Terms of Service and Privacy Policy not accepted');
      widget.onError?.call(
        'Please accept the Terms of Service and Privacy Policy',
      );
      return;
    }

    if (!formKey.currentState!.validate()) {
      print('Form validation failed');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      print('Trying to add card');
      final stripeService = StripeService();
      final parts = expiryDate.split('/');
      final expMonth = parts[0].replaceFirst(RegExp(r'^0+'), '');
      final expYear = parts[1];

      final token = await stripeService.getToken(
        cardNumber: cardNumber.replaceAll(' ', ''),
        expMonth: expMonth,
        expYear: expYear,
        cvc: cvvCode,
      );

      final cardService = CardService();
      final result = await cardService.addCard(
        token: token,
        name: cardHolderName.trim(),
        isDefault: isCheckedDefault,
      );

      if (result['success'] == true) {
        print('Card added successfully');
        final cardProvider = Provider.of<PaymentCardProvider>(
          context,
          listen: false,
        );
        final cardData = result['data']['card'];
        final newCard = PaymentCard.fromJson(cardData);
        cardProvider.addCard(newCard);

        final steps = context.read<SetupProgressCubit>().state;
        if (!steps.contains('card')) {
          steps.add('card');
          if (mounted) {
            context.read<SetupProgressCubit>().setCompletedSteps(steps);
          }
        }

        if (mounted) {
          Navigator.pop(context);
          widget.onSuccess?.call();
          ScaffoldMessenger.of(widget.parentContext).showSnackBar(
            SnackBar(
              content: const Text('Card added successfully'),
              backgroundColor: AppColors.darkGreen,
            ),
          );
        }
      } else {
        print('Card addition failed');
        if (mounted) {
          Navigator.pop(context);
          widget.onError?.call('Failed to add card: ${result['message']}');
        }
      }
    } catch (e) {
      print('Card addition failed: $e');
      if (mounted) {
        Navigator.pop(context);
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
            child: Column(
              children: [
                // Header with drag indicator
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: screenHeight * 0.02,
                    horizontal: screenWidth * 0.05,
                  ),
                  child: Column(
                    children: [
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
                      SizedBox(height: screenHeight * 0.02),
                      Text(
                        "Add New Payment Method",
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Outfit-Medium',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Credit Card Form
                CreditCardWidget(
                  cardNumber: cardNumber,
                  expiryDate: expiryDate,
                  cardHolderName: cardHolderName,
                  cvvCode: cvvCode,
                  showBackView: isCvvFocused,
                  onCreditCardWidgetChange: (CreditCardBrand) {},
                  cardBgColor: AppColors.darkGreen,
                  isHolderNameVisible: true,
                  height: 200,
                  labelCardHolder: 'CARD HOLDER',
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                  child: Column(
                    children: [
                      CreditCardForm(
                        formKey: formKey,
                        obscureCvv: true,
                        obscureNumber: false,
                        cardNumber: cardNumber,
                        cvvCode: cvvCode,
                        isHolderNameVisible: true,
                        isCardNumberVisible: true,
                        isExpiryDateVisible: true,
                        cardHolderName: cardHolderName,
                        expiryDate: expiryDate,
                        onCreditCardModelChange: _onCreditCardModelChange,
                        cvvValidationMessage: 'Invalid CVV',
                        dateValidationMessage: 'Invalid date',
                        numberValidationMessage: 'Invalid card number',
                        cardHolderValidator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Required';
                          }
                          return null;
                        },
                        inputConfiguration: InputConfiguration(
                          cardNumberDecoration: InputDecoration(
                            labelText: 'Card Number',
                            hintText: 'XXXX XXXX XXXX XXXX',
                            labelStyle: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                            ),
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                              fontFamily: 'Outfit-Regular',
                            ),
                            errorStyle: TextStyle(
                              color: AppColors.coral,
                              fontSize: 12,
                              fontFamily: 'Outfit-Regular',
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          expiryDateDecoration: InputDecoration(
                            labelText: 'Expiry Date',
                            hintText: 'MM/YY',
                            labelStyle: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                            ),
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                              fontFamily: 'Outfit-Regular',
                            ),
                            errorStyle: TextStyle(
                              color: AppColors.coral,
                              fontSize: 12,
                              fontFamily: 'Outfit-Regular',
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          cvvCodeDecoration: InputDecoration(
                            labelText: 'CVV',
                            hintText: 'XXX',
                            labelStyle: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                            ),
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                              fontFamily: 'Outfit-Regular',
                            ),
                            errorStyle: TextStyle(
                              color: AppColors.coral,
                              fontSize: 12,
                              fontFamily: 'Outfit-Regular',
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          cardHolderDecoration: InputDecoration(
                            labelText: 'Card Holder Name',
                            hintText: 'Full name on card',
                            labelStyle: TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                            ),
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                              fontFamily: 'Outfit-Regular',
                            ),
                            errorStyle: TextStyle(
                              color: AppColors.coral,
                              fontSize: 12,
                              fontFamily: 'Outfit-Regular',
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          cardNumberTextStyle: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                            color: Colors.black87,
                          ),
                          cardHolderTextStyle: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                            color: Colors.black87,
                          ),
                          expiryDateTextStyle: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                            color: Colors.black87,
                          ),
                          cvvCodeTextStyle: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                            color: Colors.black87,
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.02),

                      // Checkboxes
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
                              side: BorderSide(
                                color: AppColors.gray,
                                width: 1.5,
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
                                fontFamily: 'Outfit-Regular',
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),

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
                              side: BorderSide(
                                color: AppColors.gray,
                                width: 1.5,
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
                                  isLoading
                                      ? null
                                      : () => Navigator.pop(context),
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
                                    isCheckedTerms
                                        ? Colors.white
                                        : Colors.black54,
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
                      SizedBox(height: screenHeight * 0.02),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
