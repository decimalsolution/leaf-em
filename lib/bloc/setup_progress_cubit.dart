import 'package:flutter_bloc/flutter_bloc.dart';

class SetupProgressCubit extends Cubit<List<String>> {
  SetupProgressCubit() : super([]);

  void setCompletedSteps(List<String> steps) {
    emit(List<String>.from(steps));
  }

  void clear() {
    emit([]);
  }
}
