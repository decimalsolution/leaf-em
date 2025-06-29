import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class DisputeUtils {
  // Helper method to handle API field mapping
  static String getDisputeField(
    Map<String, dynamic> dispute,
    String field, [
    String defaultValue = '',
  ]) {
    // Map fields based on actual API response structure
    switch (field) {
      case 'disputeId':
        final id = dispute['id']?.toString();
        if (id != null && id.length > 6) {
          return '#${id.substring(id.length - 6)}';
        }
        return id != null ? '#$id' : defaultValue;
      case 'appointmentNo':
        // Get appointment ID from nested appointment object
        final appointment = dispute['appointment'];
        if (appointment is Map) {
          final appointmentId = appointment['id']?.toString();
          if (appointmentId != null && appointmentId.length > 6) {
            return '#${appointmentId.substring(appointmentId.length - 6)}';
          }
          return appointmentId != null ? '#$appointmentId' : '#N/A';
        }
        return defaultValue;
      case 'title':
        return dispute['title']?.toString() ?? defaultValue;
      case 'reason':
        return dispute['description']?.toString() ?? defaultValue;
      case 'status':
        return dispute['status']?.toString() ?? defaultValue;
      case 'submittedDate':
        final createdAt = dispute['createdAt']?.toString();
        if (createdAt != null) {
          try {
            final dateTime = DateTime.parse(createdAt);
            return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
          } catch (e) {
            return createdAt;
          }
        }
        return defaultValue;
      case 'sitterName':
        // Get sitter name from 'against' field (person the dispute is against)
        final against = dispute['against'];
        if (against is Map) {
          return against['fullName']?.toString() ??
              '${against['firstName'] ?? ''} ${against['lastName'] ?? ''}'
                  .trim() ??
              '${against['first_name'] ?? ''} ${against['last_name'] ?? ''}'
                  .trim();
        }
        return defaultValue;

      case 'against':
        final against = dispute['against'];
        if (against is Map) {
          return against['fullName']?.toString() ??
              '${against['firstName'] ?? ''} ${against['lastName'] ?? ''}'
                  .trim() ??
              '${against['first_name'] ?? ''} ${against['last_name'] ?? ''}'
                  .trim();
        }
        return defaultValue;
      case 'parentName':
        // Get parent name from 'raisedBy' field (person who raised the dispute)
        final raisedBy = dispute['raisedBy'];
        if (raisedBy is Map) {
          return raisedBy['fullName']?.toString() ??
              '${raisedBy['firstName'] ?? ''} ${raisedBy['lastName'] ?? ''}'
                  .trim() ??
              '${raisedBy['first_name'] ?? ''} ${raisedBy['last_name'] ?? ''}'
                  .trim();
        }
        return defaultValue;
      case 'raisedBy':
        final raisedBy = dispute['raisedBy'];
        if (raisedBy is Map) {
          return raisedBy['fullName']?.toString() ??
              '${raisedBy['firstName'] ?? ''} ${raisedBy['lastName'] ?? ''}'
                  .trim() ??
              '${raisedBy['first_name'] ?? ''} ${raisedBy['last_name'] ?? ''}'
                  .trim();
        }
        return defaultValue;
      case 'response':
        // This would be a separate field if available
        return dispute['response']?.toString() ?? '';
      case 'resolutionNote':
        return dispute['resolutionNote']?.toString() ??
            dispute['resolution']?.toString() ??
            '';
      case 'category':
        return dispute['category']?.toString() ?? defaultValue;
      case 'priority':
        return dispute['priority']?.toString() ?? defaultValue;
      default:
        return dispute[field]?.toString() ?? defaultValue;
    }
  }

  static int getImagesCount(Map<String, dynamic> dispute) {
    final images = dispute['images'] ?? [];
    if (images is List) return images.length;
    if (images is int) return images;
    return 0;
  }

  // Determine if the current user is the one who raised the dispute or if it's against them
  static bool isDisputeRaisedByCurrentUser(
    Map<String, dynamic> dispute,
    String userType,
  ) {
    // For now, we'll determine this based on userType
    // If userType is sitter, they are likely viewing disputes against them
    // If userType is parent, they are likely viewing disputes they raised
    final bool isSitter = userType.toLowerCase().contains('sitter');

    // You might need to compare with actual user ID from auth service
    // For now, using the userType as an indicator
    return !isSitter; // Parents typically raise disputes, sitters have disputes against them
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.coral;
      case 'resolved':
        return AppColors.darkGreen;
      case 'rejected':
        return AppColors.primaryButton;
      default:
        return Colors.grey;
    }
  }

  static String getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'PENDING';
      case 'resolved':
        return 'RESOLVED';
      case 'rejected':
        return 'REJECTED';
      default:
        return 'UNKNOWN';
    }
  }
}
