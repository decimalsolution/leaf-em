import 'package:collection/collection.dart';
import 'package:leaf_em/utils/app_config.dart';

class AppointmentOverviewHelpers {
  // Helper function to find negotiated price for a service
  static Map<String, dynamic>? findNegotiatedPrice(
    String serviceId,
    List<Map<String, dynamic>>? negotiations,
  ) {
    if (negotiations == null) return null;

    for (final negotiation in negotiations) {
      if (negotiation['id'] == serviceId) {
        return negotiation;
      }
    }
    return null;
  }

  // Helper function to get the negotiated price
  static double? getNegotiatedPrice(
    String serviceId,
    List<Map<String, dynamic>>? negotiations,
  ) {
    final negotiatedPrice = findNegotiatedPrice(serviceId, negotiations);
    return negotiatedPrice != null
        ? (negotiatedPrice['negotiate_price'] as num).toDouble()
        : null;
  }

  // Helper function to check if price has changed
  static bool hasPriceChanged(
    Map<String, dynamic> service,
    List<Map<String, dynamic>>? negotiations,
  ) {
    final negotiatedPrice = findNegotiatedPrice(
      service['_id'] ?? service['id'],
      negotiations,
    );
    if (negotiatedPrice == null) return false;

    final currentPrice = (service['value'] as num).toDouble();
    final newPrice = (negotiatedPrice['negotiate_price'] as num).toDouble();

    return currentPrice != newPrice;
  }

  // Helper function to check if summary item has changed
  static bool hasSummaryItemChanged(
    String type,
    double currentValue,
    List<Map<String, dynamic>>? localServiceSummaries,
    List<Map<String, dynamic>>? negotiations,
    double serviceFeePercentage,
  ) {
    if (negotiations == null) return false;

    // Calculate negotiated values based on service changes
    if (type == 'sub_total') {
      double negotiatedSubTotal = 0.0;
      final services = (localServiceSummaries ?? []).where(
        (s) => s['type'] == 'services',
      );

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = getNegotiatedPrice(serviceId, negotiations);
        final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
        final serviceValue = (service['value'] as num?)?.toDouble() ?? 0.0;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += serviceValue * quantity;
        }
      }

