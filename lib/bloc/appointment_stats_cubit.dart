import 'package:flutter_bloc/flutter_bloc.dart';

/// State class that holds both stats and loading information for appointment statistics
class AppointmentStatsState {
  final Map<String, Map<String, dynamic>> stats;
  final Map<String, bool> loadingStates;

  AppointmentStatsState({required this.stats, required this.loadingStates});

  AppointmentStatsState.initial()
    : stats = {
        'plant_parent': <String, dynamic>{},
        'plant_sitter': <String, dynamic>{},
      },
      loadingStates = {'plant_parent': false, 'plant_sitter': false};

  AppointmentStatsState copyWith({
    Map<String, Map<String, dynamic>>? stats,
    Map<String, bool>? loadingStates,
  }) {
    return AppointmentStatsState(
      stats: stats ?? this.stats,
      loadingStates: loadingStates ?? this.loadingStates,
    );
  }
}

/// Cubit that stores appointment statistics for both Plant Parent and Plant Sitter roles.
///
/// The internal state contains both the stats and loading states for each user type.
class AppointmentStatsCubit extends Cubit<AppointmentStatsState> {
  AppointmentStatsCubit() : super(AppointmentStatsState.initial());

  /// Set loading state for a specific user type
  void setLoading(String userType, bool isLoading) {
    final newLoadingStates = Map<String, bool>.from(state.loadingStates);
    newLoadingStates[userType] = isLoading;
    emit(state.copyWith(loadingStates: newLoadingStates));
  }

  /// Replace the statistics for [userType] with [stats] and emit the new state.
  /// This also sets loading to false for the user type.
  void setStats(String userType, Map<String, dynamic> stats) {
    // Ensure we don't mutate the existing state maps in-place.
    final newStats = Map<String, Map<String, dynamic>>.from(state.stats);
    final newLoadingStates = Map<String, bool>.from(state.loadingStates);

    newStats[userType] = Map<String, dynamic>.from(stats);
    newLoadingStates[userType] =
        false; // Set loading to false when we have data

    emit(state.copyWith(stats: newStats, loadingStates: newLoadingStates));
  }

  /// Convenience helper to read the current stats for a [userType].
  Map<String, dynamic> statsFor(String userType) {
    return state.stats[userType] ?? <String, dynamic>{};
  }

  /// Check if stats are currently loading for a [userType].
  bool isLoadingFor(String userType) {
    return state.loadingStates[userType] ?? false;
  }

  /// Clear the statistics for both roles (or a single role if provided).
  void clear([String? userType]) {
    if (userType == null) {
      emit(AppointmentStatsState.initial());
    } else {
      final newStats = Map<String, Map<String, dynamic>>.from(state.stats);
      final newLoadingStates = Map<String, bool>.from(state.loadingStates);

      newStats[userType] = <String, dynamic>{};
      newLoadingStates[userType] = false;

      emit(state.copyWith(stats: newStats, loadingStates: newLoadingStates));
    }
  }
}
