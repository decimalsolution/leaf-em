import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class NotificationItem {
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final Color iconColor;

  NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.iconColor,
  });
}

class Notifications extends StatelessWidget {
  const Notifications({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final List<NotificationItem> todayNotifications = [
      NotificationItem(
        title: "Kristen Golbrath",
        message:
            "You've received a booking request from Kristen Golbrath. Please take a look and let them know if you're able to accept their request!",
        time: "10:20 AM",
        icon: Icons.person,
        iconColor: Colors.grey,
      ),
    ];

    final List<NotificationItem> olderNotifications = [
      NotificationItem(
        title: "Kristen Golbrath",
        message:
            "You've received a booking request from Kristen Golbrath. Please take a look and let them know if you're able to accept their request!",
        time: "06:19 PM",
        icon: Icons.person,
        iconColor: Colors.grey,
      ),
      NotificationItem(
        title: "Kristen Golbrath",
        message:
            "You've received a booking request from Kristen Golbrath. Please take a look and let them know if you're able to accept their request!",
        time: "11:10 PM",
        icon: Icons.person,
        iconColor: Colors.grey,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        actionsPadding:
            screenWidth > 600
                ? EdgeInsets.only(right: screenWidth * 0.05)
                : EdgeInsets.only(right: screenWidth * 0.02),
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        titleSpacing: -screenWidth * 0.02,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.mediumGreen,
            size: screenWidth * 0.04,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.mediumGreen,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              'Mark all as read',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.coral,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.01,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Divider(
                    color: AppColors.darkGray.withOpacity(0.2),
                    thickness: 1,
                    height: screenHeight * 0.03,
                  ),
                  SizedBox(height: screenHeight * 0.01),
                ],
              ),
            ),
            ...todayNotifications.map(
              (notification) => Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.01,
                        horizontal: screenWidth * 0.02,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.neutralBeige,
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: notification.iconColor.withOpacity(
                              0.2,
                            ),
                            child: Icon(
                              notification.icon,
                              color: notification.iconColor,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGray,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.005),
                                Text(
                                  notification.message,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Regular',
                                    color: AppColors.darkGray,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.005),
                                Text(
                                  notification.time,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit-Regular',
                                    color: AppColors.darkGray.withOpacity(0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: AppColors.darkGray.withOpacity(0.2),
                      thickness: 1,
                      height: screenHeight * 0.03,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.01,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Older',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Divider(
                    color: AppColors.darkGray.withOpacity(0.2),
                    thickness: 1,
                    height: screenHeight * 0.03,
                  ),
                  SizedBox(height: screenHeight * 0.01),
                ],
              ),
            ),
            ...olderNotifications.map(
              (notification) => Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.01,
                        horizontal: screenWidth * 0.02,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.neutralBeige,
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: notification.iconColor.withOpacity(
                              0.2,
                            ),
                            child: Icon(
                              notification.icon,
                              color: notification.iconColor,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGray,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.005),
                                Text(
                                  notification.message,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Regular',
                                    color: AppColors.darkGray,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.005),
                                Text(
                                  notification.time,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Outfit-Regular',
                                    color: AppColors.darkGray.withOpacity(0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: AppColors.darkGray.withOpacity(0.2),
                      thickness: 1,
                      height: screenHeight * 0.03,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
