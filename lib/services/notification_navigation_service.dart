import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/confirmed-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/in-progess.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/completed-appointmnet.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/missed-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/refunded-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rejected-appointmnets.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rescheduled-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/parent-pages/payment/view-payments.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/screens/dispute-details.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-completed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-missed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-refunded.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-rejected.dart';
// Import appointment screens
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-cofirmed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-inprogress.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-requested.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-rescheduled.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/upcoming-appointment.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';

class NotificationNavigationService {
  NotificationNavigationService._();

  /// Handle notification navigation based on type and data
  static Future<void> handleNotificationNavigation(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    try {
      // Check for new path-based navigation
      final String? notificationPath = data['notification_path'];

      print("notificationPath: $notificationPath");

      if (notificationPath != null && notificationPath.isNotEmpty) {
        debugPrint('Handling path-based navigation: $notificationPath');
        await _handlePathBasedNavigation(context, notificationPath, data);
        return;
      }

      // Fallback to legacy navigation for backward compatibility
      final String? navigateTo = data['navigateTo'];
      final String? appointmentId = data['appointmentId'];
      final String? disputeId = data['disputeId'];

      final userState = context.read<UserBloc>().state;
      final isSitter =
          userState is UserLoaded && userState.user.role == 'plant_sitter';
      final userId = userState is UserLoaded ? userState.user.id : '';

      debugPrint(
        'Handling legacy notification navigation: type=$navigateTo, appointmentId=$appointmentId, disputeId=$disputeId, isSitter=$isSitter',
      );

      switch (navigateTo) {
        case 'appointment-details':
          await _navigateToAppointmentDetails(context, appointmentId);
          break;

        case 'dispute-details':
          await _navigateToDisputeDetails(context, disputeId, isSitter, userId);
          break;

        case 'transaction-details':
          await _navigateToTransactionDetails(context);
          break;

        case 'chat-details':
          await _navigateToChatDetails(context, data);
          break;

        default:
          debugPrint(
            'Unknown navigation type: $navigateTo, falling back to MainScreen',
          );
          _navigateToMainScreen(context);
      }
    } catch (e) {
      debugPrint('Error handling notification navigation: $e');
      if (context.mounted) {
        _navigateToMainScreen(context);
      }
    }
  }

  /// Handle path-based navigation by breaking down the path into navigation steps
  static Future<void> _handlePathBasedNavigation(
    BuildContext context,
    String notificationPath,
    Map<String, dynamic> data,
  ) async {
    try {
      // Clean and split the path
      final pathSegments =
          notificationPath
              .split('/')
              .where((segment) => segment.isNotEmpty)
              .toList();

      if (pathSegments.isEmpty) {
        debugPrint('Empty path segments, falling back to MainScreen');
        _navigateToMainScreen(context);
        return;
      }

      debugPrint('Path segments: $pathSegments');

      // Get user state for role-based navigation
      final userState = context.read<UserBloc>().state;
      final isSitter =
          userState is UserLoaded && userState.user.role == 'plant_sitter';
      final userId = userState is UserLoaded ? userState.user.id : '';

      // Start navigation from the beginning
      await _navigateToPath(context, pathSegments, data, isSitter, userId);
    } catch (e) {
      debugPrint('Error in path-based navigation: $e');
      _navigateToMainScreen(context);
    }
  }

  /// Navigate through the path segments step by step
  static Future<void> _navigateToPath(
    BuildContext context,
    List<String> pathSegments,
    Map<String, dynamic> data,
    bool isSitter,
    String userId,
  ) async {
    try {
      // Always start by resetting to MainScreen with appropriate tab
      int initialIndex = _getMainScreenIndex(pathSegments.first, isSitter);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => MainScreen(initialIndex: initialIndex),
        ),
        (route) => false,
      );

      // Small delay to ensure MainScreen is rendered
      await Future.delayed(Duration(milliseconds: 150));

