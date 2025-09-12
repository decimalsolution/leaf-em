import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/utils/appointment_overview_helpers.dart';
import 'package:leaf_em/widgets/dialogs/edit_service_dialog.dart';

class PaymentSummaryWidget extends StatelessWidget {
  final List<Map<String, dynamic>> summaries;
  final Map<String, dynamic>? appointmentData;
  final List<Map<String, dynamic>>? negotiations;
  final String userType;
  final bool isEditing;
  final bool saveChanges;
  final VoidCallback? onEditToggle;
  final Function(Map<String, dynamic>, double) onServiceUpdate;

  const PaymentSummaryWidget({
    super.key,
    required this.summaries,
    required this.appointmentData,
    this.negotiations,
    required this.userType,
    required this.isEditing,
    required this.saveChanges,
    this.onEditToggle,
    required this.onServiceUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final showEditIcon = AppointmentOverviewHelpers.canEditAppointment(
      appointmentData,
      userType,
    );

    final showParentNegotiationHelper =
        userType == 'plant_parent' &&
        appointmentData?['summary'] != null &&
        appointmentData?['summary']['status'] == 'negotiated' &&
        appointmentData?['summary']['approvalStatus'] == 'pending' &&
        negotiations != null &&
        negotiations!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(showEditIcon),
        if (showParentNegotiationHelper) ...[
          const SizedBox(height: 12),
          _buildParentNegotiationHelper(),
        ],
        if (showEditIcon && !saveChanges) ...[
          const SizedBox(height: 12),
          _buildEditingHelper(),
        ],
        const SizedBox(height: 16),
        _buildPaymentContainer(context),
      ],
    );
  }

  Widget _buildHeader(bool showEditIcon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.mediumGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.receipt_outlined,
            color: AppColors.mediumGreen,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Payment Summary',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        const Spacer(),
        if (showEditIcon && onEditToggle != null)
          IconButton(
            icon: Icon(
              isEditing ? Icons.check_circle : Icons.edit,
              color: AppColors.mediumGreen,
            ),
            onPressed: onEditToggle,
          ),
      ],
    );
  }

  Widget _buildParentNegotiationHelper() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFFFFF3E0), // light orange
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0xFFFFB300).withOpacity(0.3), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Color(0xFFFFB300), // amber
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'The sitter has requested a price change. The updated prices are shown below. Please review and accept or decline the new pricing.',
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit-Medium',
                color: Color(0xFF8D6E63),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditingHelper() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: AppColors.mediumGreen,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Tap the edit icon above to modify service pricing before accepting',
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Outfit',
                color: AppColors.mediumGreen,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentContainer(BuildContext context) {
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
      child: Column(
        children: [
          _buildServicesList(context),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            height: 1,
            color: Colors.grey[200],
          ),
          _buildSummaryItems(),
        ],
      ),
    );
  }

  Widget _buildServicesList(BuildContext context) {
    final services =
        summaries.where((service) => service['type'] == 'services').toList();

    return _buildGroupedServiceItems(context, services);
  }

  Widget _buildGroupedServiceItems(
    BuildContext context,
    List<Map<String, dynamic>> services,
  ) {
    // Group services by constantDetail for payment display
    Map<String, List<Map<String, dynamic>>> groupedServices = {};

    for (var service in services) {
      // Get the group key from the original appointment data
      String groupKey = 'Other'; // Default fallback

      // Try to find the service in the original appointment data to get constantDetail
      if (appointmentData?['services'] != null) {
        final originalServices = appointmentData!['services'] as List<dynamic>;
        final matchingService = originalServices.firstWhere(
          (originalService) =>
              originalService['label'] == service['label'] ||
              originalService['_id'] == service['_id'] ||
              originalService['id'] == service['id'],
          orElse: () => null,
        );

        if (matchingService != null) {
          groupKey = matchingService['constantDetail']?['value'] ?? 'Other';
        }
      }

      if (!groupedServices.containsKey(groupKey)) {
        groupedServices[groupKey] = [];
      }
      groupedServices[groupKey]!.add(service);
    }

    List<Widget> serviceItems = [];

    groupedServices.forEach((groupKey, groupServices) {
      if (groupKey != 'Other') {
        // Show group header for all services (except Other)
        serviceItems.add(_buildGroupHeader(groupKey));

        // Show individual services in group
        for (var service in groupServices) {
          serviceItems.add(
            _buildServiceItem(context, service, isIndented: true),
          );
        }
      } else {
        // Show individual services for 'Other' category
        for (var service in groupServices) {
          serviceItems.add(
            _buildServiceItem(context, service, isIndented: false),
          );
        }
      }
    });

    return Column(children: serviceItems);
  }

  Widget _buildGroupHeader(String groupName) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              StringUtils.capitalizeWords(groupName),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'Outfit',
                color: AppColors.mediumGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getServiceDisplayText(
    Map<String, dynamic> service,
    int quantity,
    String unit,
  ) {
    // Try to get service type from original appointment data
    String serviceType = '';
    if (appointmentData?['services'] != null) {
      final originalServices = appointmentData!['services'] as List<dynamic>;
      final matchingService = originalServices.firstWhere(
        (originalService) =>
            originalService['label'] == service['label'] ||
            originalService['_id'] == service['_id'] ||
            originalService['id'] == service['id'],
        orElse: () => null,
      );

      if (matchingService != null) {
        serviceType =
            matchingService['constantDetail']?['name']?.toLowerCase() ?? '';
      }
    }

    String serviceName = StringUtils.capitalizeWords(service['label'] ?? '');

    // For plant and square-feet types, don't show quantity
    if (serviceType.contains('plant') || serviceType.contains('square-feet')) {
      if (unit.isNotEmpty) {
        return '$serviceName ($unit)';
      }
      return serviceName;
    } else {
      if (quantity > 1) {
        if (unit.isNotEmpty) {
          return '$serviceName ($quantity $unit)';
        }
        return '$serviceName ($quantity)';
      } else {
        if (unit.isNotEmpty) {
          return '$serviceName ($unit)';
        }
        return serviceName;
      }
    }
  }

  Widget _buildServiceItem(
    BuildContext context,
    Map<String, dynamic> service, {
    bool isIndented = false,
  }) {
    final isEditable = isEditing && userType == 'plant_sitter';
    final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
    final unit = service['unit'] ?? '';
    final total =
        (service['total'] as num?)?.toDouble() ??
        ((service['value'] as num?)?.toDouble() ?? 0.0) * quantity;
    final serviceId = service['_id'] ?? service['id'];
    final hasPriceChanged = AppointmentOverviewHelpers.hasPriceChanged(
      service,
      negotiations,
    );
    final negotiatedPrice = AppointmentOverviewHelpers.getNegotiatedPrice(
      serviceId,
      negotiations,
    );

    return Tooltip(
      message: isEditable ? 'Tap to edit rate' : '',
      triggerMode: TooltipTriggerMode.tap,
      child: InkWell(
        onTap:
            isEditable ? () => _showEditServiceDialog(context, service) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration:
              isEditable
                  ? BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  )
                  : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (isIndented)
                      const SizedBox(width: 16), // Indent for grouped services
                    if (isEditable)
                      Icon(Icons.edit, color: AppColors.mediumGreen, size: 16),
                    if (isEditable) const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getServiceDisplayText(service, quantity, unit),
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit',
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (isEditable)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                'Tap to edit rate',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontFamily: 'Outfit',
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (hasPriceChanged && negotiatedPrice != null) ...[
                    Text(
                      "\$${total.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit',
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                        decorationColor: Colors.red,
                        decorationThickness: 2,
                      ),
                    ),
                    Text(
                      "\$${(negotiatedPrice * quantity).toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit',
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ] else
                    Text(
                      "\$${total.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit',
                        color: Colors.black87,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItems() {
    return Column(
      children: [
        _buildSummaryItem(
          'Subtotal',
          (summaries.firstWhere(
                    (s) => s['type'] == 'sub_total',
                    orElse: () => {'value': 0},
                  )['value']
                  as num)
              .toStringAsFixed(2),
          isBold: true,
          summaryType: 'sub_total',
        ),
        const SizedBox(height: 8),
        _buildSummaryItem(
          "Leaf'Em Fee",
          (summaries.firstWhere(
                    (s) => s['type'] == 'platform_fee',
                    orElse: () => {'value': 0},
                  )['value']
                  as num)
              .toStringAsFixed(2),
          summaryType: 'platform_fee',
        ),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 16),
          height: 1,
          color: Colors.grey[300],
        ),
        _buildSummaryItem(
          'Total',
          (summaries.firstWhere(
                    (s) => s['type'] == 'total',
                    orElse: () => {'value': 0},
                  )['value']
                  as num)
              .toStringAsFixed(2),
          isBold: true,
          isTotal: true,
          summaryType: 'total',
        ),
      ],
    );
  }

  Widget _buildSummaryItem(
    String title,
    String price, {
    bool isBold = false,
    bool isTotal = false,
    String? summaryType,
  }) {
    final currentValue = double.tryParse(price) ?? 0.0;
    final hasChanged =
        summaryType != null
            ? AppointmentOverviewHelpers.hasSummaryItemChanged(
              summaryType,
              currentValue,
              summaries,
              negotiations,
              0.1, // This should be passed from parent - serviceFeePercentage
            )
            : false;
    final negotiatedValue =
        summaryType != null
            ? AppointmentOverviewHelpers.getNegotiatedSummaryValue(
              summaryType,
              summaries,
              negotiations,
              0.1, // This should be passed from parent - serviceFeePercentage
            )
            : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                color:
                    summaryType == 'platform_fee'
                        ? Colors.red
                        : isTotal
                        ? AppColors.darkGreen
                        : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (hasChanged && negotiatedValue != null) ...[
                Text(
                  "\$${price}",
                  style: TextStyle(
                    fontSize: isTotal ? 14 : 12,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.red,
                    decorationThickness: 2,
                  ),
                ),
                Text(
                  "\$${negotiatedValue.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color: Colors.green,
                  ),
                ),
              ] else
                Text(
                  "\$${price}",
                  style: TextStyle(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                    fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                    color:
                        summaryType == 'platform_fee'
                            ? Colors.red
                            : isTotal
                            ? AppColors.darkGreen
                            : Colors.black87,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditServiceDialog(
    BuildContext context,
    Map<String, dynamic> service,
  ) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (BuildContext context) {
        return EditServiceDialog(
          service: service,
          appointmentData: appointmentData,
          onRateUpdate: (newRate) {
            onServiceUpdate(service, newRate);
          },
        );
      },
    );
  }
}