      return (negotiatedSubTotal - currentValue).abs() > 0.01;
    } else if (type == 'platform_fee') {
      // Platform fee is calculated as percentage of subtotal
      double negotiatedSubTotal = 0.0;
      final services = (localServiceSummaries ?? []).where(
        (s) => s['type'] == 'services',
      );

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = getNegotiatedPrice(serviceId, negotiations);
        final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
        final serviceValue = (service['value'] as num?)?.toDouble() ?? 0.0;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += serviceValue * quantity;
        }
      }

      final negotiatedPlatformFee = negotiatedSubTotal * serviceFeePercentage;
      return (negotiatedPlatformFee - currentValue).abs() > 0.01;
    } else if (type == 'total') {
      // Total is subtotal + platform fee
      double negotiatedSubTotal = 0.0;
      final services = (localServiceSummaries ?? []).where(
        (s) => s['type'] == 'services',
      );

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = getNegotiatedPrice(serviceId, negotiations);
        final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
        final serviceValue = (service['value'] as num?)?.toDouble() ?? 0.0;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += serviceValue * quantity;
        }
      }

      final negotiatedPlatformFee = negotiatedSubTotal * serviceFeePercentage;
      final negotiatedTotal = negotiatedSubTotal + negotiatedPlatformFee;
      return (negotiatedTotal - currentValue).abs() > 0.01;
    }

    return false;
  }

  // Helper function to get negotiated value for summary items
  static double? getNegotiatedSummaryValue(
    String type,
    List<Map<String, dynamic>>? localServiceSummaries,
    List<Map<String, dynamic>>? negotiations,
    double serviceFeePercentage,
  ) {
    if (negotiations == null) return null;

    if (type == 'sub_total') {
      double negotiatedSubTotal = 0.0;
      final services = (localServiceSummaries ?? []).where(
        (s) => s['type'] == 'services',
      );

      for (final service in services) {
        final serviceId = service['_id'] ?? service['id'];
        final negotiatedPrice = getNegotiatedPrice(serviceId, negotiations);
        final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
        final serviceValue = (service['value'] as num?)?.toDouble() ?? 0.0;

        if (negotiatedPrice != null) {
          negotiatedSubTotal += negotiatedPrice * quantity;
        } else {
          negotiatedSubTotal += serviceValue * quantity;
        }
      }

      return negotiatedSubTotal;
    } else if (type == 'platform_fee') {
      final negotiatedSubTotal = getNegotiatedSummaryValue(
        'sub_total',
        localServiceSummaries,
        negotiations,
        serviceFeePercentage,
      );
      if (negotiatedSubTotal != null) {
        return negotiatedSubTotal * serviceFeePercentage;
      }
    } else if (type == 'total') {
      final negotiatedSubTotal = getNegotiatedSummaryValue(
        'sub_total',
        localServiceSummaries,
        negotiations,
        serviceFeePercentage,
      );
      final negotiatedPlatformFee = getNegotiatedSummaryValue(
        'platform_fee',
        localServiceSummaries,
        negotiations,
        serviceFeePercentage,
      );
      if (negotiatedSubTotal != null && negotiatedPlatformFee != null) {
        return negotiatedSubTotal + negotiatedPlatformFee;
      }
    }

    return null;
  }

  // Helper function to convert services to summaries format
  static List<Map<String, dynamic>> convertServicesToSummaries(
    List<dynamic> services,
    dynamic totals,
    dynamic fees,
  ) {
    List<Map<String, dynamic>> summaries = [];

    // Add services
    for (var service in services) {
      summaries.add({
        '_id': service['id'],
        'id': service['id'],
        'type': 'services',
        'label': service['label'],
        'value': service['value'],
        'quantity': service['quantity'],
        'total': service['total'],
        'unit': service['unit'],
      });
    }

    // Add summary items
    if (totals != null) {
      summaries.add({'type': 'sub_total', 'value': totals['subTotal']});
    }
    if (fees != null) {
      summaries.add({'type': 'platform_fee', 'value': fees['platformFee']});
    }
    if (totals != null) {
      summaries.add({'type': 'total', 'value': totals['total']});
    }

    return summaries;
  }

  // Helper function to recalculate summary
  static void recalculateSummary(
    List<Map<String, dynamic>>? localServiceSummaries,
    double serviceFeePercentage,
    bool isEditing,
  ) {
    if (localServiceSummaries == null) return;

    // First, update individual service totals
    for (var service in localServiceSummaries.where(
      (s) => s['type'] == 'services',
    )) {
      final value = (service['value'] as num?)?.toDouble() ?? 0.0;
      final quantity = (service['quantity'] as num?)?.toInt() ?? 1;
      service['total'] = value * quantity;
    }

    // Then calculate overall totals
    double subtotal = localServiceSummaries
        .where((s) => s['type'] == 'services')
        .fold(0.0, (sum, s) {
          final value = (s['value'] as num?)?.toDouble() ?? 0.0;
          final quantity = (s['quantity'] as num?)?.toInt() ?? 1;
          return sum + (value * quantity);
        });
    double platformFee = subtotal * serviceFeePercentage;
    // Make platform fee negative when editing
    if (isEditing) {
      platformFee = -platformFee;
    }
    double total = subtotal + platformFee;

    void upsert(String type, double value) {
      final idx = localServiceSummaries.indexWhere((s) => s['type'] == type);
      if (idx >= 0) {
        localServiceSummaries[idx]['value'] = value;
      } else {
        localServiceSummaries.add({'type': type, 'value': value});
      }
    }

    upsert('sub_total', subtotal);
    upsert('platform_fee', platformFee);
    upsert('total', total);
  }

  // Helper function to get service display text
  static String getServiceDisplayText(Map<String, dynamic> service) {
    String serviceType =
        service['constantDetail']?['name']?.toLowerCase() ?? '';
    String serviceName = service['label'] ?? '';
    String? unit = service['unit'];

    // For plant and square-feet types, don't show quantity
    if (serviceType.contains('plant') || serviceType.contains('square-feet')) {
      if (unit != null && unit.isNotEmpty) {
        return '$serviceName ($unit)';
      }
      return serviceName;
    } else {
      int quantity = service['quantity'] ?? 0;
      if (unit != null && unit.isNotEmpty) {
        return '$serviceName (Qty: $quantity $unit)';
      }
      return '$serviceName (Qty: $quantity)';
    }
  }

  // Helper function to check if equipment should be shown
  static bool shouldShowEquipment(Map<String, dynamic>? appointmentData) {
    final equipments = appointmentData?['equipments'] ?? [];
    final customEquipments =
        (appointmentData?['customChemicalEquipment'] ??
                appointmentData?['appointmentSlot']?['customChemicalEquipment'] ??
                [])
            as List<dynamic>;
    return equipments.isNotEmpty || customEquipments.isNotEmpty;
  }

  // Helper function to determine if user can edit
  static bool canEditAppointment(
    Map<String, dynamic>? appointmentData,
    String userType,
  ) {
    return appointmentData?['summary'] != null &&
        appointmentData?['summary']['status'] == 'requested' &&
        appointmentData?['summary']['approvalStatus'] == 'pending' &&
        userType == 'plant_sitter';
  }

  // Helper function to determine if showing recurring options
  static bool shouldShowRecurringOptions(
    Map<String, dynamic>? appointmentData,
  ) {
    final isRecurring = appointmentData?['isRecurring'] == true;
    final status = appointmentData?['summary']['status'] ?? 'unknown';
    final approvalStatus =
        appointmentData?['summary']['approvalStatus'] ?? 'unknown';
    return isRecurring && status == 'requested' && approvalStatus == 'pending';
  }

  // Helper function to check if user is negotiating
  static bool isNegotiating(
    Map<String, dynamic>? appointmentData,
    String userType,
    bool saveChanges,
  ) {
    return saveChanges &&
        appointmentData?['summary']['status'] == 'requested' &&
        userType == 'plant_sitter';
  }

  // Helper function to check if this is a negotiation acceptance
  static bool isNegotiation(
    Map<String, dynamic>? appointmentData,
    String userType,
  ) {
    return userType == 'plant_parent' &&
        appointmentData?['summary']['status'] == 'negotiated';
  }

  // Helper function to convert summaries for API calls (plant parent perspective)
  static List<Map<String, dynamic>> convertSummariesForApiCall(
    List<Map<String, dynamic>> displaySummaries,
    double plantParentFeePercentage,
  ) {
    final apiSummaries = <Map<String, dynamic>>[];

    // Copy all service items as-is
    for (final summary in displaySummaries) {
      if (summary['type'] == 'services') {
        apiSummaries.add(Map<String, dynamic>.from(summary));
      }
    }

    // Recalculate totals using plant parent fee percentage (positive)
    double subtotal = apiSummaries.where((s) => s['type'] == 'services').fold(
      0.0,
      (sum, s) {
        final value = (s['value'] as num?)?.toDouble() ?? 0.0;
        final quantity = (s['quantity'] as num?)?.toInt() ?? 1;
        return sum + (value * quantity);
      },
    );

    // Platform fee should be positive and use plant parent percentage
    double platformFee = subtotal * plantParentFeePercentage;
    double total = subtotal + platformFee;

    // Add corrected summary items
    apiSummaries.add({'type': 'sub_total', 'value': subtotal});
    apiSummaries.add({'type': 'platform_fee', 'value': platformFee});
    apiSummaries.add({'type': 'total', 'value': total});

    return apiSummaries;
  }
}
