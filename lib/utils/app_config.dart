import 'package:dio/dio.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/services/http_client.dart';

/// A singleton class that manages app-wide configuration values
/// that are fetched from the backend.
class AppConfig {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  // Appointment related configurations
  int _appointmentCancelPeriod = 48; // Default value (in hours)
  int _appointmentReschedulePeriod = 1000; // Default value (in hours)
  String _appointmentCancelCharges =
      "50"; // Default value (percentage as string)
  String _appointmentRescheduleCharges =
      "5"; // Default value (percentage as string)
  int _appointmentUpcomingDaysPeriod = 2; // Default value (in days)

  // Platform fee configurations
  String _platformFeeForParent = "10"; // Default value (percentage as string)
  String _platformFeeForSitter = "20"; // Default value (percentage as string)

  // Quiz related configurations
  int _totalAllowedQuizAttempts = 10; // Default value
  int _totalAllowedQuizAttemptsWithinPeriod = 4; // Default value
  int _totalQuestionsInQuiz = 5; // Default value

  // Getters
  int get appointmentCancelPeriod => _appointmentCancelPeriod;
  int get appointmentReschedulePeriod => _appointmentReschedulePeriod;
  String get appointmentCancelCharges => _appointmentCancelCharges;
  String get appointmentRescheduleCharges => _appointmentRescheduleCharges;
  int get appointmentUpcomingDaysPeriod => _appointmentUpcomingDaysPeriod;
  String get platformFeeForParent => _platformFeeForParent;
  String get platformFeeForSitter => _platformFeeForSitter;
  int get totalAllowedQuizAttempts => _totalAllowedQuizAttempts;
  int get totalAllowedQuizAttemptsWithinPeriod =>
      _totalAllowedQuizAttemptsWithinPeriod;
  int get totalQuestionsInQuiz => _totalQuestionsInQuiz;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Fetches configuration values from the backend
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final dio = HttpClient.instance.dio;
      final response = await dio.get(
        '$apiBaseUrl/configurations',
        options: HttpClient.instance.getAuthOptions(),
      );

      if (response.statusCode == 200 && response.data != null) {
        final dataList = response.data['data'] as List;

        if (dataList.isNotEmpty) {
          final data = dataList.first; // Get the first configuration object

          // Update configuration values from backend response
          _appointmentCancelPeriod =
              data['appointment_cancel_period'] ?? _appointmentCancelPeriod;
          _appointmentReschedulePeriod =
              data['appointment_reschedule_period'] ??
              _appointmentReschedulePeriod;
          _appointmentCancelCharges =
              data['appointment_cancel_charges'] ?? _appointmentCancelCharges;
          _appointmentRescheduleCharges =
              data['appointment_reschedule_charges'] ??
              _appointmentRescheduleCharges;
          _appointmentUpcomingDaysPeriod =
              data['appointment_upcoming_days_period'] ??
              _appointmentUpcomingDaysPeriod;
          _platformFeeForParent =
              data['platform_fee_for_parent'] ?? _platformFeeForParent;
          _platformFeeForSitter =
              data['platform_fee_for_sitter'] ?? _platformFeeForSitter;
          _totalAllowedQuizAttempts =
              data['total_allowed_quiz_attempts'] ?? _totalAllowedQuizAttempts;
          _totalAllowedQuizAttemptsWithinPeriod =
              data['total_allowed_quiz_attempts_within_period'] ??
              _totalAllowedQuizAttemptsWithinPeriod;
          _totalQuestionsInQuiz =
              data['total_questions_in_quiz'] ?? _totalQuestionsInQuiz;

          _isInitialized = true;
        }
      }
    } catch (e) {
      print('Error initializing app config: $e');
      // Use default values if backend request fails
      _isInitialized = true;
    }
  }

  /// Resets the configuration to default values
  void reset() {
    _appointmentCancelPeriod = 48;
    _appointmentReschedulePeriod = 1000;
    _appointmentCancelCharges = "50";
    _appointmentRescheduleCharges = "5";
    _appointmentUpcomingDaysPeriod = 2;
    _platformFeeForParent = "10";
    _platformFeeForSitter = "20";
    _totalAllowedQuizAttempts = 10;
    _totalAllowedQuizAttemptsWithinPeriod = 4;
    _totalQuestionsInQuiz = 5;
    _isInitialized = false;
  }

  /// Refreshes the configuration by fetching latest values from the backend
  Future<void> refresh() async {
    _isInitialized = false;
    await initialize();
  }
}
