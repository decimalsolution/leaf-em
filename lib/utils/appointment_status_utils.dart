import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import '../widgets/appointment_list_models.dart';

class AppointmentStatusUtils {
  static Map<String, dynamic> calculateStatus({
    required Map<String, dynamic> appointment,
    required String userType,
    AppointmentTabConfig? tabConfig,
  }) {
    String statusText = '';
    Color? statusColor;
    Color? statusBackgroundColor;
    Color? statusBorderColor;
    bool isPrimaryButtonEnabled = tabConfig?.isPrimaryButtonEnabled ?? true;
    String primaryButtonText = tabConfig?.primaryButtonText ?? 'Review & Tip';
    bool overridePrimaryButtonText = false;
    final slot = appointment['appointment_slots'] ?? {};
    final approvalStatus = slot['approval_status'] ?? '';
    final slotStatus = slot['status'] ?? '';
    final hasReviewed = appointment['has_reviewed'] ?? false;
    final hasTipped = appointment['has_tipped'] ?? false;

    if (slotStatus == 'requested' && approvalStatus == 'pending') {
      statusText = 'Pending';
      statusColor = AppColors.yellow;
      statusBackgroundColor = AppColors.yellow.withOpacity(0.1);
      statusBorderColor = AppColors.yellow.withOpacity(0.3);
      isPrimaryButtonEnabled = userType == 'plant_sitter';
    } else if (slotStatus == 'requested' && approvalStatus == 'accepted') {
      statusText = 'Payment Due';
      statusColor = AppColors.yellow;
      statusBackgroundColor = AppColors.yellow.withOpacity(0.1);
      statusBorderColor = AppColors.yellow.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'negotiated') {
      statusText = 'Negotiated';
      statusColor = Colors.blue[700];
      statusBackgroundColor = Colors.blue[200];
      statusBorderColor = Colors.blue[300];
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'confirmed') {
      statusText = 'Confirmed';
      statusColor = AppColors.lightGreen;
      statusBackgroundColor = AppColors.lightGreen.withOpacity(0.15);
      statusBorderColor = AppColors.lightGreen.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'rejected') {
      statusText = 'Rejected';
      statusColor = AppColors.coral;
      statusBackgroundColor = AppColors.coral.withOpacity(0.1);
      statusBorderColor = AppColors.coral.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'refunded') {
      statusText = 'Refunded';
      statusColor = AppColors.yellow;
      statusBackgroundColor = AppColors.yellow.withOpacity(0.1);
      statusBorderColor = AppColors.yellow.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'completed') {
      statusText = 'Completed';
      statusColor = AppColors.lightGreen;
      statusBackgroundColor = AppColors.lightGreen.withOpacity(0.15);
      statusBorderColor = AppColors.lightGreen.withOpacity(0.3);
      isPrimaryButtonEnabled = !(hasReviewed && hasTipped);
      primaryButtonText = 'Review & Tip';
      if (hasReviewed && hasTipped) {
        primaryButtonText = 'Reviewed & Tipped';
        isPrimaryButtonEnabled = false;
        overridePrimaryButtonText = true;
      } else if (hasReviewed && !hasTipped) {
        primaryButtonText = 'Add Tip';
        isPrimaryButtonEnabled = true;
        overridePrimaryButtonText = true;
      }
    } else if (slotStatus == 'cancelled') {
      statusText = 'Cancelled';
      statusColor = AppColors.coral;
      statusBackgroundColor = AppColors.coral.withOpacity(0.1);
      statusBorderColor = AppColors.coral.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'rescheduled') {
      statusText = 'Rescheduled';
      statusColor = AppColors.coral;
      statusBackgroundColor = AppColors.coral.withOpacity(0.1);
      statusBorderColor = AppColors.coral.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'missed') {
      statusText = 'Missed';
      statusColor = AppColors.coral;
      statusBackgroundColor = AppColors.coral.withOpacity(0.1);
      statusBorderColor = AppColors.coral.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    } else if (slotStatus == 'current') {
      statusText = 'In Progress';
      statusColor = AppColors.teal;
      statusBackgroundColor = AppColors.teal.withOpacity(0.1);
      statusBorderColor = AppColors.teal.withOpacity(0.3);
      isPrimaryButtonEnabled = true;
    }

    return {
      'statusText': statusText,
      'statusColor': statusColor,
      'statusBackgroundColor': statusBackgroundColor,
      'statusBorderColor': statusBorderColor,
      'isPrimaryButtonEnabled': isPrimaryButtonEnabled,
      'primaryButtonText': primaryButtonText,
      'overridePrimaryButtonText': overridePrimaryButtonText,
    };
  }
}
