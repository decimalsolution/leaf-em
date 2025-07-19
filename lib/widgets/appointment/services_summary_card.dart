import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class ServicesSummaryCard {
  static Widget build(Size size, ServiceSelectionState state) {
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
          if (state.selectedPottedOption != null ||
              state.indoorPottedAdditionalServices.isNotEmpty ||
              state.outdoorPottedAdditionalServices.isNotEmpty) ...[
            _buildServiceSection(
              size,
              'Potted Plants',
              Icons.eco_rounded,
              _buildPottedServicesContent(size, state),
              state.totalPottedCost,
            ),
            if (state.bedGardenOption != null ||
                state.outdoorGardenAdditionalServices.isNotEmpty ||
                state.outdoorBedAdditionalServices.isNotEmpty)
              SizedBox(height: size.height * 0.015),
          ],

          // Beds & Garden Section
          if (state.bedGardenOption != null ||
              state.outdoorGardenAdditionalServices.isNotEmpty ||
              state.outdoorBedAdditionalServices.isNotEmpty) ...[
            _buildServiceSection(
              size,
              'Beds & Garden',
              Icons.grass_rounded,
              _buildBedGardenServicesContent(size, state),
              state.totalBedGardenCost,
            ),
          ],
        ],
      ),
    );
  }

  static Widget _buildServiceSection(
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

  static List<Widget> _buildPottedServicesContent(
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

  static List<Widget> _buildBedGardenServicesContent(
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

  static Widget _buildSubSectionHeader(Size size, String title) {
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

  static Widget _buildServiceItem(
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

  static Widget _buildEmptyState(Size size, String message) {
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
}