      // Navigate through the remaining path segments
      for (int i = 1; i < pathSegments.length; i++) {
        final segment = pathSegments[i];
        final isLastSegment = i == pathSegments.length - 1;

        await _navigateToSegment(
          context,
          segment,
          pathSegments.sublist(0, i + 1),
          data,
          isSitter,
          userId,
          isLastSegment,
        );

        // Small delay between navigation steps
        if (!isLastSegment) {
          await Future.delayed(Duration(milliseconds: 100));
        }
      }
    } catch (e) {
      debugPrint('Error navigating through path: $e');
      _navigateToMainScreen(context);
    }
  }

  /// Get the appropriate MainScreen tab index based on the first path segment
  static int _getMainScreenIndex(String firstSegment, bool isSitter) {
    switch (firstSegment) {
      case 'home':
        return 0;
      case 'appointments':
        return 1;
      case 'plants':
        return 2; // Only for parents
      case 'wallet':
        return isSitter ? 2 : 0; // For sitters, wallet is at index 2
      case 'chats':
        return 3;
      case 'profile':
        return isSitter ? 4 : 4;
      default:
        return 0;
    }
  }

  /// Navigate to a specific segment in the path
  static Future<void> _navigateToSegment(
    BuildContext context,
    String segment,
    List<String> currentPath,
    Map<String, dynamic> data,
    bool isSitter,
    String userId,
    bool isLastSegment,
  ) async {
    try {
      debugPrint('Navigating to segment: $segment, currentPath: $currentPath');

      Widget? targetScreen = await _getScreenForSegment(
        segment,
        currentPath,
        data,
        isSitter,
        userId,
      );

      if (targetScreen != null) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => targetScreen));
        debugPrint('Successfully navigated to segment: $segment');
      } else {
        debugPrint('No screen found for segment: $segment');
      }
    } catch (e) {
      debugPrint('Error navigating to segment $segment: $e');
    }
  }

  /// Get the appropriate screen widget for a path segment
  static Future<Widget?> _getScreenForSegment(
    String segment,
    List<String> currentPath,
    Map<String, dynamic> data,
    bool isSitter,
    String userId,
  ) async {
    try {
      // Handle appointment-related paths
      if (currentPath.contains('appointments')) {
        return _getAppointmentScreen(segment, currentPath, data, isSitter);
      }

      // Handle chat-related paths
      if (currentPath.contains('chats') || segment == 'chat-details') {
        return _getChatScreen(segment, data);
      }

      // Handle dispute-related paths
      if (segment == 'dispute-details') {
        return _getDisputeScreen(data, isSitter, userId);
      }

      // Handle payment/transaction paths
      if (segment == 'transaction-details' || segment == 'payments') {
        return ViewPayments();
      }

      // Handle profile-related paths
      if (currentPath.contains('profile')) {
        return _getProfileScreen(segment, isSitter);
      }

      return null;
    } catch (e) {
      debugPrint('Error getting screen for segment $segment: $e');
      return null;
    }
  }

  /// Get appointment-related screens
  static Widget? _getAppointmentScreen(
    String segment,
    List<String> currentPath,
    Map<String, dynamic> data,
    bool isSitter,
  ) {
    final String userType = isSitter ? 'plant_sitter' : 'plant_parent';

    switch (segment) {
      // Appointment list screens
      case 'pending-appointments':
        return PendingAppointments(userType: userType);

      case 'requested-appointments':
        if (isSitter) {
          return SitterRequestedAppointment();
        } else {
          return RequestedAppointment();
        }

      case 'confirmed-appointments':
        if (isSitter) {
          return SitterConfirmedAppointment();
        } else {
          return ConfirmedAppointments();
        }

      case 'in-progress-appointments':
        if (isSitter) {
          return SitterInProgress();
        } else {
          return InProgress();
        }

      case 'upcoming-appointments':
        return UpcomingAppointment(); // Sitter only

      case 'completed-appointments':
        if (isSitter) {
          return SitterCompletedAppointment();
        } else {
          return CompletedAppointmnet();
        }

      case 'cancelled-appointments':
        if (isSitter) {
          return SitterRejectedAppointment();
        } else {
          return CancelledAppointment();
        }

      case 'missed-appointments':
        if (isSitter) {
          return SitterMissedAppointment();
        } else {
          return MissedAppointment();
        }

      case 'rejected-appointments':
        if (isSitter) {
          return SitterRejectedAppointment();
        } else {
          return RejectedAppointmnet();
        }

      case 'rescheduled-appointments':
        if (isSitter) {
          return SitterRescheduledAppointments();
        } else {
          return RescheduledAppointments();
        }

      case 'refunded-appointments':
        if (isSitter) {
          return SitterRefundedAppointment();
        } else {
          return RefundedAppointments();
        }

      // Appointment detail screens
      case 'appointment-details':
        final appointmentId = data['appointmentId'];
        if (appointmentId != null) {
          return AppointmentOverview(appointmentId: appointmentId);
        }
        break;

      case 'payment-overview':
        final appointmentId = data['appointmentId'];
        if (appointmentId != null) {
          return PaymentOverviewScreen(appointmentId: appointmentId);
        }
        break;

      default:
        break;
    }

    return null;
  }

  /// Get chat-related screens
  static Widget? _getChatScreen(String segment, Map<String, dynamic> data) {
    if (segment == 'chat-details') {
      final receiverFirstName = data['senderFirstName'] ?? '';
      final receiverLastName = data['senderLastName'] ?? '';
      final receiverId = data['senderId'] ?? '';
      final appointmentId = data['appointmentId'];
      final appointmentSlotId = data['appointmentSlotId'];

      if (receiverId.isNotEmpty) {
        return ChatScreen(
          receiverFirstName: receiverFirstName,
          receiverLastName: receiverLastName,
          receiverId: receiverId,
          appointmentId: appointmentId,
          appointmentSlotId: appointmentSlotId,
        );
      }
    }
    return null;
  }

  /// Get dispute-related screens
  static Widget? _getDisputeScreen(
    Map<String, dynamic> data,
    bool isSitter,
    String userId,
  ) {
    final disputeId = data['disputeId'];
    if (disputeId != null) {
      return DisputeDetails(
        disputeId: disputeId,
        userType: isSitter ? 'plant_sitter' : 'plant_parent',
        userId: userId,
      );
    }
    return null;
  }

  /// Get profile-related screens (placeholder for future use)
  static Widget? _getProfileScreen(String segment, bool isSitter) {
    // Add profile screen mappings as needed
    switch (segment) {
      // Add cases for profile screens
      default:
        return null;
    }
  }

  /// Legacy navigation methods for backward compatibility
  static Future<void> _navigateToAppointmentDetails(
    BuildContext context,
    String? appointmentId,
  ) async {
    try {
      if (appointmentId == null) {
        debugPrint('No appointment ID provided in notification data');
        _navigateToMainScreen(context);
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const MainScreen(initialIndex: 0),
        ),
        (route) => false,
      );
      await Future.delayed(Duration(milliseconds: 100));

      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (context) => AppointmentOverview(appointmentId: appointmentId),
        ),
      );
    } catch (e) {
      debugPrint('Error navigating to appointment details: $e');
      _navigateToMainScreen(context);
    }
  }

  static Future<void> _navigateToDisputeDetails(
    BuildContext context,
    String? disputeId,
    bool isSitter,
    String userId,
  ) async {
    try {
      if (disputeId == null) {
        debugPrint('No dispute ID provided in notification data');
        _navigateToMainScreen(context);
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const MainScreen(initialIndex: 0),
        ),
        (route) => false,
      );
      await Future.delayed(Duration(milliseconds: 100));
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (context) => DisputeDetails(
                disputeId: disputeId,
                userType: isSitter ? 'plant_sitter' : 'plant_parent',
                userId: userId,
              ),
        ),
      );
      debugPrint(
        'Navigated to DisputeDetails: disputeId=$disputeId, userType=${isSitter ? 'plant_sitter' : 'plant_parent'}',
      );
    } catch (e) {
      debugPrint('Error navigating to dispute details: $e');
      _navigateToMainScreen(context);
    }
  }

  static Future<void> _navigateToTransactionDetails(
    BuildContext context,
  ) async {
    try {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const MainScreen(initialIndex: 0),
        ),
        (route) => false,
      );
      await Future.delayed(Duration(milliseconds: 100));
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => ViewPayments()));
      debugPrint('Navigated to ViewPayments');
    } catch (e) {
      debugPrint('Error navigating to transaction details: $e');
      _navigateToMainScreen(context);
    }
  }

  static Future<void> _navigateToChatDetails(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    try {
      final receiverFirstName = data['senderFirstName'] ?? '';
      final receiverLastName = data['senderLastName'] ?? '';
      final receiverId = data['senderId'] ?? '';
      final appointmentId = data['appointmentId'];
      final appointmentSlotId = data['appointmentSlotId'];

      if (receiverId.isEmpty) {
        debugPrint('No receiver ID provided in notification data');
        _navigateToMainScreen(context);
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const MainScreen(initialIndex: 0),
        ),
        (route) => false,
      );
      await Future.delayed(Duration(milliseconds: 100));
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (context) => ChatScreen(
                receiverFirstName: receiverFirstName,
                receiverLastName: receiverLastName,
                receiverId: receiverId,
                appointmentId: appointmentId,
                appointmentSlotId: appointmentSlotId,
              ),
        ),
      );
      debugPrint(
        'Navigated to ChatScreen: receiverId=$receiverId, appointmentId=$appointmentId',
      );
    } catch (e) {
      debugPrint('Error navigating to chat screen: $e');
      _navigateToMainScreen(context);
    }
  }

  /// Helper method to navigate to the main screen as a fallback
  static void _navigateToMainScreen(BuildContext context) {
    try {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const MainScreen(initialIndex: 0),
        ),
        (route) => false,
      );
      debugPrint('Navigated to MainScreen as fallback');
    } catch (e) {
      debugPrint('Error navigating to main screen: $e');
    }
  }

  /// Extract navigation data from notification data for easier handling
  static Map<String, dynamic> extractNavigationData(Map<String, dynamic> data) {
    return {
      'appointmentId': data['appointmentId'] ?? data['appointment_id'],
      'disputeId': data['disputeId'] ?? data['dispute_id'],
      'appointmentSlotId':
          data['appointmentSlotId'] ?? data['appointment_slot_id'],
      'senderId': data['senderId'] ?? data['sender_id'],
      'senderFirstName': data['senderFirstName'] ?? data['sender_first_name'],
      'senderLastName': data['senderLastName'] ?? data['sender_last_name'],
      'navigateTo': data['navigateTo'] ?? data['navigate_to'],
      'notification_path': data['notification_path'],
      'type': data['type'],
      'typeId': data['typeId'] ?? data['type_id'],
    };
  }
}
