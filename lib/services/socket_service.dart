import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Connection status enum
enum SocketConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

/// A singleton service responsible for establishing and maintaining
/// a Socket.IO connection with robust reconnection logic.
///
/// Features:
/// - Automatic reconnection with exponential backoff
/// - Network connectivity monitoring
/// - App lifecycle awareness
/// - Connection health monitoring
/// - Authentication token refresh handling
///
/// Usage example:
///   SocketService().connect();
///   final socket = SocketService().socket;
class SocketService {
  // Singleton boiler-plate
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal() {
    _initializeConnectivityMonitoring();
    _initializeAppLifecycleMonitoring();
  }

  final AuthStorage _storage = AuthStorage();
  IO.Socket? _socket;

  // Connection state management
  SocketConnectionStatus _status = SocketConnectionStatus.disconnected;
  bool _shouldBeConnected = false;
  bool _isReconnecting = false;
  bool _isManualDisconnect = false;

  // Reconnection logic
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;
  static const Duration _initialReconnectDelay = Duration(seconds: 1);
  static const Duration _maxReconnectDelay = Duration(seconds: 30);
  static const Duration _heartbeatInterval = Duration(seconds: 30);

  // Network and app state monitoring
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  bool _isAppInForeground = true;
  bool _hasNetwork = true;

  // Event streams for connection status
  final _statusController =
      StreamController<SocketConnectionStatus>.broadcast();
  Stream<SocketConnectionStatus> get statusStream => _statusController.stream;
  SocketConnectionStatus get status => _status;

