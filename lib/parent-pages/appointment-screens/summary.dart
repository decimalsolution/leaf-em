import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/widgets/appointment_header.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';

class Summary extends StatefulWidget {
  const Summary({super.key});

  @override
  State<Summary> createState() => _SummaryState();
}

class _SummaryState extends State<Summary> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final state = ServiceSelectionState();

    // Update combined services to ensure latest data
    state.updateCombinedPottedServices();
    state.updateCombinedBedGardenServices();

    // Platform fee is 10% of subtotal
    final double subtotal = state.totalPottedCost + state.totalBedGardenCost;
    final double platformFee = double.parse(
      (subtotal * 0.10).toStringAsFixed(2),
    );
    final double total = subtotal + platformFee;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              child: Padding(
                padding: EdgeInsets.all(size.width * 0.03),
                child: AppointmentHeader(
                  title: 'SUMMARY',
                  currentStep: 6,
                  totalSteps: 6,
                  screenHeight: size.height,
                  icon: Icons.receipt_long_rounded,
                ),
              ),
            ),

            // Content Section
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(size.width * 0.03),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Instructions Card
                        _buildInstructionsCard(size),
                        SizedBox(height: size.height * 0.02),

                        // Selected Plants Card
                        _buildSelectedPlantsCard(size, state),
                        SizedBox(height: size.height * 0.02),

                        // Equipment Summary Card
                        _buildEquipmentSummaryCard(size, state),
                        SizedBox(height: size.height * 0.02),

                        // Schedule Summary Card
                        _buildScheduleSummaryCard(size, state),
                        SizedBox(height: size.height * 0.02),

                        // Plant Care Services Card (2nd last)
                        _buildServicesSummaryCard(size, state),
                        SizedBox(height: size.height * 0.02),

                        // Pricing Summary Card (last)
                        _buildPricingSummaryCard(
                          size,
                          subtotal,
                          platformFee,
                          total,
                        ),
                        SizedBox(height: size.height * 0.02),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Section with Send Request Button
            Container(
              color: Colors.white,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(size.width * 0.03),
                  child: CustomButton(
                    text:
                        _isLoading ? 'SENDING REQUEST...' : 'SEND YOUR REQUEST',
                    onPressed:
                        _isLoading ? null : () => _sendRequest(context, state),
                    backgroundColor: AppColors.coral,
                    textColor: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionsCard(Size size) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.assignment_turned_in_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Review Your Request',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.01),
          Text(
            'Please review all the details of your plant sitting request before sending it to the sitter.',
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit',
              color: AppColors.gray,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSummaryCard(Size size, ServiceSelectionState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.local_florist_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Plant Care Services',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.02),

          // Potted Plants Section
          _buildServiceSection(
            size,
            'Potted Plants',
            Icons.eco_rounded,
            _buildPottedServicesContent(size, state),
            state.totalPottedCost,
          ),

          SizedBox(height: size.height * 0.015),

          // Beds & Garden Section
          _buildServiceSection(
            size,
            'Beds & Garden',
            Icons.grass_rounded,
            _buildBedGardenServicesContent(size, state),
            state.totalBedGardenCost,
          ),
        ],
      ),
    );
  }

  Widget _buildServiceSection(
    Size size,
    String title,
    IconData icon,
    List<Widget> content,
    double cost,
  ) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.03),
      decoration: BoxDecoration(
        color: AppColors.cream.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.mediumGreen, size: 16),
              SizedBox(width: size.width * 0.02),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
              if (cost > 0)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.025,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mediumGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '\$${cost.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Outfit-SemiBold',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: size.height * 0.01),
          ...content,
        ],
      ),
    );
  }

  List<Widget> _buildPottedServicesContent(
    Size size,
    ServiceSelectionState state,
  ) {
    List<Widget> content = [];

    if (state.selectedPottedOption != null) {
      content.add(
        _buildServiceItem(
          size,
          StringUtils.capitalizeWords(
            state.selectedPottedOption!['service']['name'],
          ),
          '\$${state.pottedWateringCost.toStringAsFixed(2)}',
        ),
      );
    }

    if (state.indoorPottedAdditionalServices.isNotEmpty) {
      content.add(_buildSubSectionHeader(size, 'Indoor Services'));
      for (var service in state.indoorPottedAdditionalServices) {
        content.add(
          _buildServiceItem(
            size,
            StringUtils.capitalizeWords(service['service']['name']) +
                ' (${state.indoorPottedAdditionalServicesPlantCount} Plants)',
            '\$${(service['rate'] * state.indoorPottedAdditionalServicesPlantCount).toStringAsFixed(2)}',
            isSubItem: true,
          ),
        );
      }
    }

    if (state.outdoorPottedAdditionalServices.isNotEmpty) {
      content.add(_buildSubSectionHeader(size, 'Outdoor Services'));
      for (var service in state.outdoorPottedAdditionalServices) {
        content.add(
          _buildServiceItem(
            size,
            StringUtils.capitalizeWords(service['service']['name']) +
                ' (${state.outdoorPottedAdditionalServicesPlantCount} Plants)',
            '\$${(service['rate'] * state.outdoorPottedAdditionalServicesPlantCount).toStringAsFixed(2)}',
            isSubItem: true,
          ),
        );
      }
    }

    if (content.isEmpty) {
      content.add(_buildEmptyState(size, 'No potted plant services selected'));
    }

    return content;
  }

  List<Widget> _buildBedGardenServicesContent(
    Size size,
    ServiceSelectionState state,
  ) {
    List<Widget> content = [];

    if (state.bedGardenOption != null) {
      content.add(
        _buildServiceItem(
          size,
          StringUtils.capitalizeWords(
            state.bedGardenOption!['service']['name'],
          ),
          '\$${state.bedGardenWateringCost.toStringAsFixed(2)}',
        ),
      );
    }

    if (state.outdoorGardenAdditionalServices.isNotEmpty) {
      content.add(_buildSubSectionHeader(size, 'Garden Services'));
      for (var service in state.outdoorGardenAdditionalServices) {
        content.add(
          _buildServiceItem(
            size,
            StringUtils.capitalizeWords(service['service']['name']) +
                ' (${state.outdoorGardenAdditionalServicesArea} Sq.ft.)',
            '\$${(service['rate'] * state.outdoorGardenAdditionalServicesArea).toStringAsFixed(2)}',
            isSubItem: true,
          ),
        );
      }
    }

    if (state.outdoorBedAdditionalServices.isNotEmpty) {
      content.add(_buildSubSectionHeader(size, 'Bed Services'));
      for (var service in state.outdoorBedAdditionalServices) {
        content.add(
          _buildServiceItem(
            size,
            StringUtils.capitalizeWords(service['service']['name']) +
                ' (${state.outdoorBedAdditionalServicesArea} Sq.ft.)',
            '\$${(service['rate'] * state.outdoorBedAdditionalServicesArea).toStringAsFixed(2)}',
            isSubItem: true,
          ),
        );
      }
    }

    if (content.isEmpty) {
      content.add(_buildEmptyState(size, 'No bed/garden services selected'));
    }

    return content;
  }

  Widget _buildSubSectionHeader(Size size, String title) {
    return Padding(
      padding: EdgeInsets.only(top: size.height * 0.01, bottom: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'Outfit-SemiBold',
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  Widget _buildServiceItem(
    Size size,
    String title,
    String price, {
    bool isSubItem = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          if (isSubItem) SizedBox(width: size.width * 0.04),
          if (isSubItem)
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray,
                shape: BoxShape.circle,
              ),
            ),
          if (isSubItem) SizedBox(width: size.width * 0.02),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: isSubItem ? 12 : 13,
                fontFamily: 'Outfit',
                color: Colors.black87,
              ),
            ),
          ),
          Text(
            price,
            style: TextStyle(
              fontSize: isSubItem ? 12 : 13,
              fontFamily: 'Outfit-Medium',
              color: AppColors.mediumGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(Size size, String message) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.01),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'Outfit',
          color: AppColors.gray,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildSelectedPlantsCard(Size size, ServiceSelectionState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.eco_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Selected Plants',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
              if (state.selectedPlants.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.025,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mediumGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${state.selectedPlants.length} Plant${state.selectedPlants.length != 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Outfit-SemiBold',
                      color: AppColors.mediumGreen,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: size.height * 0.015),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(size.width * 0.03),
            decoration: BoxDecoration(
              color: AppColors.cream.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.lightGreen.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.selectedPlants.isNotEmpty) ...[
                  ...state.selectedPlants.map<Widget>(
                    (plant) => _buildPlantItem(size, plant),
                  ),
                ] else
                  _buildEmptyState(size, 'No plants selected'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentSummaryCard(Size size, ServiceSelectionState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.build_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Equipment & Chemicals',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.015),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(size.width * 0.03),
            decoration: BoxDecoration(
              color: AppColors.cream.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.lightGreen.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.chemicalEquipment.isNotEmpty) ...[
                  ...state.chemicalEquipment.map<Widget>(
                    (e) => _buildEquipmentItem(size, e['name'].toString()),
                  ),
                ],
                if (state.customChemicalEquipment.isNotEmpty) ...[
                  if (state.chemicalEquipment.isNotEmpty)
                    SizedBox(height: size.height * 0.005),
                  ...state.customChemicalEquipment.map<Widget>(
                    (name) => _buildEquipmentItem(size, name, isCustom: true),
                  ),
                ],
                if (state.chemicalEquipment.isEmpty &&
                    state.customChemicalEquipment.isEmpty)
                  _buildEmptyState(size, 'No equipment/chemicals selected'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantItem(Size size, dynamic plant) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mediumGreen,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: size.width * 0.02),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.name ?? 'Unnamed Plant',
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.black87,
                  ),
                ),
                if (plant.location != null && plant.location!.isNotEmpty)
                  Text(
                    plant.location!,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Outfit',
                      color: AppColors.gray,
                    ),
                  ),
                if (plant.category != null && plant.category!.isNotEmpty)
                  Text(
                    plant.category!,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Outfit',
                      color: AppColors.mediumGreen,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentItem(Size size, String name, {bool isCustom = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mediumGreen,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: size.width * 0.02),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit',
                color: Colors.black87,
              ),
            ),
          ),
          if (isCustom)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              margin: EdgeInsets.only(right: size.width * 0.02),
              decoration: BoxDecoration(
                color: AppColors.coral.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Custom',
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.coral,
                ),
              ),
            ),
          Text(
            'Included',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleSummaryCard(Size size, ServiceSelectionState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.schedule_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Schedule Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.015),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(size.width * 0.03),
            decoration: BoxDecoration(
              color: AppColors.cream.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.lightGreen.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildScheduleItem(
                  size,
                  Icons.calendar_today_rounded,
                  'Date',
                  _formatDate(state.selectedDate),
                ),
                SizedBox(height: size.height * 0.008),
                _buildScheduleItem(
                  size,
                  Icons.access_time_rounded,
                  'Time Window',
                  '${_formatTimeOfDay(state.startTime)} - ${_formatTimeOfDay(state.endTime)}',
                ),
                if (state.isRecurring) ...[
                  SizedBox(height: size.height * 0.008),
                  _buildScheduleItem(
                    size,
                    Icons.repeat_rounded,
                    'Recurring',
                    state.recurrencePattern ?? 'Not specified',
                  ),
                  if (state.recurrencePattern != null) ...[
                    SizedBox(height: size.height * 0.008),
                    ..._buildRecurrenceDetails(size, state),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(
    Size size,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, color: AppColors.mediumGreen, size: 16),
        SizedBox(width: size.width * 0.025),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontFamily: 'Outfit',
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  int? _calculateOccurrenceCount(ServiceSelectionState state) {
    if (state.occurrenceCount != null && state.occurrenceCount! > 0) {
      return state.occurrenceCount;
    }
    if (state.endCondition == 'Date' &&
        state.selectedDate != null &&
        state.selectedEndDate != null &&
        state.recurrencePattern != null &&
        state.recurrencePattern!.isNotEmpty) {
      final start = DateTime(
        state.selectedDate!.year,
        state.selectedDate!.month,
        state.selectedDate!.day,
      );
      final end = DateTime(
        state.selectedEndDate!.year,
        state.selectedEndDate!.month,
        state.selectedEndDate!.day,
      );
      int count = 0;
      switch (state.recurrencePattern) {
        case 'Weekly':
        case 'Every Other Week':
          if (state.selectedWeeklyDays.isEmpty) return null;
          // For each week, check if the selected day occurs between start and end
          DateTime current = start;
          while (!current.isAfter(end)) {
            if (state.selectedWeeklyDays.contains(current.weekday)) {
              count++;
            }
            current = current.add(Duration(days: 1));
          }
          break;
        case 'Twice a Week':
          if (state.selectedTwiceWeeklyDays.length != 2) return null;
          DateTime current = start;
          while (!current.isAfter(end)) {
            if (state.selectedTwiceWeeklyDays.contains(current.weekday)) {
              count++;
            }
            current = current.add(Duration(days: 1));
          }
          break;
        case 'Monthly':
          if (state.monthlyDate == null) return null;
          DateTime current = DateTime(
            start.year,
            start.month,
            state.monthlyDate!,
          );
          if (current.isBefore(start)) {
            current = DateTime(start.year, start.month + 1, state.monthlyDate!);
          }
          while (!current.isAfter(end)) {
            if (current.day == state.monthlyDate) {
              count++;
            }
            int nextMonth = current.month + 1;
            int nextYear = current.year;
            if (nextMonth > 12) {
              nextMonth = 1;
              nextYear++;
            }
            try {
              current = DateTime(nextYear, nextMonth, state.monthlyDate!);
            } catch (_) {
              // Skip months that don't have this date (e.g., Feb 30)
              current = DateTime(
                nextYear,
                nextMonth,
                1,
              ).add(Duration(days: 31));
            }
          }
          break;
        default:
          return null;
      }
      return count > 0 ? count : null;
    }
    return null;
  }

  List<Widget> _buildRecurrenceDetails(Size size, ServiceSelectionState state) {
    List<Widget> details = [];
    final pattern = state.recurrencePattern!;

    // Show selected days for different patterns
    if (pattern == 'Weekly' || pattern == 'Every Other Week') {
      if (state.selectedWeeklyDays.isNotEmpty) {
        final dayNames = _getDayNames(state.selectedWeeklyDays);
        details.add(
          _buildScheduleItem(size, Icons.today_rounded, 'Day', dayNames),
        );
        details.add(SizedBox(height: size.height * 0.008));
      }
    } else if (pattern == 'Twice a Week') {
      if (state.selectedTwiceWeeklyDays.isNotEmpty) {
        final dayNames = _getDayNames(state.selectedTwiceWeeklyDays);
        details.add(
          _buildScheduleItem(size, Icons.today_rounded, 'Days', dayNames),
        );
        details.add(SizedBox(height: size.height * 0.008));
      }
    } else if (pattern == 'Monthly') {
      if (state.monthlyDate != null) {
        details.add(
          _buildScheduleItem(
            size,
            Icons.calendar_month_rounded,
            'Monthly Date',
            '${state.monthlyDate}${_getOrdinalSuffix(state.monthlyDate!)} of month',
          ),
        );
        details.add(SizedBox(height: size.height * 0.008));
      }
    }

    // Always show occurrence count (calculated if not set)
    final calculatedCount = _calculateOccurrenceCount(state);
    details.add(
      _buildScheduleItem(
        size,
        Icons.confirmation_number_rounded,
        'Occurrences',
        calculatedCount != null ? '$calculatedCount times' : 'Not specified',
      ),
    );

    // Show end condition
    if (state.endCondition != null) {
      details.add(SizedBox(height: size.height * 0.008));

      if (state.endCondition == 'Date' && state.selectedEndDate != null) {
        details.add(
          _buildScheduleItem(
            size,
            Icons.event_rounded,
            'Ends On',
            _formatDate(state.selectedEndDate),
          ),
        );
      }
    }

    return details;
  }

  String _getDayNames(List<int> dayNumbers) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return dayNumbers.map((dayNum) => dayNames[dayNum - 1]).join(', ');
  }

  String _getOrdinalSuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  Widget _buildPricingSummaryCard(
    Size size,
    double subtotal,
    double platformFee,
    double total,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.attach_money_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Pricing Summary',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.015),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(size.width * 0.04),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.lightGreen.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _buildPriceItem(
                  size,
                  'Subtotal',
                  '\$${subtotal.toStringAsFixed(2)}',
                ),
                SizedBox(height: size.height * 0.01),
                _buildPriceItem(
                  size,
                  'Platform Service Fee (10%)',
                  '\$${platformFee.toStringAsFixed(2)}',
                ),
                SizedBox(height: size.height * 0.015),
                Container(
                  height: 1,
                  color: AppColors.lightGreen.withOpacity(0.3),
                ),
                SizedBox(height: size.height * 0.015),
                _buildPriceItem(
                  size,
                  'Total Amount',
                  '\$${total.toStringAsFixed(2)}',
                  isTotal: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceItem(
    Size size,
    String label,
    String amount, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
            color: isTotal ? AppColors.darkGreen : Colors.black87,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontFamily: isTotal ? 'Outfit-Bold' : 'Outfit-Medium',
            color: isTotal ? AppColors.mediumGreen : Colors.black87,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not selected';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _toIso8601WithOffset(DateTime dateTime) {
    final offset = dateTime.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return '${dateTime.toIso8601String()}$sign$hours:$minutes';
  }

  Future<void> _sendRequest(
    BuildContext context,
    ServiceSelectionState state,
  ) async {
    setState(() {
      _isLoading = true;
    });

    final appointmentData = _buildAppointmentData(state);
    final result = await AppointmentService().createAppointment(
      appointmentData,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      _showSuccessDialog(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to send request'),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _showSuccessDialog(BuildContext context) {
    final size = MediaQuery.of(context).size;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return AnimatedScale(
          scale: 1.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: size.width * 0.05),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: AppColors.mediumGreen.withOpacity(0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header section with gradient background
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(size.width * 0.06),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.mediumGreen.withOpacity(0.05),
                            AppColors.lightGreen.withOpacity(0.1),
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          // Success icon with animated rings
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              // Outer ring
                              Container(
                                width: size.width * 0.24,
                                height: size.width * 0.24,
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(
                                    0.08,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // Middle ring
                              Container(
                                width: size.width * 0.19,
                                height: size.width * 0.19,
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(
                                    0.15,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // Inner ring with icon
                              Container(
                                width: size.width * 0.14,
                                height: size.width * 0.14,
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.mediumGreen.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: size.width * 0.08,
                                  weight: 2.0,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: size.height * 0.025),
                          Text(
                            'Request Sent Successfully!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontFamily: 'Outfit-Bold',
                              color: AppColors.darkGreen,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Content section
                    Padding(
                      padding: EdgeInsets.all(size.width * 0.06),
                      child: Column(
                        children: [
                          // Description
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.03,
                              vertical: size.height * 0.01,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cream.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Your plant sitting request has been sent to the sitter. They will review and respond to your request soon.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit',
                                color: AppColors.gray,
                                height: 1.5,
                              ),
                            ),
                          ),

                          SizedBox(height: size.height * 0.025),

                          // Info badge
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.04,
                              vertical: size.height * 0.01,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mediumGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: AppColors.mediumGreen,
                                ),
                                SizedBox(width: size.width * 0.025),
                                Expanded(
                                  child: Text(
                                    'You\'ll receive notifications about updates',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Medium',
                                      color: AppColors.mediumGreen,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: size.height * 0.03),

                          // Action buttons
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Container(
                                  height: size.height * 0.055,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(context).popUntil((route) {
                                        return route.settings.name == null &&
                                            route is MaterialPageRoute &&
                                            (route.settings
                                                    is MaterialPageRoute &&
                                                (route as MaterialPageRoute)
                                                        .builder(context)
                                                    is Bookappointment);
                                      });
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  const RequestedAppointment(),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.mediumGreen,
                                      foregroundColor: Colors.white,
                                      elevation: 4,
                                      shadowColor: AppColors.mediumGreen
                                          .withOpacity(0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.assignment_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: size.width * 0.02),
                                        Text(
                                          'VIEW REQUESTS',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontFamily: 'Outfit-SemiBold',
                                            color: Colors.white,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Map<String, dynamic> _buildAppointmentData(ServiceSelectionState state) {
    // Helper to combine date and time
    DateTime combineDateAndTime(DateTime date, TimeOfDay time) {
      return DateTime(date.year, date.month, date.day, time.hour, time.minute);
    }

    final DateTime baseDate = state.selectedDate;
    final DateTime startDateTime = combineDateAndTime(
      baseDate,
      state.startTime,
    );
    final DateTime endDateTime = combineDateAndTime(baseDate, state.endTime);

    return {
      // Potted services
      'potted_option': state.selectedPottedOption,
      'indoor_potted_additional_services': state.indoorPottedAdditionalServices,
      'indoor_potted_plant_count':
          state.indoorPottedAdditionalServicesPlantCount,
      'indoor_potted_additional_cost': state.indoorPottedAdditionalServicesCost,
      'outdoor_potted_additional_services':
          state.outdoorPottedAdditionalServices,
      'outdoor_potted_plant_count':
          state.outdoorPottedAdditionalServicesPlantCount,
      'outdoor_potted_additional_cost':
          state.outdoorPottedAdditionalServicesCost,
      'potted_cost': state.totalPottedCost,

      // Bed garden services
      'bed_garden_option': state.bedGardenOption,
      'outdoor_garden_additional_services':
          state.outdoorGardenAdditionalServices,
      'outdoor_garden_area': state.outdoorGardenAdditionalServicesArea,
      'outdoor_garden_additional_cost':
          state.outdoorGardenAdditionalServicesCost,
      'outdoor_bed_additional_services': state.outdoorBedAdditionalServices,
      'outdoor_bed_area': state.outdoorBedAdditionalServicesArea,
      'outdoor_bed_additional_cost': state.outdoorBedAdditionalServicesCost,
      'bed_garden_cost': state.totalBedGardenCost,

      // Equipment and pricing
      'chemical_equipment': state.chemicalEquipment,
      'custom_chemical_equipment': state.customChemicalEquipment,
      'subtotal': state.totalPottedCost + state.totalBedGardenCost,
      'platform_fee':
          ((state.totalPottedCost + state.totalBedGardenCost) * 0.10),
      'total': (state.totalPottedCost + state.totalBedGardenCost) * 1.10,

      // Location and scheduling
      'location': state.selectedLocation,
      'start_date': _toIso8601WithOffset(startDateTime),
      'end_date': _toIso8601WithOffset(endDateTime),
      'start_time':
          '${state.startTime.hour == 0 ? '00' : state.startTime.hour}:${state.startTime.minute == 0 ? '00' : state.startTime.minute} ${state.startTime.period.name}',
      'end_time':
          '${state.endTime.hour == 0 ? '00' : state.endTime.hour}:${state.endTime.minute == 0 ? '00' : state.endTime.minute} ${state.endTime.period.name}',
      'is_recurring': state.isRecurring,
      'recurrence_pattern': state.recurrencePattern,
      'end_condition': state.endCondition,
      'selected_weekly_days': state.selectedWeeklyDays,
      'selected_twice_weekly_days': state.selectedTwiceWeeklyDays,
      'monthly_date': state.monthlyDate,
      'selected_end_date':
          state.selectedEndDate != null
              ? _toIso8601WithOffset(state.selectedEndDate!)
              : null,
      'occurrence_count': state.occurrenceCount,
      'sitter_id': state.sitterId,

      // Selected plants
      'selected_plants':
          state.selectedPlants.map((plant) => plant.toJson()).toList(),
      'plant_count': state.selectedPlants.length,
      // Add more fields as needed
    };
  }
}
