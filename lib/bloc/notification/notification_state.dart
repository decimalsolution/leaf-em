import 'package:leaf_em/models/notification.dart';

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<AppNotification> notifications;
  final List<AppNotification> todayNotifications;
  final List<AppNotification> yesterdayNotifications;
  final List<AppNotification> olderNotifications;
  final int unreadCount;
  final bool hasMore;
  final bool isLoadingMore;

  NotificationLoaded({
    required this.notifications,
    required this.todayNotifications,
    required this.yesterdayNotifications,
    required this.olderNotifications,
    required this.unreadCount,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  NotificationLoaded copyWith({
    List<AppNotification>? notifications,
    List<AppNotification>? todayNotifications,
    List<AppNotification>? yesterdayNotifications,
    List<AppNotification>? olderNotifications,
    int? unreadCount,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return NotificationLoaded(
      notifications: notifications ?? this.notifications,
      todayNotifications: todayNotifications ?? this.todayNotifications,
      yesterdayNotifications:
          yesterdayNotifications ?? this.yesterdayNotifications,
      olderNotifications: olderNotifications ?? this.olderNotifications,
      unreadCount: unreadCount ?? this.unreadCount,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class NotificationError extends NotificationState {
  final String message;

  NotificationError({required this.message});
}

class NotificationActionLoading extends NotificationState {}

class NotificationActionSuccess extends NotificationState {
  final String message;

  NotificationActionSuccess({required this.message});
}

class NotificationActionError extends NotificationState {
  final String message;

  NotificationActionError({required this.message});
}
