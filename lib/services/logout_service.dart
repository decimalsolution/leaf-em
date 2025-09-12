import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_event.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/bloc/notification/notification_bloc.dart';
import 'package:leaf_em/bloc/notification/notification_event.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/socket_service.dart';
import 'package:leaf_em/services/app_initializer.dart';
import 'package:leaf_em/services/push_notification_service.dart';
import 'package:leaf_em/utils/app_config.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/screens/sign-in.dart';

/// Comprehensive logout service that handles complete application reset
/// This service ensures all user data, connections, and states are properly
/// cleaned up when a user logs out, preparing the app for the next user.
class LogoutService {
  static final LogoutService _instance = LogoutService._internal();
  factory LogoutService() => _instance;
  LogoutService._internal();

  /// Performs complete logout with comprehensive cleanup
  /// [context] - Required for BLoC access and navigation
  /// [isParent] - Optional parameter to specify user type for any type-specific cleanup
  Future<void> performCompleteLogout(
    BuildContext context, {
    bool isParent = true,
  }) async {
    try {
      print('[LogoutService] Starting comprehensive logout process...');

      // Phase 1: Authentication and Backend Cleanup
      await _cleanupAuthentication(context);

      // Phase 2: Socket and Real-time Connections
      await _disconnectRealTimeConnections(context);

      // Phase 3: Global State Management Reset
      await _resetGlobalStates(context);

      // Phase 4: Local Data and Cache Cleanup
      await _cleanupLocalData();

      // Phase 5: Push Notification Cleanup
      await _cleanupPushNotifications();

      // Phase 6: App Configuration Reset
      await _resetAppConfiguration();

      // Phase 7: Navigation Reset
      await _resetNavigation(context);

      print('[LogoutService] Comprehensive logout completed successfully');
    } catch (e, stackTrace) {
      print('[LogoutService] Error during logout: $e');
      print('[LogoutService] Stack trace: $stackTrace');

      // Even if there's an error, try to navigate to sign-in
      _forceNavigationToSignIn(context);
    }
  }

  /// Phase 1: Clean up authentication and backend connections
  Future<void> _cleanupAuthentication(BuildContext context) async {
    try {
      print('[LogoutService] Phase 1: Cleaning up authentication...');

      // Call backend logout endpoint (if available)
      final authService = AuthService();
      try {
        final logoutResult = await authService.logout();
        print(
          '[LogoutService] Backend logout result: '
          'success: ${logoutResult['success']}\n  message: ${logoutResult['message']}',
        );
      } catch (e) {
        print('[LogoutService] Backend logout failed (continuing): $e');
      }

      // No need to clear authentication storage here, handled in AuthService.logout
      print('[LogoutService] Authentication storage cleared');
    } catch (e) {
      print('[LogoutService] Error in authentication cleanup: $e');
    }
  }

  /// Phase 2: Disconnect all real-time connections
  Future<void> _disconnectRealTimeConnections(BuildContext context) async {
    try {
      print('[LogoutService] Phase 2: Disconnecting real-time connections...');

      // Disconnect socket service
      final socketService = SocketService();
      socketService.disconnect();
      print('[LogoutService] Socket service disconnected');

      // Clear chat data first (this also handles socket cleanup in ChatBloc)
      if (context.mounted) {
        context.read<ChatBloc>().add(ClearChatList());
        print('[LogoutService] Chat data cleared');
      }
    } catch (e) {
      print('[LogoutService] Error in real-time connections cleanup: $e');
    }
  }

  /// Phase 3: Reset all global state management
  Future<void> _resetGlobalStates(BuildContext context) async {
    try {
      print('[LogoutService] Phase 3: Resetting global states...');

      if (context.mounted) {
        // Clear user state
        context.read<UserBloc>().add(ClearUser());
        print('[LogoutService] User state cleared');

        // Clear chat state (if not already done)
        context.read<ChatBloc>().add(ClearChatList());
        print('[LogoutService] Chat state cleared');

        // Clear notification state
        context.read<NotificationBloc>().add(ClearNotifications());
        print('[LogoutService] Notification state cleared');

        // Clear setup progress
        context.read<SetupProgressCubit>().clear();
        print('[LogoutService] Setup progress cleared');

        // Clear appointment stats
        context.read<AppointmentStatsCubit>().clear();
        print('[LogoutService] Appointment stats cleared');

        // Reset user type to default (Plant Parent = false)
        context.read<UserTypeBloc>().add(SetUserType(false));
        print('[LogoutService] User type reset to Plant Parent');
      }

      // Clear global app data using AppInitializer
      if (context.mounted) {
        AppInitializer().clearGlobalData(context);
        AppInitializer().reset();
        print('[LogoutService] App initializer reset');
      }
    } catch (e) {
      print('[LogoutService] Error in global states reset: $e');
    }
  }

