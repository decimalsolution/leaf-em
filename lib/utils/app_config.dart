import 'package:dio/dio.dart';
import 'package:leaf_em/utils/global_variables.dart';

/// A singleton class that manages app-wide configuration values
/// that are fetched from the backend.
class AppConfig {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  // Appointment related configurations
  int _daysBeforeCancellationFee = 2; // Default value
  int _daysBeforeRescheduleFee = 2; // Default value
  double _cancellationFeePercentage = 0.50; // Default value (50%)
  double _rescheduleFeePercentage = 0.25; // Default value (25%)
  double _platformFeePercentageForParent = 0.10; // Default value (10%)
  double _platformFeePercentageForSitter = 0.20; // Default value (10%)
  double _minimumAppointmentRate = 15.00; // Default value
  double _maximumAppointmentRate = 100.00; // Default value

  // Getters
  int get daysBeforeCancellationFee => _daysBeforeCancellationFee;
  int get daysBeforeRescheduleFee => _daysBeforeRescheduleFee;
  double get cancellationFeePercentage => _cancellationFeePercentage;
  double get rescheduleFeePercentage => _rescheduleFeePercentage;
  double get platformFeePercentageForParent => _platformFeePercentageForParent;
  double get platformFeePercentageForSitter => _platformFeePercentageForSitter;
  double get minimumAppointmentRate => _minimumAppointmentRate;
  double get maximumAppointmentRate => _maximumAppointmentRate;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Fetches configuration values from the backend
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final dio = Dio();
      final response = await dio.get('$apiBaseUrl/config');

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];

        // Update configuration values from backend response
        _daysBeforeCancellationFee =
            data['daysBeforeCancellationFee'] ?? _daysBeforeCancellationFee;
        _daysBeforeRescheduleFee =
            data['daysBeforeRescheduleFee'] ?? _daysBeforeRescheduleFee;
        _cancellationFeePercentage =
            (data['cancellationFeePercentage'] ?? _cancellationFeePercentage)
                .toDouble();
        _rescheduleFeePercentage =
            (data['rescheduleFeePercentage'] ?? _rescheduleFeePercentage)
                .toDouble();
        _platformFeePercentageForParent =
            (data['platformFeePercentageForParent'] ??
                    _platformFeePercentageForParent)
                .toDouble();
        _platformFeePercentageForSitter =
            (data['platformFeePercentageForSitter'] ??
                    _platformFeePercentageForSitter)
                .toDouble();
        _minimumAppointmentRate =
            (data['minimumAppointmentRate'] ?? _minimumAppointmentRate)
                .toDouble();
        _maximumAppointmentRate =
            (data['maximumAppointmentRate'] ?? _maximumAppointmentRate)
                .toDouble();

        _isInitialized = true;
      }
    } catch (e) {
      print('Error initializing app config: $e');
      // Use default values if backend request fails
      _isInitialized = true;
    }
  }

  /// Resets the configuration to default values
  void reset() {
    _daysBeforeCancellationFee = 2;
    _daysBeforeRescheduleFee = 2;
    _cancellationFeePercentage = 0.50;
    _rescheduleFeePercentage = 0.25;
    _platformFeePercentageForParent = 0.10;
    _platformFeePercentageForSitter = 0.20;
    _minimumAppointmentRate = 15.00;
    _maximumAppointmentRate = 100.00;
    _isInitialized = false;
  }
}