  /// Initializes network connectivity monitoring
  void _initializeConnectivityMonitoring() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> result,
    ) {
      final hasNetwork = !result.contains(ConnectivityResult.none);

      if (hasNetwork != _hasNetwork) {
        _hasNetwork = hasNetwork;
        print('[SocketService] Network connectivity changed: $hasNetwork');

        if (hasNetwork && _shouldBeConnected && !_isConnected()) {
          print('[SocketService] Network restored, attempting reconnection');
          _reconnectWithDelay(Duration.zero);
        }
      }
    });
  }

  /// Initializes app lifecycle monitoring
  void _initializeAppLifecycleMonitoring() {
    SystemChannels.lifecycle.setMessageHandler((msg) async {
      if (msg == AppLifecycleState.resumed.toString()) {
        _isAppInForeground = true;
        print('[SocketService] App resumed to foreground');

        // Check if we should reconnect when app comes to foreground
        if (_shouldBeConnected && !_isConnected() && _hasNetwork) {
          print('[SocketService] App resumed, checking connection...');
          _reconnectWithDelay(Duration(seconds: 1));
        }
      } else if (msg == AppLifecycleState.paused.toString()) {
        _isAppInForeground = false;
        print('[SocketService] App moved to background');
        _stopHeartbeat();
      }
      return null;
    });
  }

  /// Establishes the socket connection with robust error handling and reconnection logic
  void connect() {
    if (_isReconnecting) {
      print('[SocketService] Connection attempt already in progress');
      return;
    }

    final token = _storage.accessToken;
    if (token == null) {
      print('[SocketService] No access token available');
      _updateStatus(SocketConnectionStatus.failed);
      return;
    }

    _shouldBeConnected = true;
    _isManualDisconnect = false;
    _connect(token);
  }

  /// Internal connection method
  void _connect(String token) {
    if (!_hasNetwork) {
      print('[SocketService] No network connectivity, delaying connection');
      _updateStatus(SocketConnectionStatus.failed);
      _scheduleReconnect();
      return;
    }

    _updateStatus(SocketConnectionStatus.connecting);
    _isReconnecting = true;

    try {
      // Clean up existing connection
      _cleanupSocket();

      final origin = apiBaseUrl.replaceAll('/api', '');
      print(
        '[SocketService] Connecting to: $origin (attempt ${_reconnectAttempts + 1})',
      );

      _socket = IO.io(
        origin,
        IO.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            .enableForceNew()
            .enableAutoConnect()
            .setTimeout(15000) // 15 second timeout
            .enableReconnection()
            .setReconnectionAttempts(
              3,
            ) // Let socket.io try 3 times before we take over
            .setReconnectionDelay(1000)
            .build(),
      );

      _setupSocketEventHandlers();

      // Set timeout for connection attempt
      Timer(Duration(seconds: 20), () {
        if (_status == SocketConnectionStatus.connecting) {
          print('[SocketService] Connection timeout');
          _handleConnectionFailure();
        }
      });
    } catch (e) {
      print('[SocketService] Connection setup failed: $e');
      _handleConnectionFailure();
    }
  }

  /// Sets up socket event handlers
  void _setupSocketEventHandlers() {
    if (_socket == null) return;

    _socket!.onConnect((_) {
      print('[SocketService] Connected successfully');
      _reconnectAttempts = 0;
      _isReconnecting = false;
      _updateStatus(SocketConnectionStatus.connected);
      _startHeartbeat();
    });

    _socket!.onDisconnect((reason) {
      print('[SocketService] Disconnected: $reason');
      _stopHeartbeat();

      if (!_isManualDisconnect) {
        _updateStatus(SocketConnectionStatus.reconnecting);

        // Handle different disconnect reasons
        if (reason == 'transport close' ||
            reason == 'transport error' ||
            reason == 'ping timeout' ||
            reason == 'io server disconnect') {
          print(
            '[SocketService] Unexpected disconnect, will attempt reconnection',
          );
          _scheduleReconnect();
        }
      } else {
        _updateStatus(SocketConnectionStatus.disconnected);
      }
    });

    _socket!.onError((error) {
      print('[SocketService] Socket error: $error');
      if (!_isConnected()) {
        _handleConnectionFailure();
      }
    });

    _socket!.onConnectError((error) {
      print('[SocketService] Connect error: $error');
      _handleConnectionFailure();
    });

    _socket!.onReconnectError((error) {
      print('[SocketService] Reconnect error: $error');
      _handleConnectionFailure();
    });

    // Handle authentication errors
    _socket!.on('unauthorized', (data) {
      print('[SocketService] Authentication failed: $data');
      _handleAuthenticationFailure();
    });

    // Respond to server pings
    _socket!.on('ping', (_) {
      _socket!.emit('pong');
    });
  }

  /// Handles connection failures
  void _handleConnectionFailure() {
    _isReconnecting = false;

    if (_reconnectAttempts >= _maxReconnectAttempts) {
      print('[SocketService] Max reconnection attempts reached, giving up');
      _updateStatus(SocketConnectionStatus.failed);
      _shouldBeConnected = false;
      return;
    }

    _updateStatus(SocketConnectionStatus.reconnecting);
    _scheduleReconnect();
  }

  /// Handles authentication failures by refreshing token and retrying
  void _handleAuthenticationFailure() async {
    print('[SocketService] Attempting to refresh authentication token');

    try {
      // Here you would typically refresh the access token
      // For now, we'll just retry with the current token after a delay
      await Future.delayed(Duration(seconds: 5));

      final newToken = _storage.accessToken;
      if (newToken != null && _shouldBeConnected) {
        print('[SocketService] Retrying connection with refreshed token');
        _connect(newToken);
      } else {
        print('[SocketService] No valid token after refresh attempt');
        _updateStatus(SocketConnectionStatus.failed);
        _shouldBeConnected = false;
      }
    } catch (e) {
      print('[SocketService] Token refresh failed: $e');
      _updateStatus(SocketConnectionStatus.failed);
      _shouldBeConnected = false;
    }
  }

  /// Schedules a reconnection attempt with exponential backoff
  void _scheduleReconnect() {
    if (!_shouldBeConnected || _isManualDisconnect) return;

    _reconnectAttempts++;

    // Calculate delay with exponential backoff
    final baseDelay = _initialReconnectDelay.inMilliseconds;
    final exponentialDelay = baseDelay * (1 << (_reconnectAttempts - 1));
    final delayMs = exponentialDelay.clamp(
      _initialReconnectDelay.inMilliseconds,
      _maxReconnectDelay.inMilliseconds,
    );

    final delay = Duration(milliseconds: delayMs);
    print(
      '[SocketService] Scheduling reconnection in ${delay.inSeconds}s (attempt $_reconnectAttempts)',
    );

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      if (_shouldBeConnected && !_isConnected()) {
        final token = _storage.accessToken;
        if (token != null) {
          _connect(token);
        } else {
          print('[SocketService] No token available for reconnection');
          _updateStatus(SocketConnectionStatus.failed);
        }
      }
    });
  }

  /// Schedules a reconnection with a specific delay
  void _reconnectWithDelay(Duration delay) {
    if (!_shouldBeConnected || _isManualDisconnect || _isReconnecting) return;

    print(
      '[SocketService] Scheduling immediate reconnection in ${delay.inSeconds}s',
    );

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      if (_shouldBeConnected && !_isConnected()) {
        final token = _storage.accessToken;
        if (token != null) {
          _connect(token);
        }
      }
    });
  }

  /// Starts heartbeat mechanism to detect connection health
  void _startHeartbeat() {
    if (!_isAppInForeground) return;

    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (timer) {
      if (_isConnected() && _isAppInForeground) {
        _socket!.emit('ping');
      } else {
        _stopHeartbeat();
      }
    });
  }

  /// Stops heartbeat timer
  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Checks if socket is currently connected
  bool _isConnected() {
    return _socket?.connected ?? false;
  }

  /// Updates connection status and notifies listeners
  void _updateStatus(SocketConnectionStatus newStatus) {
    if (_status != newStatus) {
      _status = newStatus;
      _statusController.add(_status);
      print('[SocketService] Status changed to: $_status');
    }
  }

  /// Cleans up the current socket connection
  void _cleanupSocket() {
    if (_socket != null) {
      try {
        _socket!.clearListeners();
        _socket!.disconnect();
        _socket!.dispose();
      } catch (e) {
        print('[SocketService] Error during socket cleanup: $e');
      }
      _socket = null;
    }
  }

  /// Returns the underlying [IO.Socket] instance (may be null if not connected)
  IO.Socket? get socket => _socket;

  /// Returns true if the socket is connected and ready to use
  bool get isConnected => _isConnected();

  /// Forces a reconnection (useful for manual refresh)
  void forceReconnect() {
    print('[SocketService] Forcing reconnection');
    _reconnectAttempts = 0;
    _isManualDisconnect = false;

    if (_isConnected()) {
      _cleanupSocket();
    }

    final token = _storage.accessToken;
    if (token != null) {
      _connect(token);
    } else {
      print('[SocketService] Cannot reconnect: No access token');
      _updateStatus(SocketConnectionStatus.failed);
    }
  }

  /// Disconnects and disposes the current socket connection
  void disconnect() {
    print('[SocketService] Manual disconnect requested');
    _isManualDisconnect = true;
    _shouldBeConnected = false;

    _reconnectTimer?.cancel();
    _stopHeartbeat();
    _cleanupSocket();
    _updateStatus(SocketConnectionStatus.disconnected);
  }

  /// Disposes all resources (call when app is terminating)
  void dispose() {
    print('[SocketService] Disposing resources');
    disconnect();
    _connectivitySubscription.cancel();
    _statusController.close();
  }

  /// Forces reinitialization of socket listeners (useful after hot reload)
  void forceReinitialize() {
    print('[SocketService] Forcing reinitialization of socket listeners');

    // Clean up existing connection
    _cleanupSocket();

    // Reset connection state
    _reconnectAttempts = 0;
    _isReconnecting = false;
    _isManualDisconnect = false;

    // Attempt to reconnect
    final token = _storage.accessToken;
    if (token != null) {
      _connect(token);
    } else {
      print('[SocketService] Cannot reinitialize: No access token');
      _updateStatus(SocketConnectionStatus.failed);
    }
  }

  /// Check if socket needs listener reinitialization (useful after hot reload)
  bool needsListenerReinitialization() {
    // If socket is connected but we're not in a proper state, reinitialize
    if (_isConnected() &&
        (_status == SocketConnectionStatus.disconnected ||
            _status == SocketConnectionStatus.failed)) {
      print(
        '[SocketService] Socket connected but in wrong state, needs reinitialization',
      );
      return true;
    }

    // If we should be connected but socket is not connected
    if (_shouldBeConnected && !_isConnected()) {
      print(
        '[SocketService] Should be connected but socket is not, needs reinitialization',
      );
      return true;
    }

    return false;
  }

  /// Auto-reinitialize if needed (call this after hot reload)
  void autoReinitializeIfNeeded() {
    if (needsListenerReinitialization()) {
      print('[SocketService] Auto-reinitializing socket after hot reload');
      forceReinitialize();
    }
  }
}
