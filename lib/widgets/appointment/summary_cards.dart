import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/models/user.dart';

class SummaryCards {
  static Widget buildInstructionsCard(Size size) {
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

  static Widget buildSitterDetailsCard(
    Size size, {
    required User? selectedSitter,
    required bool isLoadingSitter,
    required String? sitterError,
  }) {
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
                  Icons.person_rounded,
                  color: AppColors.mediumGreen,
                  size: 18,
                ),
              ),
              SizedBox(width: size.width * 0.025),
              Expanded(
                child: Text(
                  'Sitter Details',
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
                if (selectedSitter != null) ...[
                  _buildSitterProfileRow(size, selectedSitter),
                ] else if (isLoadingSitter) ...[
                  _buildSitterLoadingState(size),
                ] else if (sitterError != null) ...[
                  SummaryWidgets.buildErrorState(size, sitterError),
                ] else ...[
                  SummaryWidgets.buildEmptyState(
                    size,
                    'Sitter details not available',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildSitterProfileRow(Size size, User selectedSitter) {
    final sitterName =
        '${selectedSitter.firstName ?? ''} ${selectedSitter.lastName ?? ''}'
            .trim();
    final experience = selectedSitter.experience ?? 0;
    final rating = selectedSitter.avgRating ?? 0.0;

    return Row(
      children: [
        CircleAvatar(
          radius: size.width * 0.06,
          backgroundImage: AssetImage('assets/images/profile.png'),
          backgroundColor: AppColors.lightGreen.withOpacity(0.2),
        ),
        SizedBox(width: size.width * 0.04),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sitterName,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: 2),
              Row(
                children: [
                  Icon(Icons.star_rounded, color: AppColors.yellow, size: 16),
                  SizedBox(width: 4),
                  Text(
                    '${rating.toStringAsFixed(1)} • $experience years experience',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Outfit',
                      color: AppColors.gray,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _buildSitterLoadingState(Size size) {
    return Row(
      children: [
        // Loading placeholder for profile image
        Container(
          width: size.width * 0.12,
          height: size.width * 0.12,
          decoration: BoxDecoration(
            color: AppColors.lightGreen.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: SizedBox(
              width: size.width * 0.06,
              height: size.width * 0.06,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.mediumGreen,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: size.width * 0.04),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Loading placeholder for name
              Container(
                height: 18,
                width: size.width * 0.4,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(height: 6),
              // Loading placeholder for rating and experience
              Container(
                height: 14,
                width: size.width * 0.6,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget buildSelectedPlantsCard(
    Size size,
    ServiceSelectionState state,
  ) {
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
                    (plant) => SummaryWidgets.buildPlantItem(size, plant),
                  ),
                ] else
                  SummaryWidgets.buildEmptyState(size, 'No plants selected'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildEquipmentSummaryCard(
    Size size,
    ServiceSelectionState state,
  ) {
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
                    (e) => SummaryWidgets.buildEquipmentItem(
                      size,
                      e['name'].toString(),
                    ),
                  ),
                ],
                if (state.customChemicalEquipment.isNotEmpty) ...[
                  if (state.chemicalEquipment.isNotEmpty)
                    SizedBox(height: size.height * 0.005),
                  ...state.customChemicalEquipment.map<Widget>(
                    (name) => SummaryWidgets.buildEquipmentItem(
                      size,
                      name,
                      isCustom: true,
                    ),
                  ),
                ],
                if (state.chemicalEquipment.isEmpty &&
                    state.customChemicalEquipment.isEmpty)
                  SummaryWidgets.buildEmptyState(
                    size,
                    'No equipment/chemicals selected',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildPricingSummaryCard(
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
                SummaryWidgets.buildPriceItem(
                  size,
                  'Subtotal',
                  '\$${subtotal.toStringAsFixed(2)}',
                ),
                SizedBox(height: size.height * 0.01),
                SummaryWidgets.buildPriceItem(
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
                SummaryWidgets.buildPriceItem(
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
}

class SummaryWidgets {
  static Widget buildLoadingState(Size size, String message) {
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

  static Widget buildErrorState(Size size, String message) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.01),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'Outfit',
          color: AppColors.coral,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  static Widget buildEmptyState(Size size, String message) {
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

  static Widget buildPlantItem(Size size, dynamic plant) {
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

  static Widget buildEquipmentItem(
    Size size,
    String name, {
    bool isCustom = false,
  }) {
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

  static Widget buildPriceItem(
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
}
