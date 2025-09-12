import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/models/notification.dart';
import 'package:leaf_em/services/notification_service.dart';
import 'package:leaf_em/services/socket_service.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationService _notificationService = NotificationService();
  final SocketService _socketService = SocketService();
  bool _socketListenerInitialized = false;

  NotificationBloc() : super(NotificationInitial()) {
    on<FetchNotifications>(_onFetchNotifications);
    on<RefreshNotifications>(_onRefreshNotifications);
    on<MarkNotificationAsRead>(_onMarkNotificationAsRead);
    on<MarkAllNotificationsAsRead>(_onMarkAllNotificationsAsRead);
    on<DeleteNotification>(_onDeleteNotification);
    on<AddNewNotification>(_onAddNewNotification);
    on<InitializeNotificationSocketListener>(_onInitializeSocketListener);
    on<ReceivedSocketNotification>(_onReceivedSocketNotification);
    on<ClearNotifications>(_onClearNotifications);
    on<LoadMoreNotifications>(_onLoadMoreNotifications);
  }

  Future<void> _onFetchNotifications(
    FetchNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());

    try {
      final result = await _notificationService.fetchNotifications();

      if (result['success'] == true) {
        final List<AppNotification> notifications = result['data'];
        final groupedNotifications = _groupNotifications(notifications);

        emit(
          NotificationLoaded(
            notifications: notifications,
            todayNotifications: groupedNotifications['today'] ?? [],
            yesterdayNotifications: groupedNotifications['yesterday'] ?? [],
            olderNotifications: groupedNotifications['older'] ?? [],
            unreadCount: notifications.where((n) => !n.isRead).length,
          ),
        );
      } else {
        emit(NotificationError(message: result['message']));
      }
    } catch (e) {
      emit(NotificationError(message: 'Failed to load notifications'));
    }
  }

  Future<void> _onRefreshNotifications(
    RefreshNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    if (state is NotificationLoaded) {
      final currentState = state as NotificationLoaded;
      emit(currentState.copyWith(isLoadingMore: true));
    }

    try {
      final result = await _notificationService.fetchNotifications();

      if (result['success'] == true) {
        final List<AppNotification> notifications = result['data'];
        final groupedNotifications = _groupNotifications(notifications);

        emit(
          NotificationLoaded(
            notifications: notifications,
            todayNotifications: groupedNotifications['today'] ?? [],
            yesterdayNotifications: groupedNotifications['yesterday'] ?? [],
            olderNotifications: groupedNotifications['older'] ?? [],
            unreadCount: notifications.where((n) => !n.isRead).length,
            isLoadingMore: false,
          ),
        );
      } else {
        if (state is NotificationLoaded) {
          final currentState = state as NotificationLoaded;
          emit(currentState.copyWith(isLoadingMore: false));
        }
      }
    } catch (e) {
      if (state is NotificationLoaded) {
        final currentState = state as NotificationLoaded;
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  Future<void> _onMarkNotificationAsRead(
    MarkNotificationAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    if (state is! NotificationLoaded) return;

    final currentState = state as NotificationLoaded;

    // Optimistically update the UI
    final updatedNotifications =
        currentState.notifications.map((notification) {
          if (notification.id == event.notificationId) {
            return notification.copyWith(isRead: true);
          }
          return notification;
        }).toList();

    final groupedNotifications = _groupNotifications(updatedNotifications);

    emit(
      currentState.copyWith(
        notifications: updatedNotifications,
        todayNotifications: groupedNotifications['today'] ?? [],
        yesterdayNotifications: groupedNotifications['yesterday'] ?? [],
        olderNotifications: groupedNotifications['older'] ?? [],
        unreadCount: updatedNotifications.where((n) => !n.isRead).length,
      ),
    );

    // Make API call
    try {
      final result = await _notificationService.markAsRead(
        event.notificationId,
      );

      if (result['success'] != true) {
        // Revert the optimistic update if API call fails
        final revertedNotifications =
            currentState.notifications.map((notification) {
              if (notification.id == event.notificationId) {
                return notification.copyWith(isRead: false);
              }
              return notification;
            }).toList();

        final revertedGroupedNotifications = _groupNotifications(
          revertedNotifications,
        );

        emit(
          currentState.copyWith(
            notifications: revertedNotifications,
            todayNotifications: revertedGroupedNotifications['today'] ?? [],
            yesterdayNotifications:
                revertedGroupedNotifications['yesterday'] ?? [],
            olderNotifications: revertedGroupedNotifications['older'] ?? [],
            unreadCount: revertedNotifications.where((n) => !n.isRead).length,
          ),
        );
      }
    } catch (e) {
      // Revert on error
      final revertedNotifications =
          currentState.notifications.map((notification) {
            if (notification.id == event.notificationId) {
              return notification.copyWith(isRead: false);
            }
            return notification;
          }).toList();

      final revertedGroupedNotifications = _groupNotifications(
        revertedNotifications,
      );

      emit(
        currentState.copyWith(
          notifications: revertedNotifications,
          todayNotifications: revertedGroupedNotifications['today'] ?? [],
          yesterdayNotifications:
              revertedGroupedNotifications['yesterday'] ?? [],
          olderNotifications: revertedGroupedNotifications['older'] ?? [],
          unreadCount: revertedNotifications.where((n) => !n.isRead).length,
        ),
      );
    }
  }

  Future<void> _onMarkAllNotificationsAsRead(
    MarkAllNotificationsAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    if (state is! NotificationLoaded) return;

    final currentState = state as NotificationLoaded;

    // Optimistically update the UI
    final updatedNotifications =
        currentState.notifications.map((notification) {
          return notification.copyWith(isRead: true);
        }).toList();

    final groupedNotifications = _groupNotifications(updatedNotifications);

    emit(
      currentState.copyWith(
        notifications: updatedNotifications,
        todayNotifications: groupedNotifications['today'] ?? [],
        yesterdayNotifications: groupedNotifications['yesterday'] ?? [],
        olderNotifications: groupedNotifications['older'] ?? [],
        unreadCount: 0,
      ),
    );

    // Make API call
    try {
      final result = await _notificationService.markAllAsRead();

      if (result['success'] != true) {
        // Revert the optimistic update if API call fails
        final revertedGroupedNotifications = _groupNotifications(
          currentState.notifications,
        );

        emit(
          currentState.copyWith(
            notifications: currentState.notifications,
            todayNotifications: revertedGroupedNotifications['today'] ?? [],
            yesterdayNotifications:
                revertedGroupedNotifications['yesterday'] ?? [],
            olderNotifications: revertedGroupedNotifications['older'] ?? [],
            unreadCount:
                currentState.notifications.where((n) => !n.isRead).length,
          ),
        );
      }
    } catch (e) {
      // Revert on error
      final revertedGroupedNotifications = _groupNotifications(
        currentState.notifications,
      );

      emit(
        currentState.copyWith(
          notifications: currentState.notifications,
          todayNotifications: revertedGroupedNotifications['today'] ?? [],
          yesterdayNotifications:
              revertedGroupedNotifications['yesterday'] ?? [],
          olderNotifications: revertedGroupedNotifications['older'] ?? [],
          unreadCount:
              currentState.notifications.where((n) => !n.isRead).length,
        ),
      );
    }
  }

  Future<void> _onDeleteNotification(
    DeleteNotification event,
    Emitter<NotificationState> emit,
  ) async {
    if (state is! NotificationLoaded) return;

    final currentState = state as NotificationLoaded;

    // Optimistically update the UI
    final updatedNotifications =
        currentState.notifications
            .where((notification) => notification.id != event.notificationId)
            .toList();

    final groupedNotifications = _groupNotifications(updatedNotifications);

    emit(
      currentState.copyWith(
        notifications: updatedNotifications,
        todayNotifications: groupedNotifications['today'] ?? [],
        yesterdayNotifications: groupedNotifications['yesterday'] ?? [],
        olderNotifications: groupedNotifications['older'] ?? [],
        unreadCount: updatedNotifications.where((n) => !n.isRead).length,
      ),
    );

    // Make API call
    try {
      final result = await _notificationService.deleteNotification(
        event.notificationId,
      );

      if (result['success'] != true) {
        // Revert the optimistic update if API call fails
        final revertedGroupedNotifications = _groupNotifications(
          currentState.notifications,
        );

        emit(
          currentState.copyWith(
            notifications: currentState.notifications,
            todayNotifications: revertedGroupedNotifications['today'] ?? [],
            yesterdayNotifications:
                revertedGroupedNotifications['yesterday'] ?? [],
            olderNotifications: revertedGroupedNotifications['older'] ?? [],
            unreadCount:
                currentState.notifications.where((n) => !n.isRead).length,
          ),
        );
      }
    } catch (e) {
      // Revert on error
      final revertedGroupedNotifications = _groupNotifications(
        currentState.notifications,
      );

      emit(
        currentState.copyWith(
          notifications: currentState.notifications,
          todayNotifications: revertedGroupedNotifications['today'] ?? [],
          yesterdayNotifications:
              revertedGroupedNotifications['yesterday'] ?? [],
          olderNotifications: revertedGroupedNotifications['older'] ?? [],
          unreadCount:
              currentState.notifications.where((n) => !n.isRead).length,
        ),
      );
    }
  }

  void _onAddNewNotification(
    AddNewNotification event,
    Emitter<NotificationState> emit,
  ) {
    if (state is! NotificationLoaded) return;

    final currentState = state as NotificationLoaded;

    // Add new notification to the beginning of the list
    final updatedNotifications = [
      event.notification,
      ...currentState.notifications,
    ];
    final groupedNotifications = _groupNotifications(updatedNotifications);

    emit(
      currentState.copyWith(
        notifications: updatedNotifications,
        todayNotifications: groupedNotifications['today'] ?? [],
        yesterdayNotifications: groupedNotifications['yesterday'] ?? [],
        olderNotifications: groupedNotifications['older'] ?? [],
        unreadCount: updatedNotifications.where((n) => !n.isRead).length,
      ),
    );
  }

  void _onInitializeSocketListener(
    InitializeNotificationSocketListener event,
    Emitter<NotificationState> emit,
  ) {
    if (_socketListenerInitialized) return;

    _socketService.connect();

    if (_socketService.socket != null) {
      _socketService.socket!.on('newNotification', (data) {
        add(ReceivedSocketNotification(notificationData: data));
      });

      _socketListenerInitialized = true;
      print('Notification socket listener initialized');
    }
  }

  /// Force reinitialize socket listener (useful after hot reload)
  void forceReinitializeSocketListener() {
    print('Force reinitializing notification socket listener');
    _socketListenerInitialized = false;
    _socketService.forceReinitialize();

    // Wait a bit for connection to establish, then set up listener
    Future.delayed(Duration(milliseconds: 500), () {
      if (_socketService.socket != null) {
        _socketService.socket!.on('newNotification', (data) {
          add(ReceivedSocketNotification(notificationData: data));
        });
        _socketListenerInitialized = true;
        print('Notification socket listener reinitialized');
      }
    });
  }

  void _onReceivedSocketNotification(
    ReceivedSocketNotification event,
    Emitter<NotificationState> emit,
  ) {
    final data = event.notificationData;

    try {
      // Create notification from socket data
      final notification = AppNotification.fromJson({
        'id': data['notificationId'],
        'subject': data['subject'],
        'message': data['message'],
        'type': data['type'],
        'type_id': data['type_id'],
        'sender_id': data['sender_id'],
        'receiver_id': data['receiver_id'],
        'date_time': data['date_time'],
        'is_read': false,
        'data': data['data'],
      });

      add(AddNewNotification(notification: notification));
    } catch (e) {
      print('Error processing socket notification: $e');
    }
  }

  void _onClearNotifications(
    ClearNotifications event,
    Emitter<NotificationState> emit,
  ) {
    emit(NotificationInitial());

    // Clean up socket listener
    _socketService.disconnect();
    _socketListenerInitialized = false;
  }

  Future<void> _onLoadMoreNotifications(
    LoadMoreNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    if (state is! NotificationLoaded) return;

    final currentState = state as NotificationLoaded;

    if (currentState.isLoadingMore || !currentState.hasMore) return;

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final result = await _notificationService.fetchNotifications(
        offset: currentState.notifications.length,
        limit: 20,
      );

      if (result['success'] == true) {
        final List<AppNotification> newNotifications = result['data'];
        final allNotifications = [
          ...currentState.notifications,
          ...newNotifications,
        ];
        final groupedNotifications = _groupNotifications(allNotifications);

        emit(
          currentState.copyWith(
            notifications: allNotifications,
            todayNotifications: groupedNotifications['today'] ?? [],
            yesterdayNotifications: groupedNotifications['yesterday'] ?? [],
            olderNotifications: groupedNotifications['older'] ?? [],
            unreadCount: allNotifications.where((n) => !n.isRead).length,
            hasMore: newNotifications.length >= 20,
            isLoadingMore: false,
          ),
        );
      } else {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    } catch (e) {
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  Map<String, List<AppNotification>> _groupNotifications(
    List<AppNotification> notifications,
  ) {
    final Map<String, List<AppNotification>> grouped = {
      'today': [],
      'yesterday': [],
      'older': [],
    };

    for (final notification in notifications) {
      if (notification.isToday) {
        grouped['today']!.add(notification);
      } else if (notification.isYesterday) {
        grouped['yesterday']!.add(notification);
      } else {
        grouped['older']!.add(notification);
      }
    }

    return grouped;
  }
}
