import 'dart:async';
import 'package:leaf_em/services/socket_service.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';

/// Event class for appointment changes
class AppointmentChangeEvent {
  final String appointmentId;
  final String? oldStatus;
  final String? newStatus;
  final String? oldApprovalStatus;
  final String? newApprovalStatus;
  final String? plantParentId;
  final String? plantSitterId;

  AppointmentChangeEvent({
    required this.appointmentId,
    this.oldStatus,
    this.newStatus,
    this.oldApprovalStatus,
    this.newApprovalStatus,
    this.plantParentId,
    this.plantSitterId,
  });
}

/// Global service for listening to appointment-related socket events
class GlobalAppointmentListener {
  static final GlobalAppointmentListener _instance =
      GlobalAppointmentListener._internal();
  factory GlobalAppointmentListener() => _instance;
  GlobalAppointmentListener._internal();

  bool _isInitialized = false;

  // Stream controller for appointment change events
  final _appointmentChangeController =
      StreamController<AppointmentChangeEvent>.broadcast();

  /// Stream of appointment change events
  Stream<AppointmentChangeEvent> get appointmentChangeStream =>
      _appointmentChangeController.stream;

  /// Initialize the global appointment listener
  void initialize() {
    if (_isInitialized) return;

    try {
      final socket = SocketService().socket;
      if (socket != null && socket.connected) {
        // Listen for appointment changed events
        socket.on('appointment-changed', (data) {
          try {
            print('Global appointment changed event received: $data');
            _handleAppointmentChange(data);
          } catch (e) {
            print(
              'Error processing global appointment-changed socket event: $e',
            );
          }
        });

        _isInitialized = true;
        print('Global appointment listener initialized successfully');
      } else {
        print('Socket not connected, will retry in a moment');
        // Retry after a short delay
        Future.delayed(Duration(seconds: 2), () {
          initialize();
        });
      }
    } catch (e) {
      print('Error initializing global appointment listener: $e');
    }
  }

  /// Handle appointment change events
  void _handleAppointmentChange(Map<String, dynamic> data) {
    try {
      final appointmentId = data['appointmentId'] as String?;
      final oldStatus = data['oldStatus'] as String?;
      final newStatus = data['newStatus'] as String?;
      final oldApprovalStatus = data['oldApprovalStatus'] as String?;
      final newApprovalStatus = data['newApprovalStatus'] as String?;
      final plantParentId = data['plantParentId'] as String?;
      final plantSitterId = data['plantSitterId'] as String?;

      print('Processing appointment change: $oldStatus -> $newStatus');

      // Update appointment stats based on status changes
      _updateAppointmentStats(
        oldStatus: oldStatus,
        newStatus: newStatus,
        oldApprovalStatus: oldApprovalStatus,
        newApprovalStatus: newApprovalStatus,
        plantParentId: plantParentId,
        plantSitterId: plantSitterId,
      );

      // Handle real-time filtering for currently viewed appointments
      _handleRealTimeFiltering(
        appointmentId: appointmentId,
        oldStatus: oldStatus,
        newStatus: newStatus,
        oldApprovalStatus: oldApprovalStatus,
        newApprovalStatus: newApprovalStatus,
      );
    } catch (e) {
      print('Error handling appointment change: $e');
    }
  }

  /// Update appointment statistics based on status changes
  void _updateAppointmentStats({
    String? oldStatus,
    String? newStatus,
    String? oldApprovalStatus,
    String? newApprovalStatus,
    String? plantParentId,
    String? plantSitterId,
  }) {
    try {
      // Get current user to determine user type
      // Note: This would need to be passed from the context or stored globally
      // For now, we'll update both user types

      // Map status changes to stat keys
      final statusToStatKey = {
        'requested': 'requested_appointments',
        'confirmed': 'confirmed_appointments',
        'rescheduled': 'rescheduled_appointments',
        'cancelled': 'cancelled_appointments',
        'completed': 'completed_appointments',
        'pending': 'pending_appointments',
        'upcoming': 'upcoming_appointments',
        'refunded': 'refunded_appointments',
      };

      // Update stats for both user types
      for (final userType in ['plant_parent', 'plant_sitter']) {
        _updateStatsForUserType(
          userType: userType,
          oldStatus: oldStatus,
          newStatus: newStatus,
          oldApprovalStatus: oldApprovalStatus,
          newApprovalStatus: newApprovalStatus,
          statusToStatKey: statusToStatKey,
        );
      }
    } catch (e) {
      print('Error updating appointment stats: $e');
    }
  }

