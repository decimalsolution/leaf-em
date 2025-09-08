import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/utils/appointment_overview_helpers.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/sitter-pages/view-parent-reviews.dart';

class AppointmentInfoWidget extends StatelessWidget {
  final Map<String, dynamic>? appointmentData;
  final List<dynamic> appointmentPlants;
  final String userType;

  const AppointmentInfoWidget({
    super.key,
    required this.appointmentData,
    required this.appointmentPlants,
    required this.userType,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> services = appointmentData?['services'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.calendar_month_outlined,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Appointment Details',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPersonInfo(context),
              const SizedBox(height: 24),
              _buildDateTimeInfo(),
              const SizedBox(height: 24),
              if (appointmentPlants.isNotEmpty) ...[
                _buildPlantsSection(),
                const SizedBox(height: 24),
              ],
              if (AppointmentOverviewHelpers.shouldShowEquipment(
                appointmentData,
              )) ...[
                _buildEquipmentSection(),
                const SizedBox(height: 24),
              ],
              _buildServicesSection(services),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonInfo(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.mediumGreen, AppColors.lightGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(Icons.person, size: 24, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              userType == 'plant_sitter'
                  ? GestureDetector(
                    onTap: () {
                      print(appointmentData?['plantParent']);
                      if (appointmentData?['plantParent'] != null) {
                        final parentId =
                            appointmentData!['plantParent']['id']?.toString();
                        if (parentId != null) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      ViewParentReviews(parentId: parentId),
                            ),
                          );
                        }
                      }
                    },
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${appointmentData?['plantParent']['firstName']} ${appointmentData?['plantParent']['lastName']}',
                            style: TextStyle(
                              fontFamily: 'Outfit-SemiBold',
                              fontSize: 16,
                              color: AppColors.mediumGreen,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.star_border,
                          size: 16,
                          color: AppColors.mediumGreen,
                        ),
                      ],
                    ),
                  )
                  : Text(
                    userType == 'plant_parent'
                        ? '${appointmentData?['plantSitter']['firstName']} ${appointmentData?['plantSitter']['lastName']}'
                        : '${appointmentData?['plantParent']['firstName']} ${appointmentData?['plantParent']['lastName']}',
                    style: const TextStyle(
                      fontFamily: 'Outfit-SemiBold',
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
              const SizedBox(height: 2),
              Text(
                'ID: ${appointmentData != null && appointmentData!['appointmentNo'] != null ? appointmentData!['appointmentNo'] : (appointmentData != null && appointmentData!['id'] != null ? appointmentData!['id'].toString().substring(0, 8) : '')}',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeInfo() {
    return Row(
      children: [
        Expanded(
          child: _buildDateInfoItem(Icons.calendar_today_outlined, 'Date'),
        ),
        const SizedBox(width: 16),
        Expanded(child: _buildTimeInfoItem(Icons.access_time_outlined, 'Time')),
      ],
    );
  }

  Widget _buildDateInfoItem(IconData icon, String label) {
    final hasRescheduledSchedule =
        appointmentData?['appointmentSlot']?['rescheduledSchedule']?['startDate'] !=
            null &&
        appointmentData?['appointmentSlot']?['rescheduledSchedule']?['endDate'] !=
            null;

    final originalStartDate = appointmentData?['schedule']['startDate'];
    final rescheduledStartDate =
        appointmentData?['appointmentSlot']?['rescheduledSchedule']?['startDate'];

    final status = appointmentData?['appointmentSlot']?['status'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (hasRescheduledSchedule && status == 'rescheduled') ...[
          Text(
            originalStartDate != null
                ? DateFormat(
                  'MMM d, yyyy',
                ).format(DateTime.parse(originalStartDate).toLocal())
                : '',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.red,
              decorationThickness: 2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            rescheduledStartDate != null
                ? DateFormat(
                  'MMM d, yyyy',
                ).format(DateTime.parse(rescheduledStartDate).toLocal())
                : '',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.green[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ] else
          Text(
            originalStartDate != null
                ? DateFormat(
                  'MMM d, yyyy',
                ).format(DateTime.parse(originalStartDate).toLocal())
                : '',
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.black87,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
      ],
    );
  }

  Widget _buildTimeInfoItem(IconData icon, String label) {
    final hasRescheduledSchedule =
        appointmentData?['appointmentSlot']?['rescheduledSchedule']?['startDate'] !=
            null &&
        appointmentData?['appointmentSlot']?['rescheduledSchedule']?['endDate'] !=
            null;

    final originalStartDate = appointmentData?['schedule']['startDate'];
    final originalEndDate = appointmentData?['schedule']['endDate'];
    final rescheduledStartDate =
        appointmentData?['appointmentSlot']?['rescheduledSchedule']?['startDate'];
    final rescheduledEndDate =
        appointmentData?['appointmentSlot']?['rescheduledSchedule']?['endDate'];

    final status = appointmentData?['appointmentSlot']?['status'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (hasRescheduledSchedule && status == 'rescheduled') ...[
          Text(
            originalStartDate != null && originalEndDate != null
                ? "${DateFormat('h:mm a').format(DateTime.parse(originalStartDate).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(originalEndDate).toLocal())}"
                : '',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.red,
              decorationThickness: 2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            rescheduledStartDate != null && rescheduledEndDate != null
                ? "${DateFormat('h:mm a').format(DateTime.parse(rescheduledStartDate).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(rescheduledEndDate).toLocal())}"
                : '',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.green[700],
              fontWeight: FontWeight.bold,
            ),
          ),
        ] else
          Text(
            originalStartDate != null && originalEndDate != null
                ? "${DateFormat('h:mm a').format(DateTime.parse(originalStartDate).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(originalEndDate).toLocal())}"
                : '',
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Medium',
              color: Colors.black87,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
      ],
    );
  }

  Widget _buildPlantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.eco_rounded, size: 18, color: AppColors.mediumGreen),
            const SizedBox(width: 8),
            Text(
              'Selected Plants',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.mediumGreen,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${appointmentPlants.length} Plant${appointmentPlants.length != 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.mediumGreen,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
              appointmentPlants.map((p) => _buildPlantItemRow(p)).toList(),
        ),
      ],
    );
  }

  Widget _buildPlantItemRow(dynamic appointmentPlant) {
    final plant = (appointmentPlant ?? {})['plant'] ?? {};
    final String name = plant['name'] ?? 'Unnamed Plant';
    final String location = plant['summary']?['locationLabel'] ?? '';
    final String category = plant['summary']?['categoryLabel'] ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mediumGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.black87,
                  ),
                ),
                if (location.isNotEmpty)
                  Text(
                    location,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Outfit',
                      color: AppColors.gray,
                    ),
                  ),
                if (category.isNotEmpty)
                  Text(
                    category,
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

  Widget _buildEquipmentSection() {
    final equipments = appointmentData?['equipments'] ?? [];
    final customEquipments =
        (appointmentData?['customChemicalEquipment'] ??
                appointmentData?['appointmentSlot']?['customChemicalEquipment'] ??
                [])
            as List<dynamic>;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.build_rounded, size: 18, color: AppColors.mediumGreen),
            const SizedBox(width: 8),
            Text(
              'Equipment & Chemicals',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.mediumGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildEquipmentItems(equipments, customEquipments),
      ],
    );
  }

  Widget _buildEquipmentItems(
    List<dynamic> equipments,
    List<dynamic> customEquipments,
  ) {
    List<Widget> items = [];

    // Standard equipment items
    for (var eq in equipments) {
      String label;
      if (eq is Map && eq.containsKey('label')) {
        label = eq['label'].toString();
      } else {
        label = eq.toString();
      }
      items.add(_buildEquipmentItemRow(label, isCustom: false));
    }

    // Custom equipment items
    if (customEquipments.isNotEmpty) {
      if (items.isNotEmpty) {
        items.add(const SizedBox(height: 4));
      }
      for (var ce in customEquipments) {
        items.add(_buildEquipmentItemRow(ce.toString(), isCustom: true));
      }
    }

    if (items.isEmpty) {
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            'No equipment/chemicals selected',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: AppColors.gray,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    return Column(children: items);
  }

  Widget _buildEquipmentItemRow(String name, {bool isCustom = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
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
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit',
                color: Colors.black87,
              ),
            ),
          ),
          if (isCustom)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              margin: const EdgeInsets.only(right: 8),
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

  Widget _buildServicesSection(List<dynamic> services) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.eco_outlined, size: 18, color: AppColors.mediumGreen),
            const SizedBox(width: 8),
            Text(
              'Services',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.mediumGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildGroupedServices(services),
      ],
    );
  }

  Widget _buildGroupedServices(List<dynamic> services) {
    // Group services by constantDetail
    Map<String, List<dynamic>> groupedServices = {};

    for (var service in services) {
      String groupKey = service['constantDetail']?['value'] ?? 'Other';
      if (!groupedServices.containsKey(groupKey)) {
        groupedServices[groupKey] = [];
      }
      groupedServices[groupKey]!.add(service);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          groupedServices.entries.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.key != 'Other')
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        StringUtils.capitalizeWords(entry.key),
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Outfit-SemiBold',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ),
                  ...entry.value.map((service) {
                    return Container(
                      padding: EdgeInsets.only(
                        left: entry.key != 'Other' ? 16 : 0,
                        bottom: 4,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppointmentOverviewHelpers.getServiceDisplayText(
                                service,
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                fontFamily: 'Outfit',
                                color: Colors.black87,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            );
          }).toList(),
    );
  }
}
