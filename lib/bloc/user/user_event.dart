import '../../models/user.dart';

abstract class UserEvent {}

class SetUser extends UserEvent {
  final User user;
  SetUser(this.user);
}

class ClearUser extends UserEvent {}
