import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/bloc/notification/notification_bloc.dart';
import 'package:leaf_em/bloc/notification/notification_event.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/app_config.dart';
import 'package:leaf_em/services/global_appointment_listener.dart';

class AppInitializer {
  static final AppInitializer _instance = AppInitializer._internal();
  factory AppInitializer() => _instance;
  AppInitializer._internal();

  bool _hasInitialized = false;

  /// Initialize app data when user is authenticated
  Future<void> initializeApp(BuildContext context) async {
    if (_hasInitialized) return;

    final authStorage = AuthStorage();
    if (authStorage.accessToken != null) {
      // User is authenticated, fetch global data
      await _fetchGlobalData(context);
      _hasInitialized = true;
    }
  }

  /// Fetch global data that should be available throughout the app
  Future<void> _fetchGlobalData(BuildContext context) async {
    try {
      // Initialize app configuration
      await AppConfig().initialize();

      // Get user state to ensure user is loaded
      final userState = context.read<UserBloc>().state;
      if (userState is UserLoaded) {
        // Initialize global socket listener
        context.read<ChatBloc>().add(
          InitializeGlobalSocketListener(currentUserId: userState.user.id),
        );

        // Initialize notification socket listener
        context.read<NotificationBloc>().add(
          InitializeNotificationSocketListener(),
        );

        // Fetch chat list
        context.read<ChatBloc>().add(FetchChatList());

        // Fetch notifications
        context.read<NotificationBloc>().add(FetchNotifications());

        // Initialize global appointment listener
        GlobalAppointmentListener().initialize();
      }
    } catch (e) {
      print('Error initializing app data: $e');
    }
  }

  /// Reset initialization state (useful when user logs out)
  void reset() {
    _hasInitialized = false;
    AppConfig().reset();
  }

  /// Clear all global data (useful when user logs out)
  void clearGlobalData(BuildContext context) {
    try {
      // Clear chat data
      context.read<ChatBloc>().add(ClearChatList());

      // Clear notification data
      context.read<NotificationBloc>().add(ClearNotifications());
    } catch (e) {
      print('Error clearing global data: $e');
    }
  }

  /// Refresh all global data
  Future<void> refreshGlobalData(BuildContext context) async {
    try {
      final userState = context.read<UserBloc>().state;
      if (userState is UserLoaded) {
        // Refresh chat list
        context.read<ChatBloc>().add(RefreshChatList());

        // Refresh notifications
        context.read<NotificationBloc>().add(RefreshNotifications());
      }
    } catch (e) {
      print('Error refreshing global data: $e');
    }
  }

  /// Force reinitialize socket listeners (useful after hot reload)
  Future<void> forceReinitializeSocketListeners(BuildContext context) async {
    try {
      print('[AppInitializer] Force reinitializing socket listeners');

      final userState = context.read<UserBloc>().state;
      if (userState is UserLoaded) {
        // Force reinitialize chat socket listener
        context.read<ChatBloc>().forceReinitializeSocketListener(
          userState.user.id,
        );

        // Force reinitialize notification socket listener
        context.read<NotificationBloc>().forceReinitializeSocketListener();

        // Force reinitialize global appointment listener
        GlobalAppointmentListener().forceReinitialize();

        print('[AppInitializer] Socket listeners reinitialization triggered');
      }
    } catch (e) {
      print('[AppInitializer] Error reinitializing socket listeners: $e');
    }
  }
}
