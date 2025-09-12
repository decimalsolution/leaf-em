import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:leaf_em/services/push_notification_service.dart';

class AuthStorage {
  static final AuthStorage _instance = AuthStorage._internal();
  factory AuthStorage() => _instance;
  AuthStorage._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String? _accessToken;
  String? _refreshToken;
  bool _rememberMe = false;

  // Call this on app start
  Future<void> loadFromStorage() async {
    _accessToken = await _secureStorage.read(key: 'accessToken');
    _refreshToken = await _secureStorage.read(key: 'refreshToken');
    _rememberMe = _accessToken != null && _refreshToken != null;

    // If we have just loaded tokens (e.g., app launch), attempt to upload any
    // deferred FCM token that may have been generated before auth was ready.
    await PushNotificationService.attemptPendingTokenUpload();
  }

  Future<void> saveTokens(
    String accessToken,
    String refreshToken, {
    required bool rememberMe,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _rememberMe = rememberMe;
    if (rememberMe) {
      await _secureStorage.write(key: 'accessToken', value: accessToken);
      await _secureStorage.write(key: 'refreshToken', value: refreshToken);
    }

    // A new access token is now available – attempt to upload (or re-upload)
    // the FCM token if it was previously deferred.
    await PushNotificationService.attemptPendingTokenUpload();

    // Force re-registration to ensure server has latest token
    await PushNotificationService.forceTokenReRegistration();
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _rememberMe = false;
    await _secureStorage.delete(key: 'accessToken');
    await _secureStorage.delete(key: 'refreshToken');
  }

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  bool get rememberMe => _rememberMe;
}
