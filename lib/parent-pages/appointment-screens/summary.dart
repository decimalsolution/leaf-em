import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class AppointmentData {
  final List<String> services;
  final String location;
  final List<String> selectedPlants;
  final Map<String, bool> equipmentSelections;
  final DateTime selectedDate;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final bool isRecurring;
  final String? recurrencePattern;
  final String? endCondition;
  final DateTime? selectedEndDate;
  final int? occurrenceCount;
  final double totalPottedCost;
  final double totalBedGardenCost;
  final List<String> selectedPotted;
  final List<String> selectedBedGarden;

  AppointmentData({
    required this.services,
    required this.location,
    required this.selectedPlants,
    required this.equipmentSelections,
    required this.selectedDate,
    required this.startTime,
    required this.endTime,
    required this.isRecurring,
    this.recurrencePattern,
    this.endCondition,
    this.selectedEndDate,
    this.occurrenceCount,
    required this.totalPottedCost,
    required this.totalBedGardenCost,
    required this.selectedPotted,
    required this.selectedBedGarden,
  });
}

class Summary extends StatelessWidget {
  const Summary({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Get data from ServiceSelectionState
    final serviceState = ServiceSelectionState();

    final appointmentData = AppointmentData(
      services: serviceState.selectedServices,
      location: serviceState.selectedLocation,
      selectedPlants: [
        ...serviceState.selectedPotted,
        ...serviceState.selectedBedGarden,
      ],
      equipmentSelections: serviceState.equipmentSelections,
      selectedDate: serviceState.selectedDate ?? DateTime.now(),
      startTime: serviceState.startTime,
      endTime: serviceState.endTime,
      isRecurring: serviceState.isRecurring,
      recurrencePattern: serviceState.recurrencePattern,
      endCondition: serviceState.endCondition,
      selectedEndDate: serviceState.selectedEndDate,
      occurrenceCount: serviceState.occurrenceCount,
      totalPottedCost: serviceState.totalPottedCost,
      totalBedGardenCost: serviceState.totalBedGardenCost,
      selectedPotted: serviceState.selectedPotted,
      selectedBedGarden: serviceState.selectedBedGarden,
    );
    final subtotal =
        appointmentData.totalPottedCost + appointmentData.totalBedGardenCost;
    final platformFee = subtotal * 0.1;
    final total = subtotal + platformFee;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Summary',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.lightGreen,
                      fontFamily: 'Unbounded-Medium',
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              ProgressDivider(currentStep: 6, totalSteps: 6),
              SizedBox(height: screenHeight * 0.02),
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (appointmentData.services.isNotEmpty) ...[
                            _buildSectionTitle('SERVICES'),
                            ...appointmentData.services.map(
                              (service) =>
                                  SummaryItem(title: service, price: ''),
                            ),
                            SizedBox(height: screenHeight * 0.02),
                          ],
                          _buildSectionTitle('LOCATION'),
                          SummaryItem(
                            title: appointmentData.location,
                            price: '',
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          if (appointmentData.selectedPotted.isNotEmpty) ...[
                            _buildSectionTitle('POTTED PLANTS'),
                            ...appointmentData.selectedPotted.map(
                              (plant) => SummaryItem(
                                title: plant,
                                price:
                                    '\$${appointmentData.totalPottedCost.toStringAsFixed(2)}',
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.02),
                          ],
                          if (appointmentData.selectedBedGarden.isNotEmpty) ...[
                            _buildSectionTitle('BED & GARDEN'),
                            ...appointmentData.selectedBedGarden.map(
                              (plant) => SummaryItem(
                                title: plant,
                                price:
                                    '\$${appointmentData.totalBedGardenCost.toStringAsFixed(2)}',
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.02),
                          ],
                          _buildSectionTitle('EQUIPMENT/CHEMICALS'),
                          ...appointmentData.equipmentSelections.entries
                              .where((entry) => entry.value)
                              .map(
                                (entry) =>
                                    SummaryItem(title: entry.key, price: ''),
                              ),
                          SizedBox(height: screenHeight * 0.02),
                          _buildSectionTitle('APPOINTMENT TIME'),
                          SummaryItem(
                            title: 'Date',
                            price: DateFormat(
                              'MMM d, yyyy',
                            ).format(appointmentData.selectedDate),
                          ),
                          SummaryItem(
                            title: 'Time',
                            price:
                                '${appointmentData.startTime.format(context)} - ${appointmentData.endTime.format(context)}',
                          ),
                          if (appointmentData.isRecurring) ...[
                            SummaryItem(
                              title: 'Recurrence',
                              price: appointmentData.recurrencePattern ?? '',
                            ),
                            if (appointmentData.endCondition == 'Date' &&
                                appointmentData.selectedEndDate != null)
                              SummaryItem(
                                title: 'End Date',
                                price: DateFormat(
                                  'MMM d, yyyy',
                                ).format(appointmentData.selectedEndDate!),
                              ),
                            if (appointmentData.endCondition == 'Occurrences' &&
                                appointmentData.occurrenceCount != null)
                              SummaryItem(
                                title: 'Number of Occurrences',
                                price:
                                    appointmentData.occurrenceCount.toString(),
                              ),
                          ],
                          SizedBox(height: screenHeight * 0.02),
                          _buildSectionTitle('PRICING'),
                          SummaryItem(
                            title: 'SUBTOTAL',
                            price: '\$${subtotal.toStringAsFixed(2)}',
                            isBold: true,
                          ),
                          SummaryItem(
                            title: 'Platform Service Fee',
                            price: '\$${platformFee.toStringAsFixed(2)}',
                          ),
                          SummaryItem(
                            title: 'TOTAL',
                            price: '\$${total.toStringAsFixed(2)}',
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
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
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Outfit-Medium',
          color: AppColors.mediumGreen,
          fontSize: 16,
        ),
      ),
    );
  }
}

class SummaryItem extends StatelessWidget {
  final String title;
  final String price;
  final bool isBold;

  const SummaryItem({
    super.key,
    required this.title,
    required this.price,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Outfit',
            ),
          ),
          if (price.isNotEmpty)
            Text(
              price,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontFamily: 'Outfit',
              ),
            ),
        ],
      ),
    );
  }
}
