import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';

/// A singleton service responsible for establishing and keeping
/// a Socket.IO connection that can be accessed anywhere in the app.
///
/// Usage example:
///   SocketService().connect();
///   final socket = SocketService().socket;
class SocketService {
  // Singleton boiler-plate
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  final AuthStorage _storage = AuthStorage();
  IO.Socket? _socket;

  /// Establishes the socket connection (if not already connected).
  /// The connection URL is derived from [apiBaseUrl] by stripping the
  /// trailing "/api" segment – so the app talks to the same host/port
  /// that the REST API uses.
  void connect() {
    // If there is an existing instance (connected or not) dispose it first so
    // that we always create a fresh connection with the latest auth token.
    if (_socket != null) {
      try {
        _socket!.clearListeners();
        _socket!.disconnect();
        _socket!.close();
      } catch (_) {
        // ignore
      }
      _socket = null;
    }

    final token = _storage.accessToken;
    if (token == null) {
      // No stored token – the user is not authenticated yet.
      return;
    }

    // The REST base contains "/api"; the socket namespace is normally the
    // origin (host:port). This trims the suffix if present.
    final origin = apiBaseUrl.replaceAll('/api', '');

    print('[SocketService] Initialising socket for: $origin');

    // Initialise the socket.
    // _socket = IO.io(origin, <String, dynamic>{
    //   'transports': ['websocket', 'polling'],
    //   'autoConnect': false, // we'll call connect() explicitly below
    //   // Pass the JWT so that the backend can authenticate the socket.
    //   'extraHeaders': {'Authorization': 'Bearer $token'},
    // });
    _socket = IO.io(
      origin,
      IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .enableForceNew()
          .build(),
    );

    _socket!.onConnect((_) => print('[SocketService] Connected'));
    _socket!.onDisconnect((_) => print('[SocketService] Disconnected'));
    _socket!.onError((data) => print('[SocketService] Error: $data'));

    // Now actively establish the connection.
    _socket!.connect();
  }

  /// Returns the underlying [IO.Socket] instance (may be null if not
  /// connected/authenticated).
  IO.Socket? get socket => _socket;

  /// Disconnects and disposes the current socket connection.
  void disconnect() {
    if (_socket != null) {
      try {
        _socket!.clearListeners();
        _socket!.disconnect();
        _socket!.close();
      } catch (_) {
        // ignore cleanup errors
      }
      _socket = null;
    }
  }
}