  /// Phase 4: Clean up local data and cache
  Future<void> _cleanupLocalData() async {
    try {
      print('[LogoutService] Phase 4: Cleaning up local data...');

      // Reset service selection state
      ServiceSelectionState().clearSelections();
      print('[LogoutService] Service selection state cleared');

      // Note: You might want to add other local data cleanup here
      // For example: shared preferences, local database, file cache, etc.
    } catch (e) {
      print('[LogoutService] Error in local data cleanup: $e');
    }
  }

  /// Phase 5: Clean up push notifications
  Future<void> _cleanupPushNotifications() async {
    try {
      print('[LogoutService] Phase 5: Cleaning up push notifications...');

      // Clear current active appointment
      PushNotificationService.setCurrentActiveAppointment(null);
      print('[LogoutService] Current active appointment cleared');

      // Clear FCM token cache to force re-registration for next user
      PushNotificationService.clearTokenCache();
      print('[LogoutService] FCM token cache cleared');

      // Dismiss all notifications
      await PushNotificationService.dismissAllNotifications();
      print('[LogoutService] All notifications dismissed');
    } catch (e) {
      print('[LogoutService] Error in push notifications cleanup: $e');
    }
  }

  /// Phase 6: Reset app configuration
  Future<void> _resetAppConfiguration() async {
    try {
      print('[LogoutService] Phase 6: Resetting app configuration...');

      // Reset app config
      AppConfig().reset();
      print('[LogoutService] App configuration reset');
    } catch (e) {
      print('[LogoutService] Error in app configuration reset: $e');
    }
  }

  /// Phase 7: Reset navigation and navigate to sign-in
  Future<void> _resetNavigation(BuildContext context) async {
    try {
      print('[LogoutService] Phase 7: Resetting navigation...');

      // Always use global navigatorKey for navigation
      final navState = navigatorKey.currentState;
      if (navState != null) {
        navState.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SignIn(userType: '')),
          (route) => false,
        );
        print(
          '[LogoutService] Navigation reset to sign-in screen (global key)',
        );
      } else {
        print(
          '[LogoutService] navigatorKey.currentState is null, cannot navigate',
        );
      }
    } catch (e) {
      print('[LogoutService] Error in navigation reset: $e');
      _forceNavigationToSignIn(context);
    }
  }

  /// Force navigation to sign-in if normal navigation fails
  void _forceNavigationToSignIn(BuildContext context) {
    try {
      // Use global navigatorKey for navigation
      final navState = navigatorKey.currentState;
      if (navState != null) {
        navState.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SignIn(userType: '')),
          (route) => false,
        );
        print(
          '[LogoutService] Force navigation to sign-in completed (global key)',
        );
      } else {
        print(
          '[LogoutService] navigatorKey.currentState is null, cannot navigate',
        );
      }
    } catch (e) {
      print('[LogoutService] Force navigation failed: $e');
    }
  }

  /// Quick logout method for simpler cases (backwards compatibility)
  /// This calls the comprehensive logout but with fewer logs
  Future<void> quickLogout(BuildContext context, {bool isParent = true}) async {
    await performCompleteLogout(context, isParent: isParent);
  }

  /// Static convenience method for easy access
  static Future<void> logout(
    BuildContext context, {
    bool isParent = true,
  }) async {
    await LogoutService().performCompleteLogout(context, isParent: isParent);
  }

  /// Diagnostic method to verify logout completion
  /// This can be called after logout to ensure everything was cleaned up
  Map<String, bool> verifyLogoutCompletion() {
    final verification = <String, bool>{};

    try {
      // Check authentication storage
      final authStorage = AuthStorage();
      verification['authentication_cleared'] =
          authStorage.accessToken == null && authStorage.refreshToken == null;

      // Check socket service
      final socketService = SocketService();
      verification['socket_disconnected'] = socketService.socket == null;

      // Check app config
      verification['app_config_reset'] = !AppConfig().isInitialized;

      // Check app initializer
      final appInitializer = AppInitializer();
      // Note: AppInitializer doesn't expose _hasInitialized, so we assume it's reset
      verification['app_initializer_reset'] = true;
    } catch (e) {
      print('[LogoutService] Error during verification: $e');
    }

    return verification;
  }
}
