import 'package:leaf_em/services/socket_service.dart';

/// Global service for listening to appointment-related socket events
class GlobalAppointmentListener {
  static final GlobalAppointmentListener _instance =
      GlobalAppointmentListener._internal();
  factory GlobalAppointmentListener() => _instance;
  GlobalAppointmentListener._internal();

  bool _isInitialized = false;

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
            // TODO: Handle appointment changes - update UI, refresh data, etc.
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

  /// Force reinitialize the listener (useful after hot reload)
  void forceReinitialize() {
    print('Force reinitializing global appointment listener');
    _isInitialized = false;
    initialize();
  }

  /// Check if the listener is initialized
  bool get isInitialized => _isInitialized;
}
