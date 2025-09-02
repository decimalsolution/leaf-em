import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/notification/notification_bloc.dart';
import 'package:leaf_em/bloc/notification/notification_event.dart';
import 'package:leaf_em/bloc/notification/notification_state.dart';
import 'package:leaf_em/models/notification.dart';
import 'package:leaf_em/widgets/notification_item_widget.dart';
import 'package:leaf_em/widgets/awesome_loader.dart';
import 'package:leaf_em/services/notification_navigation_service.dart';

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Initialize socket listener and fetch notifications
    context.read<NotificationBloc>().add(
      InitializeNotificationSocketListener(),
    );
    context.read<NotificationBloc>().add(FetchNotifications());

    // Add scroll listener for pagination
    _scrollController.addListener(_onScroll);

    // Check if socket needs reinitialization after hot reload
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkSocketReinitialization();
    });
  }

  /// Check if socket listeners need reinitialization after hot reload
  void _checkSocketReinitialization() {
    try {
      // Force reinitialize socket listener to ensure it's working after hot reload
      context.read<NotificationBloc>().forceReinitializeSocketListener();
    } catch (e) {
      print('Error reinitializing socket listener: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<NotificationBloc>().add(LoadMoreNotifications());
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.04,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          BlocBuilder<NotificationBloc, NotificationState>(
            builder: (context, state) {
              if (state is NotificationLoaded && state.unreadCount > 0) {
                return IconButton(
                  icon: Icon(Icons.done_all, color: Colors.white),
                  onPressed: () {
                    context.read<NotificationBloc>().add(
                      MarkAllNotificationsAsRead(),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(3),
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.lightGreen.withOpacity(0.6),
                  AppColors.mediumGreen.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) {
            return AwesomeLoader(message: 'Loading notifications...');
          }

          if (state is NotificationError) {
            return _buildErrorState(state.message);
          }

          if (state is NotificationLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<NotificationBloc>().add(RefreshNotifications());
              },
              color: AppColors.darkGreen,
              child: _buildNotificationsList(state),
            );
          }

          return AwesomeLoader(message: 'Loading notifications...');
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.coral),
            SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<NotificationBloc>().add(FetchNotifications());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                'Try Again',
                style: TextStyle(fontFamily: 'Outfit-Medium'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsList(NotificationLoaded state) {
    if (state.notifications.isEmpty) {
      return ListView(
        physics: AlwaysScrollableScrollPhysics(),
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.mediumGreen.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_off_outlined,
                        size: 64,
                        color: AppColors.mediumGreen,
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      'No Notifications',
                      style: TextStyle(
                        fontSize: 22,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'You\'re all caught up! 🌿',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray,
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Pull down to refresh',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.all(20),
      itemCount: _calculateItemCount(state),
      itemBuilder: (context, index) {
        return _buildListItem(state, index);
      },
    );
  }

  int _calculateItemCount(NotificationLoaded state) {
    int count = 0;

    if (state.todayNotifications.isNotEmpty) {
      count += 1 + state.todayNotifications.length; // Header + notifications
    }

    if (state.yesterdayNotifications.isNotEmpty) {
      count +=
          1 + state.yesterdayNotifications.length; // Header + notifications
    }

    if (state.olderNotifications.isNotEmpty) {
      count += 1 + state.olderNotifications.length; // Header + notifications
    }

    if (state.isLoadingMore) {
      count += 1; // Loading indicator
    }

    return count;
  }

  Widget _buildListItem(NotificationLoaded state, int index) {
    int currentIndex = 0;

    // Today section
    if (state.todayNotifications.isNotEmpty) {
      if (index == currentIndex) {
        return _buildSectionHeader('Today');
      }
      currentIndex++;

      if (index < currentIndex + state.todayNotifications.length) {
        final notificationIndex = index - currentIndex;
        return _buildNotificationItem(
          state.todayNotifications[notificationIndex],
        );
      }
      currentIndex += state.todayNotifications.length;
    }

    // Yesterday section
    if (state.yesterdayNotifications.isNotEmpty) {
      if (index == currentIndex) {
        return _buildSectionHeader('Yesterday');
      }
      currentIndex++;

      if (index < currentIndex + state.yesterdayNotifications.length) {
        final notificationIndex = index - currentIndex;
        return _buildNotificationItem(
          state.yesterdayNotifications[notificationIndex],
        );
      }
      currentIndex += state.yesterdayNotifications.length;
    }

    // Older section
    if (state.olderNotifications.isNotEmpty) {
      if (index == currentIndex) {
        return _buildSectionHeader('Older');
      }
      currentIndex++;

      if (index < currentIndex + state.olderNotifications.length) {
        final notificationIndex = index - currentIndex;
        return _buildNotificationItem(
          state.olderNotifications[notificationIndex],
        );
      }
      currentIndex += state.olderNotifications.length;
    }

    // Loading indicator
    if (state.isLoadingMore && index == currentIndex) {
      return Container(
        padding: EdgeInsets.all(20),
        alignment: Alignment.center,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.darkGreen),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontFamily: 'Outfit-SemiBold',
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  Widget _buildNotificationItem(AppNotification notification) {
    return NotificationItemWidget(
      notification: notification,
      onTap: () {
        if (!notification.isRead) {
          context.read<NotificationBloc>().add(
            MarkNotificationAsRead(notificationId: notification.id),
          );
        }
        _handleNotificationTap(notification);
      },
      onDismiss: () {
        context.read<NotificationBloc>().add(
          DeleteNotification(notificationId: notification.id),
        );
      },
    );
  }

  void _handleNotificationTap(AppNotification notification) {
    // Extract navigation data from the notification
    final Map<String, dynamic> navigationData = {
      'type': notification.type,
      'typeId': notification.typeId,
      'appointmentId': notification.typeId, // For appointment notifications
      'disputeId': notification.typeId, // For dispute notifications
      'senderId': notification.senderId,
      'receiverId': notification.receiverId,
      ...?notification
          .data, // Include any additional data from the notification
    };

    // Handle both path-based and legacy navigation
    if (notification.data != null &&
        notification.data!.containsKey('notification_path')) {
      // Use path-based navigation if available
      navigationData['notification_path'] =
          notification.data!['notification_path'];
    } else {
      // Fall back to legacy navigation based on notification type
      switch (notification.type.toLowerCase()) {
        case 'booking':
        case 'appointment':
          navigationData['navigateTo'] = 'appointment-details';
          navigationData['appointmentId'] = notification.typeId;
          break;
        case 'chat':
        case 'message':
          navigationData['navigateTo'] = 'chat-details';
          // Extract chat details from notification data if available
          if (notification.data != null) {
            navigationData['senderFirstName'] =
                notification.data!['senderFirstName'];
            navigationData['senderLastName'] =
                notification.data!['senderLastName'];
            navigationData['senderId'] =
                notification.data!['senderId'] ?? notification.senderId;
            navigationData['appointmentId'] =
                notification.data!['appointmentId'];
            navigationData['appointmentSlotId'] =
                notification.data!['appointmentSlotId'];
          }
          break;
        case 'payment':
        case 'transaction':
          navigationData['navigateTo'] = 'transaction-details';
          break;
        case 'dispute':
          navigationData['navigateTo'] = 'dispute-details';
          navigationData['disputeId'] = notification.typeId;
          break;
        case 'review':
          // Handle review navigation if needed
          break;
        default:
          // Default to main screen
          break;
      }
    }

    // Use the centralized navigation service
    NotificationNavigationService.handleNotificationNavigation(
      context,
      navigationData,
    );
  }
}
