import 'package:leaf_em/models/notification.dart';

abstract class NotificationEvent {}

class FetchNotifications extends NotificationEvent {}

class RefreshNotifications extends NotificationEvent {}

class MarkNotificationAsRead extends NotificationEvent {
  final String notificationId;

  MarkNotificationAsRead({required this.notificationId});
}

class MarkAllNotificationsAsRead extends NotificationEvent {}

class DeleteNotification extends NotificationEvent {
  final String notificationId;

  DeleteNotification({required this.notificationId});
}

class AddNewNotification extends NotificationEvent {
  final AppNotification notification;

  AddNewNotification({required this.notification});
}

class InitializeNotificationSocketListener extends NotificationEvent {}

class ReceivedSocketNotification extends NotificationEvent {
  final Map<String, dynamic> notificationData;

  ReceivedSocketNotification({required this.notificationData});
}

class ClearNotifications extends NotificationEvent {}

class LoadMoreNotifications extends NotificationEvent {}
