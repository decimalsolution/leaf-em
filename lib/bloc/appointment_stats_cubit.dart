import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit that stores appointment statistics for both Plant Parent and Plant Sitter roles.
///
/// The internal state is a `Map<String, Map<String, dynamic>>` where the first key is the
/// user role (`'plant_parent'` or `'plant_sitter'`) and the value contains the key/value
/// pairs returned from the backend for that role.
class AppointmentStatsCubit extends Cubit<Map<String, Map<String, dynamic>>> {
  AppointmentStatsCubit()
    : super({
        'plant_parent': <String, dynamic>{},
        'plant_sitter': <String, dynamic>{},
      });

  /// Replace the statistics for [userType] with [stats] and emit the new state.
  void setStats(String userType, Map<String, dynamic> stats) {
    // Ensure we don't mutate the existing state map in-place.
    final newState = Map<String, Map<String, dynamic>>.from(state);
    newState[userType] = Map<String, dynamic>.from(stats);
    emit(newState);
  }

  /// Convenience helper to read the current stats for a [userType].
  Map<String, dynamic> statsFor(String userType) {
    return state[userType] ?? <String, dynamic>{};
  }

  /// Clear the statistics for both roles (or a single role if provided).
  void clear([String? userType]) {
    if (userType == null) {
      emit({
        'plant_parent': <String, dynamic>{},
        'plant_sitter': <String, dynamic>{},
      });
    } else {
      final newState = Map<String, Map<String, dynamic>>.from(state);
      newState[userType] = <String, dynamic>{};
      emit(newState);
    }
  }
}
