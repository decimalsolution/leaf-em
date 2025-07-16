import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/widgets/section_header_widget.dart';

class EquipmentSectionWidget extends StatelessWidget {
  final List<dynamic> equipments;
  final List<dynamic> customEquipments;
  final String? emptyStateTitle;
  final String? emptyStateDescription;
  final IconData? emptyStateIcon;

  const EquipmentSectionWidget({
    super.key,
    required this.equipments,
    this.customEquipments = const [],
    this.emptyStateTitle,
    this.emptyStateDescription,
    this.emptyStateIcon,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasEquipment =
        equipments.isNotEmpty || customEquipments.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        SectionHeaderWidget(
          icon: Icons.build_outlined,
          title: 'Parent Owned Equipment',
        ),

        const SizedBox(height: 16),

        // Equipment Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child:
              hasEquipment
                  ? _buildEquipmentList()
                  : _buildEmptyEquipmentState(),
        ),
      ],
    );
  }

  Widget _buildEquipmentList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'The plant sitter will bring the following equipment:',
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit',
            color: Colors.grey[600],
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        ..._buildEquipmentItems(),
      ],
    );
  }

  List<Widget> _buildEquipmentItems() {
    List<Widget> items = [];

    // Standard equipment items
    for (int i = 0; i < equipments.length; i++) {
      String label;
      if (equipments[i] is Map && equipments[i].containsKey('label')) {
        label = equipments[i]['label'].toString();
      } else {
        label = equipments[i].toString();
      }
      items.add(
        _buildEquipmentItem(
          StringUtils.capitalizeWords(label),
          isLast: i == equipments.length - 1 && customEquipments.isEmpty,
          isCustom: false,
        ),
      );
    }

    // Custom equipment items
    for (int i = 0; i < customEquipments.length; i++) {
      items.add(
        _buildEquipmentItem(
          StringUtils.capitalizeWords(customEquipments[i].toString()),
          isLast: i == customEquipments.length - 1,
          isCustom: true,
        ),
      );
    }

    return items;
  }

  Widget _buildEquipmentItem(
    String equipmentName, {
    bool isLast = false,
    bool isCustom = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.eco_outlined,
              size: 16,
              color: AppColors.mediumGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              equipmentName,
              style: const TextStyle(
                fontSize: 15,
                fontFamily: 'Outfit-Medium',
                color: Colors.black87,
                height: 1.3,
              ),
            ),
          ),
          if (isCustom)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              margin: const EdgeInsets.only(left: 8),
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
        ],
      ),
    );
  }

  Widget _buildEmptyEquipmentState() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(50),
          ),
          child: Icon(
            emptyStateIcon ?? Icons.check_circle_outline,
            size: 32,
            color: Colors.green[600],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          emptyStateTitle ?? 'Sitter Will Bring All Equipment',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          emptyStateDescription ??
              'Since you don\'t have equipment available, your plant sitter will bring all the necessary tools and supplies for this service.',
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit',
            color: Colors.grey[600],
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
