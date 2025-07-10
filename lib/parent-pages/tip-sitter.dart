import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
import 'package:provider/provider.dart';

class TipScreen extends StatefulWidget {
  final String appointmentId;
  final String sitterName;
  const TipScreen({
    super.key,
    required this.appointmentId,
    required this.sitterName,
  });

  @override
  State<TipScreen> createState() => _TipScreenState();
}

class _TipScreenState extends State<TipScreen> {
  String selectedTip = "15%";
  final TextEditingController _customTipController = TextEditingController();
  double? serviceCost; // Will be set from API (subtotal for tip calculation)
  double? totalAmount; // Will be set from API (total order amount)
  bool isLoading = true;
  bool isSendingTip = false; // Add this line
  String? errorMessage;
  String? selectedCardId;

  @override
  void initState() {
    super.initState();
    fetchAppointmentSubtotal();
    // Initialize selected card
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final cardProvider = Provider.of<PaymentCardProvider>(
        context,
        listen: false,
      );
      await cardProvider.fetchCardsFromBackend();
      if (cardProvider.cards.isNotEmpty) {
        setState(() {
          selectedCardId =
              cardProvider.defaultCard?.id ?? cardProvider.cards.first.id;
        });
      }
    });
  }

  Future<void> fetchAppointmentSubtotal() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final appointmentService = AppointmentService();
      // TODO: Make userType dynamic if needed
      final result = await appointmentService.fetchAppointmentById(
        widget.appointmentId,
        userType: 'plant_parent',
      );
      if (result['success'] == true && result['data'] != null) {
        final data = result['data'];
        print(data);

        // Try to get subtotal and total from the new structure
        double? subtotalAmount;
        double? totalOrderAmount;

        // First try totals.subTotal and totals.total
        if (data['totals'] != null) {
          if (data['totals']['subTotal'] != null) {
            subtotalAmount = double.tryParse(
              data['totals']['subTotal'].toString(),
            );
          }
          if (data['totals']['total'] != null) {
            totalOrderAmount = double.tryParse(
              data['totals']['total'].toString(),
            );
          }
        }
        // Fallback to summary fields
        if (subtotalAmount == null &&
            data['summary'] != null &&
            data['summary']['serviceTotal'] != null) {
          subtotalAmount = double.tryParse(
            data['summary']['serviceTotal'].toString(),
          );
        }
        if (totalOrderAmount == null &&
            data['summary'] != null &&
            data['summary']['grandTotal'] != null) {
          totalOrderAmount = double.tryParse(
            data['summary']['grandTotal'].toString(),
          );
        }

        if (subtotalAmount != null) {
          setState(() {
            serviceCost = subtotalAmount;
            totalAmount = totalOrderAmount; // This might be null, which is okay
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage = 'Could not find subtotal in appointment data.';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = result['message'] ?? 'Failed to fetch appointment.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: \\${e.toString()}';
        isLoading = false;
      });
    }
  }

  double calculateTipAmount() {
    if (serviceCost == null) return 0.0;
    if (selectedTip == "Other") {
      if (_customTipController.text.isEmpty) return 0.0;
      try {
        return double.parse(_customTipController.text);
      } catch (e) {
        return 0.0;
      }
    } else {
      double percentage = double.parse(selectedTip.replaceAll('%', '')) / 100;
      return serviceCost! * percentage;
    }
  }

  String getTipPercentage() {
    if (serviceCost == null) return "0%";
    if (selectedTip == "Other" && _customTipController.text.isNotEmpty) {
      try {
        double customAmount = double.parse(_customTipController.text);
        double percentage = (customAmount / serviceCost!) * 100;
        return "${percentage.toStringAsFixed(1)}%";
      } catch (e) {
        return "0%";
      }
    } else {
      return selectedTip;
    }
  }

  @override
  void dispose() {
    _customTipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final tipAmount = calculateTipAmount();

    if (isLoading) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (errorMessage != null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: Center(child: Text(errorMessage!)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: -screenWidth * 0.02,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.green[800]),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Tip your Sitter",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
      ),
      body: Column(
        children: [
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: screenHeight * 0.05),
                  Image.asset(
                    'assets/images/tip-illustration.png',
                    width: screenWidth * 0.35,
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    "Do you want to leave a tip for \n ${widget.sitterName}?",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontFamily: 'Outfit-Medium'),
                  ),
                  SizedBox(height: screenHeight * 0.008),
                  const Text(
                    "Tip your plant sitter to appreciate their care and dedication.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildTipButton("15%", context),
                      _buildTipButton("20%", context),
                      _buildTipButton("30%", context),
                      _buildTipButton("Other", context),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  if (selectedTip == "Other")
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 0),
                      child: TextField(
                        controller: _customTipController,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Outfit-Thin',
                          fontWeight: FontWeight.w900,
                        ),
                        decoration: InputDecoration(
                          hintText: "Enter custom tip amount (\$)",
                          hintStyle: TextStyle(
                            color: AppColors.gray,
                            fontSize: 16,
                            fontFamily: 'Outfit-Thin',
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
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.025,
                            ),
                            borderSide: BorderSide(
                              color: AppColors.darkGreen,
                              width: screenWidth * 0.003,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.025,
                            ),
                            borderSide: BorderSide(
                              color: AppColors.darkGreen,
                              width: screenWidth * 0.003,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.025,
                            ),
                            borderSide: BorderSide(
                              color: AppColors.darkGreen,
                              width: screenWidth * 0.003,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.025,
                            ),
                            borderSide: BorderSide(
                              color: Colors.red,
                              width: screenWidth * 0.003,
                            ),
                          ),
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {});
                        },
                      ),
                    ),
                  // Tip Summary Section
                  Container(
                    margin: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      border: Border.all(
                        color: AppColors.mediumGreen.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Appointment Subtotal:",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                fontFamily: 'Outfit-Medium',
                              ),
                            ),
                            Text(
                              "\$${serviceCost?.toStringAsFixed(2) ?? '0.00'}",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                fontFamily: 'Outfit-Medium',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.012),
                        Divider(
                          color: AppColors.mediumGreen.withOpacity(0.3),
                          thickness: 1,
                        ),
                        SizedBox(height: screenHeight * 0.012),
                        Container(
                          padding: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.008,
                            horizontal: screenWidth * 0.02,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mediumGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.02,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Your Tip (${getTipPercentage()}):",
                                style: TextStyle(
                                  fontSize: 15,
                                  color: AppColors.mediumGreen,
                                  fontFamily: 'Outfit-Medium',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "\$${tipAmount.toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppColors.mediumGreen,
                                  fontFamily: 'Outfit-Bold',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Payment Method Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Payment Method",
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                          TextButton(
                            onPressed: () => _showPaymentMethodSheet(context),
                            child: Text(
                              "Change",
                              style: TextStyle(
                                color: AppColors.primaryButton,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Consumer<PaymentCardProvider>(
                        builder: (context, cardProvider, child) {
                          final selectedCard =
                              cardProvider.cards.isNotEmpty
                                  ? cardProvider.cards.firstWhere(
                                    (card) => card.id == selectedCardId,
                                    orElse:
                                        () =>
                                            cardProvider.defaultCard ??
                                            cardProvider.cards.first,
                                  )
                                  : null;

                          if (selectedCard == null) {
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.03,
                                vertical: screenHeight * 0.02,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.03,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.credit_card,
                                    color: AppColors.mediumGreen,
                                  ),
                                  SizedBox(width: screenWidth * 0.03),
                                  Text(
                                    "No payment method added",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.03,
                              vertical: screenHeight * 0.02,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.03,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.credit_card,
                                  color: AppColors.mediumGreen,
                                ),
                                SizedBox(width: screenWidth * 0.03),
                                Expanded(
                                  child: Text(
                                    selectedCard.maskedCardNumber,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.radio_button_checked,
                                  color: AppColors.primaryButton,
                                  size: screenWidth * 0.05,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  // Add some bottom padding to ensure content doesn't get cut off
                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
            ),
          ),
          // Fixed bottom section
          Container(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey, width: screenWidth * 0.003),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => MainScreen(initialIndex: 0),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.neutralBeige,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.015,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.01,
                            ),
                          ),
                        ),
                        child: const Text(
                          "NO THANKS",
                          style: TextStyle(
                            fontFamily: 'Outfit-Bold',
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            selectedCardId == null ||
                                    isSendingTip // Add isSendingTip check
                                ? null
                                : () => _submitTip(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.015,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.01,
                            ),
                          ),
                          disabledBackgroundColor: Colors.grey,
                        ),
                        child:
                            isSendingTip // Show loading indicator when sending tip
                                ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Text(
                                  "SEND TIP",
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 14,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipButton(String tipAmount, BuildContext context) {
    final isSelected = selectedTip == tipAmount;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: Material(
        elevation: isSelected ? 8 : 2,
        shadowColor:
            isSelected
                ? AppColors.primaryButton.withOpacity(0.3)
                : Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              selectedTip = tipAmount;
              if (tipAmount != "Other") {
                _customTipController.clear();
              }
            });
          },
          borderRadius: BorderRadius.circular(screenWidth * 0.04),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            width: screenWidth * 0.2,
            height: screenHeight * 0.07,
            decoration: BoxDecoration(
              gradient:
                  isSelected
                      ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryButton,
                          AppColors.primaryButton.withOpacity(0.8),
                        ],
                      )
                      : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.white, Colors.grey.shade50],
                      ),
              borderRadius: BorderRadius.circular(screenWidth * 0.04),
              border: Border.all(
                color:
                    isSelected
                        ? AppColors.primaryButton.withOpacity(0.3)
                        : AppColors.primaryButton.withOpacity(0.2),
                width: isSelected ? 2.5 : 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected)
                  Icon(
                    tipAmount == "Other" ? Icons.edit : Icons.check_circle,
                    color: Colors.white,
                    size: screenWidth * 0.04,
                  ),
                if (isSelected) SizedBox(height: screenHeight * 0.003),
                Text(
                  tipAmount,
                  style: TextStyle(
                    fontSize: isSelected ? 16 : 15,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.darkGreen,
                    fontFamily: 'Outfit-Bold',
                    letterSpacing: 0.5,
                  ),
                ),
                if (!isSelected && tipAmount != "Other")
                  Text(
                    "Tip",
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.mediumGreen.withOpacity(0.7),
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                if (!isSelected && tipAmount == "Other")
                  Text(
                    "Custom",
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.mediumGreen.withOpacity(0.7),
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPaymentMethodSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.8,
            expand: false,
            builder: (context, scrollController) {
              return PaymentMethodSheet(
                selectedCardId: selectedCardId,
                onCardSelected: (cardId) {
                  setState(() {
                    selectedCardId = cardId;
                  });
                  Navigator.pop(context);
                },
                onAddCard: () {
                  Navigator.pop(context);
                  _showAddCardBottomSheet(context);
                },
              );
            },
          ),
    );
  }

  void _showAddCardBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (context) => AddCardBottomSheet(
            parentContext: context,
            onSuccess: () {
              // After adding a card, update selected card if none was selected
              if (selectedCardId == null) {
                final cardProvider = Provider.of<PaymentCardProvider>(
                  context,
                  listen: false,
                );
                if (cardProvider.cards.isNotEmpty) {
                  setState(() {
                    selectedCardId =
                        cardProvider.defaultCard?.id ??
                        cardProvider.cards.first.id;
                  });
                }
              }
            },
          ),
    );
  }

  Future<void> _submitTip(BuildContext context) async {
    if (selectedCardId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Please select a payment method",
            style: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 16),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final tipAmount = calculateTipAmount();
    if (tipAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Please enter a valid tip amount",
            style: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 16),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isSendingTip = true;
    });

    try {
      final appointmentService = AppointmentService();
      final result = await appointmentService.submitTip(
        widget.appointmentId,
        cardId: selectedCardId!,
        amount: tipAmount,
      );

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Tip sent successfully!",
              style: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 16),
            ),
            backgroundColor: AppColors.lightGreen,
          ),
        );

        final isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;
        final userType = isPlantSitter ? 'sitter' : 'parent';
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => MainScreen(initialIndex: 0)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? "Failed to send tip",
              style: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 16),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error sending tip: ${e.toString()}",
            style: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 16),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isSendingTip = false;
      });
    }
  }
}