  /// Update stats for a specific user type
  void _updateStatsForUserType({
    required String userType,
    String? oldStatus,
    String? newStatus,
    String? oldApprovalStatus,
    String? newApprovalStatus,
    required Map<String, String> statusToStatKey,
  }) {
    try {
      // Get current stats
      final currentStats = AppointmentStatsCubit().statsFor(userType);
      final updatedStats = Map<String, dynamic>.from(currentStats);

      // Handle status changes
      if (oldStatus != null && newStatus != null && oldStatus != newStatus) {
        final oldStatKey = statusToStatKey[oldStatus];
        final newStatKey = statusToStatKey[newStatus];

        if (oldStatKey != null) {
          final oldCount = (updatedStats[oldStatKey] as int?) ?? 0;
          if (oldCount > 0) {
            updatedStats[oldStatKey] = oldCount - 1;
          }
        }

        if (newStatKey != null) {
          final newCount = (updatedStats[newStatKey] as int?) ?? 0;
          updatedStats[newStatKey] = newCount + 1;
        }
      }

      // Handle approval status changes
      if (oldApprovalStatus != null &&
          newApprovalStatus != null &&
          oldApprovalStatus != newApprovalStatus) {
        // Map approval status to stat keys
        final approvalToStatKey = {
          'pending': 'pending_appointments',
          'accepted': 'confirmed_appointments',
          'rejected': 'cancelled_appointments',
        };

        final oldApprovalStatKey = approvalToStatKey[oldApprovalStatus];
        final newApprovalStatKey = approvalToStatKey[newApprovalStatus];

        if (oldApprovalStatKey != null) {
          final oldCount = (updatedStats[oldApprovalStatKey] as int?) ?? 0;
          if (oldCount > 0) {
            updatedStats[oldApprovalStatKey] = oldCount - 1;
          }
        }

        if (newApprovalStatKey != null) {
          final newCount = (updatedStats[newApprovalStatKey] as int?) ?? 0;
          updatedStats[newApprovalStatKey] = newCount + 1;
        }
      }

      // Update the stats
      AppointmentStatsCubit().setStats(userType, updatedStats);
      print('Updated stats for $userType: $updatedStats');
    } catch (e) {
      print('Error updating stats for $userType: $e');
    }
  }

  /// Handle real-time filtering for currently viewed appointments
  void _handleRealTimeFiltering({
    String? appointmentId,
    String? oldStatus,
    String? newStatus,
    String? oldApprovalStatus,
    String? newApprovalStatus,
  }) {
    try {
      if (appointmentId != null) {
        // Create and emit the appointment change event
        final event = AppointmentChangeEvent(
          appointmentId: appointmentId,
          oldStatus: oldStatus,
          newStatus: newStatus,
          oldApprovalStatus: oldApprovalStatus,
          newApprovalStatus: newApprovalStatus,
        );

        _appointmentChangeController.add(event);
        print(
          'Real-time filtering: $appointmentId moved from $oldStatus to $newStatus',
        );
      }
    } catch (e) {
      print('Error handling real-time filtering: $e');
    }
  }

  /// Force reinitialize the listener (useful after hot reload)
  void forceReinitialize() {
    print('Force reinitializing global appointment listener');
    _isInitialized = false;
    initialize();
  }

  /// Check if the listener is initialized
  bool get isInitialized => _isInitialized;

  /// Dispose the service and clean up resources
  void dispose() {
    _appointmentChangeController.close();
    _isInitialized = false;
  }
}
