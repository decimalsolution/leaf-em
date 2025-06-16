import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/confirmed-appointments.dart';
import 'package:leaf_em/parent-pages/payment/add-card.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:provider/provider.dart';

class SelectPaymentMethod extends StatefulWidget {
  final String appointmentId;
  const SelectPaymentMethod({super.key, required this.appointmentId});

  @override
  _SelectPaymentMethodState createState() => _SelectPaymentMethodState();
}

class _SelectPaymentMethodState extends State<SelectPaymentMethod> {
  int selectedIndex = -1;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCards();
  }

  Future<void> _fetchCards() async {
    final cardProvider = Provider.of<PaymentCardProvider>(
      context,
      listen: false,
    );
    await cardProvider.fetchCardsFromBackend();
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.03,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: screenWidth * 0.04,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Select Payment Method',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-Medium',
            color: Colors.white,
          ),
        ),
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : Consumer<PaymentCardProvider>(
                builder: (context, cardProvider, child) {
                  final cards = cardProvider.cards;
                  if (cards.isEmpty) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/plant.png',
                          width: screenWidth * 0.9,
                          height: screenHeight * 0.2,
                        ),
                        Text(
                          "You don't have any payment methods yet!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'Unbounded-Bold',
                            color: AppColors.mediumGreen,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.05,
                          ),
                          child: CustomButton(
                            text: 'ADD PAYMENT METHOD',
                            onPressed: () => showAddCardBottomSheet(context),
                          ),
                        ),
                      ],
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      final card = cards[index];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.all(screenWidth * 0.03),
                          margin: EdgeInsets.all(screenWidth * 0.02),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  selectedIndex == index
                                      ? AppColors.darkGreen
                                      : Colors.grey.shade300,
                            ),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.02,
                            ),
                            color:
                                selectedIndex == index
                                    ? AppColors.lightGreen.withOpacity(0.15)
                                    : Colors.transparent,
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
                                  card.maskedCardNumber,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                              ),
                              Icon(
                                selectedIndex == index
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: AppColors.mediumGreen,
                                size: screenWidth * 0.05,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddCardBottomSheet(context),
        backgroundColor: AppColors.primaryButton,
        shape: CircleBorder(),
        child: Icon(Icons.add, size: screenWidth * 0.06, color: Colors.white),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: CustomButton(
          text: 'PAY TO PROCEED',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return ConfirmedAppointments();
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void showAddCardBottomSheet(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(screenWidth * 0.03),
        ),
      ),
      builder: (context) {
        return AddCardBottomSheet(parentContext: context);
      },
    );
  }
}