class PaymentMethodSheet extends StatelessWidget {
  final String? selectedCardId;
  final Function(String) onCardSelected;
  final VoidCallback onAddCard;

  const PaymentMethodSheet({
    Key? key,
    required this.selectedCardId,
    required this.onCardSelected,
    required this.onAddCard,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            'Select Payment Method',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit-Bold',
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<PaymentCardProvider>(
              builder: (context, cardProvider, child) {
                if (cardProvider.cards.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.credit_card,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No payment methods added yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: onAddCard,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryButton,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Add Payment Method',
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount:
                      cardProvider.cards.length + 1, // +1 for add card button
                  itemBuilder: (context, index) {
                    if (index == cardProvider.cards.length) {
                      return ListTile(
                        leading: Icon(
                          Icons.add,
                          color: AppColors.primaryButton,
                        ),
                        title: Text(
                          'Add New Card',
                          style: TextStyle(
                            color: AppColors.primaryButton,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                        onTap: onAddCard,
                      );
                    }

                    final card = cardProvider.cards[index];
                    final isSelected = card.id == selectedCardId;

                    return ListTile(
                      leading: Icon(
                        Icons.credit_card,
                        color: AppColors.mediumGreen,
                      ),
                      title: Text(
                        card.maskedCardNumber,
                        style: TextStyle(fontFamily: 'Outfit-Medium'),
                      ),
                      subtitle:
                          card.isDefault
                              ? Text(
                                'Default',
                                style: TextStyle(
                                  color: AppColors.mediumGreen,
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 12,
                                ),
                              )
                              : null,
                      trailing: Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color:
                            isSelected ? AppColors.primaryButton : Colors.grey,
                      ),
                      onTap: () => onCardSelected(card.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
