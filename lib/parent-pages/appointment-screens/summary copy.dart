import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class Summary extends StatelessWidget {
  const Summary({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final state = ServiceSelectionState();

    // Platform fee is 10% of subtotal
    final double subtotal = state.totalPottedCost + state.totalBedGardenCost;
    final double platformFee = double.parse(
      (subtotal * 0.10).toStringAsFixed(2),
    );
    final double total = subtotal + platformFee;

    return Scaffold(
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      //   titleSpacing: -screenWidth * 0.02,
      //   title: Text(
      //     'Summary',
      //     style: TextStyle(
      //       color: AppColors.lightGreen,
      //       fontSize: 24,
      //       fontFamily: 'Unbounded-Bold',
      //     ),
      //   ),
      //   leading: IconButton(
      //     icon: Icon(
      //       Icons.arrow_back_ios,
      //       color: AppColors.mediumGreen,
      //       size: screenWidth * 0.04,
      //     ),
      //     onPressed: () {
      //       Navigator.pop(context);
      //     },
      //   ),
      // ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Summary',
                            style: TextStyle(
                              fontSize: 22,
                              color: AppColors.lightGreen,
                              fontFamily: 'Unbounded-Bold',
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      ProgressDivider(currentStep: 6, totalSteps: 6),
                      SizedBox(height: screenHeight * 0.03),
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        color: Colors.white,
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.05),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionHeader(title: 'POTTED'),
                              SizedBox(height: screenHeight * 0.01),
                              if (state.selectedPottedPlantOption != null)
                                SummaryItem(
                                  title: state.selectedPottedPlantOption!,
                                  price:
                                      '\$${state.wateringCost.toStringAsFixed(2)}',
                                ),
                              if (state.selectedAdditionalServices.isNotEmpty)
                                ...state.selectedAdditionalServices.map<Widget>(
                                  (e) => SummaryItem(
                                    title:
                                        e['service']['name'].toString() +
                                        (state.numberOfPlantsForAdditionalServices >
                                                0
                                            ? ' (${state.numberOfPlantsForAdditionalServices} Plants)'
                                            : ''),
                                    price:
                                        '\$${(e['rate'] * state.numberOfPlantsForAdditionalServices).toStringAsFixed(2)}',
                                  ),
                                ),
                              if (state.selectedPottedPlantOption == null &&
                                  state.selectedAdditionalServices.isEmpty)
                                Text(
                                  'No potted plant services selected',
                                  style: TextStyle(
                                    color: AppColors.gray,
                                    fontSize: 14,
                                    fontFamily: 'Outfit',
                                  ),
                                ),
                              if (state.totalPottedCost > 0)
                                SummaryItem(
                                  title: 'Potted Subtotal',
                                  price:
                                      '\$${state.totalPottedCost.toStringAsFixed(2)}',
                                  isBold: true,
                                  highlight: true,
                                ),
                              Divider(height: screenHeight * 0.03),
                              _SectionHeader(title: 'BEDS & GARDEN'),
                              SizedBox(height: screenHeight * 0.01),
                              if (state.selectedBedGardenOption != null)
                                SummaryItem(
                                  title: state.selectedBedGardenOption!,
                                  price:
                                      '\$${state.bedGardenWateringCost.toStringAsFixed(2)}',
                                ),
                              if (state
                                  .selectedBedGardenAdditionalServices
                                  .isNotEmpty)
                                ...state.selectedBedGardenAdditionalServices.map<
                                  Widget
                                >(
                                  (e) => SummaryItem(
                                    title:
                                        e['service']['name'].toString() +
                                        (state.areaForAdditionalServices > 0
                                            ? ' (${state.areaForAdditionalServices} Sq.ft.)'
                                            : ''),
                                    price:
                                        '\$${(e['rate'] * state.areaForAdditionalServices).toStringAsFixed(2)}',
                                  ),
                                ),
                              if (state.selectedBedGardenOption == null &&
                                  state
                                      .selectedBedGardenAdditionalServices
                                      .isEmpty)
                                Text(
                                  'No bed/garden services selected',
                                  style: TextStyle(
                                    color: AppColors.gray,
                                    fontSize: 14,
                                    fontFamily: 'Outfit',
                                  ),
                                ),
                              if (state.totalBedGardenCost > 0)
                                SummaryItem(
                                  title: 'Bed & Garden Subtotal',
                                  price:
                                      '\$${state.totalBedGardenCost.toStringAsFixed(2)}',
                                  isBold: true,
                                  highlight: true,
                                ),
                              Divider(height: screenHeight * 0.03),
                              _SectionHeader(title: 'EQUIPMENT/CHEMICALS'),
                              SizedBox(height: screenHeight * 0.01),
                              if (state.selectedChemicalEquipment.isNotEmpty)
                                ...state.selectedChemicalEquipment.map<Widget>(
                                  (e) => SummaryItem(
                                    title: e['name'].toString(),
                                    price: '--',
                                  ),
                                ),
                              if (state.selectedChemicalEquipment.isEmpty)
                                Text(
                                  'No equipment/chemicals selected',
                                  style: TextStyle(
                                    color: AppColors.gray,
                                    fontSize: 14,
                                    fontFamily: 'Outfit',
                                  ),
                                ),
                              Divider(height: screenHeight * 0.03),
                              SummaryItem(
                                title: 'SUBTOTAL',
                                price: '\$${subtotal.toStringAsFixed(2)}',
                                isBold: true,
                                highlight: true,
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              SummaryItem(
                                title: 'Platform Service Fee',
                                price: '\$${platformFee.toStringAsFixed(2)}',
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              SummaryItem(
                                title: 'TOTAL',
                                price: '\$${total.toStringAsFixed(2)}',
                                isBold: true,
                                highlight: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              CustomButton(
                text: 'SEND YOUR REQUEST',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.05,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.05),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/images/appointment-request-illustration.png',
                                height: screenHeight * 0.2,
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              Text(
                                'Your request to Sitter \nName has been sent!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'Unbounded-Bold',
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              CustomButton(
                                text: 'SEE MY REQUESTS',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              const RequestedAppointment(),
                                    ),
                                  );
                                },
                                backgroundColor: AppColors.lightGreen,
                                textColor: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                backgroundColor: AppColors.mediumGreen,
                textColor: Colors.white,
                borderRadius: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SummaryItem extends StatelessWidget {
  final String title;
  final String price;
  final bool isBold;
  final bool highlight;

  const SummaryItem({
    super.key,
    required this.title,
    required this.price,
    this.isBold = false,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      // decoration:
      //     highlight
      //         ? BoxDecoration(
      //           color: AppColors.lightGreen.withOpacity(0.08),
      //           borderRadius: BorderRadius.circular(8),
      //         )
      //         : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: highlight ? AppColors.mediumGreen : Colors.black,
              fontFamily: 'Outfit-Medium',
            ),
          ),
          Text(
            price,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Outfit-Medium',
              fontSize: isBold ? 16 : 14,
              color: highlight ? AppColors.mediumGreen : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Text(
        title,
        style: TextStyle(
          // fontFamily: 'Outfit-Bold',
          fontFamily: 'Unbounded-Bold',
          color: AppColors.mediumGreen,
          fontSize: 15,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}
