import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class EquipmentUsedWidget extends StatelessWidget {
  final List<dynamic> equipments;

  const EquipmentUsedWidget({super.key, required this.equipments});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(),
        const SizedBox(height: 16),
        _buildEquipmentContainer(screenWidth),
      ],
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.mediumGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.build_outlined,
            color: AppColors.mediumGreen,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Equipment Used',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentContainer(double screenWidth) {
    return Container(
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
          equipments.isEmpty
              ? _buildEmptyEquipmentState()
              : _buildEquipmentList(),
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
            Icons.check_circle_outline,
            size: 32,
            color: Colors.green[600],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'No Additional Equipment Needed',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your plant sitter used only basic tools for this service.',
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

  Widget _buildEquipmentList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Equipment and tools used during the service:',
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit',
            color: Colors.grey[600],
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        ...equipments.asMap().entries.map((entry) {
          final equipment = entry.value;
          final isLast = entry.key == equipments.length - 1;
          return _buildEquipmentItem(equipment['label'] ?? '', isLast);
        }),
      ],
    );
  }

  Widget _buildEquipmentItem(String equipmentName, bool isLast) {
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
              Icons.build_outlined,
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
        ],
      ),
    );
  }
}
