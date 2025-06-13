import 'package:flutter_bloc/flutter_bloc.dart';

// Events
abstract class UserTypeEvent {}

class SetUserType extends UserTypeEvent {
  final bool isPlantSitter;
  SetUserType(this.isPlantSitter);
}

// State
class UserTypeState {
  final bool isPlantSitter;
  UserTypeState({required this.isPlantSitter});
}

// Bloc
class UserTypeBloc extends Bloc<UserTypeEvent, UserTypeState> {
  UserTypeBloc() : super(UserTypeState(isPlantSitter: false)) {
    on<SetUserType>((event, emit) {
      emit(UserTypeState(isPlantSitter: event.isPlantSitter));
    });
  }
}
