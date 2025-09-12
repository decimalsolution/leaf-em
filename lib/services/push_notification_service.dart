import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:leaf_em/firebase_options.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/services/notification_navigation_service.dart';

// Create a navigator key for handling navigation from outside of widget tree
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Background message handler must be a top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialise Firebase if necessary
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService {
  PushNotificationService._();

  // Singleton instance of the local notifications plugin
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Android notification channel (required for Android 8.0+)
  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        'high_importance_channel', // id
        'High Importance Notifications', // name
        description: 'This channel is used for important notifications.',
        importance: Importance.max,
      );

  // Track the currently active appointment to suppress notifications for it
  static String? _currentActiveAppointmentId;

  /// Set the current active appointment ID (call when user enters a chat)
  static void setCurrentActiveAppointment(String? appointmentId) {
    _currentActiveAppointmentId = appointmentId;

    // Dismiss any existing notifications for this appointment
    if (appointmentId != null) {
      dismissNotificationsForAppointment(appointmentId);
    }
  }

  /// Get the current active appointment ID
  static String? get currentActiveAppointmentId => _currentActiveAppointmentId;

  /// Dismiss all notifications for a specific appointment ID
  static Future<void> dismissNotificationsForAppointment(
    String appointmentId,
  ) async {
    try {
      // Get all active notifications
      final List<ActiveNotification>? activeNotifications =
          await _localNotificationsPlugin.getActiveNotifications();

      if (activeNotifications != null) {
        for (final notification in activeNotifications) {
          // Check if this notification belongs to the specified appointment
          if (notification.payload != null) {
            try {
              final Map<String, dynamic> payloadData = jsonDecode(
                notification.payload!,
              );
              if (payloadData['appointmentId'] == appointmentId) {
                // Cancel this specific notification
                await _localNotificationsPlugin.cancel(notification.id!);
              }
            } catch (e) {
              debugPrint('Error parsing notification payload: $e');
            }
          }
        }
      }
    } catch (e) {
      debugPrint(
        'Error dismissing notifications for appointment $appointmentId: $e',
      );
    }
  }

  /// Dismiss all active notifications
  static Future<void> dismissAllNotifications() async {
    try {
      await _localNotificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('Error dismissing all notifications: $e');
    }
  }

  /// Helper to show a local notification from an FCM message.
  static Future<void> _showFlutterNotification(RemoteMessage message) async {
    // Check if this notification is for the currently active appointment
    final notificationAppointmentId = message.data['appointmentId'];
    if (notificationAppointmentId != null &&
        notificationAppointmentId == _currentActiveAppointmentId) {
      return; // Don't show notification if user is currently viewing this chat
    }

    // Extract notification details (title/body) from either the
    // `message.notification` or the data payload (commonly used in
    // data-only pushes).
    final notification = message.notification;
    final title =
        notification?.title ?? message.data['title'] ?? 'Notification';
    final body = notification?.body ?? message.data['body'] ?? '';

    // If both title and body are empty, do not display anything.
    if ((title.isEmpty && body.isEmpty)) return;

    final android = notification?.android;

    final androidDetails = AndroidNotificationDetails(
      _androidChannel.id,
      _androidChannel.name,
      channelDescription: _androidChannel.description,
      icon: android?.smallIcon ?? '@mipmap/ic_launcher',
      importance: Importance.max,
      priority: Priority.max,
    );

    const iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await _localNotificationsPlugin.show(
      notification.hashCode,
      title,
      body,
      details,
      payload: jsonEncode(message.data),
    );
  }

  /// Helper method to handle navigation based on notification type
  static Future<void> _handleNotificationNavigation(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    // Extract and normalize the navigation data
    final navigationData = NotificationNavigationService.extractNavigationData(
      data,
    );

    // Use the centralized navigation service
    await NotificationNavigationService.handleNotificationNavigation(
      context,
      navigationData,
    );
  }

  /// Call this during app start-up to configure FCM.
  static Future<void> initialize() async {
    // ---------------------------------------------------------------------
    // Local notifications (needed so we can manually show a notification
    // when a push message arrives while the app is in the foreground)
    // ---------------------------------------------------------------------

    // Create the Android notification channel BEFORE initializing the plugin
    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_androidChannel);

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSInit = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iOSInit,
    );

    await _localNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap when the app is in foreground/background
        if (response.payload != null) {
          try {
            final data = jsonDecode(response.payload!);

            if (data is Map<String, dynamic> &&
                navigatorKey.currentContext != null) {
              _handleNotificationNavigation(navigatorKey.currentContext!, data);
            } else {
              print('no context');
            }
          } catch (e) {
            debugPrint('Error parsing notification payload: $e');
          }
        }
      },
    );

    // iOS permission request (no effect on Android)
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    // Register background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Obtain the FCM token for this device
    final token = await FirebaseMessaging.instance.getToken();

    // Send the token to backend (if available)
    await _sendTokenToServer(token);

    // Listen for any token refreshes (happens if FCM rotates the token)
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      await _sendTokenToServer(newToken);
    });

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Always attempt to show a local notification, even if the push
      // message is "data-only" (i.e. notification payload is absent).
      _showFlutterNotification(message);
    });

    // Handle when the user taps on a notification and opens the app
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (navigatorKey.currentContext != null) {
        _handleNotificationNavigation(
          navigatorKey.currentContext!,
          message.data,
        );
      }
    });

    // If your targetSdkVersion is 33+, you may need to ask the user for the
    // `POST_NOTIFICATIONS` runtime permission on Android 13+. If notifications
    // still do not appear on Android 13, integrate the `permission_handler`
    // package to request this permission explicitly.
  }

  /// Dio client configured with reasonable defaults.
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  /// Cache of the last token that was successfully registered.
  static String? _lastTokenSent;

  /// Token waiting to be sent once an access token becomes available.
  static String? _pendingToken;

  /// Attempts to upload any cached token once authentication is complete.
  /// Call this after the user logs in / refreshes tokens.
  static Future<void> attemptPendingTokenUpload() async {
    if (_pendingToken != null) {
      final token = _pendingToken;
      _pendingToken = null; // Reset before attempt to avoid recursion.
      await _sendTokenToServer(token);
    }
  }

  /// Forces re-registration of FCM token (useful after role switches or token refreshes)
  static Future<void> forceTokenReRegistration() async {
    _lastTokenSent = null; // Clear cache to force re-registration
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await _sendTokenToServer(token);
    }
  }

  /// Clears the token cache (useful during logout)
  static void clearTokenCache() {
    _lastTokenSent = null;
    _pendingToken = null;
  }

  /// Sends the FCM token and the device identifier to the backend API.
  static Future<void> _sendTokenToServer(String? token) async {
    if (token == null || token.isEmpty) return;
    if (token == _lastTokenSent) {
      return;
    }

    // Ensure we have an access token before trying to talk to the backend.
    final accessToken = AuthStorage().accessToken;
    if (accessToken == null) {
      _pendingToken = token; // Save for later.
      return;
    }

    try {
      final deviceId = await _getDeviceId();
      if (deviceId.isEmpty) {
        return;
      }

      final Options options = Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      final response = await _dio.post(
        '/notification-tokens',
        data: {'device_id': deviceId, 'firebase_token': token},
        options: options,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _lastTokenSent = token;
      }
    } on DioException catch (e) {
      if (e.response != null) {
        debugPrint('Response data: ${e.response?.data}');
      }
    } catch (e, stackTrace) {
      debugPrint('Unexpected error sending FCM token: $e');
      debugPrint('$stackTrace');
    }
  }

  /// Retrieves a device-unique identifier using device_info_plus.
  static Future<String> _getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id ?? '';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? '';
      } else if (Platform.isMacOS) {
        final macInfo = await deviceInfo.macOsInfo;
        return macInfo.systemGUID ?? '';
      } else if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        return windowsInfo.deviceId ?? '';
      } else if (Platform.isLinux) {
        final linuxInfo = await deviceInfo.linuxInfo;
        return linuxInfo.machineId ?? '';
      } else {
        return '';
      }
    } catch (e) {
      debugPrint('Error obtaining device id: $e');
      return '';
    }
  }
}
