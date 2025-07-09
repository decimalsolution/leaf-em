import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/models/media.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/utils/content_filter.dart';

class ArchivedChatsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> archivedChats;

  const ArchivedChatsScreen({super.key, required this.archivedChats});

  @override
  State<ArchivedChatsScreen> createState() => _ArchivedChatsScreenState();
}

class _ArchivedChatsScreenState extends State<ArchivedChatsScreen> {
  List<Map<String, dynamic>> get archivedChats => widget.archivedChats;

  void _showUnarchiveOptions(
    BuildContext context,
    int index,
    Offset position,
  ) async {
    final selectedOption = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      items: const [
        PopupMenuItem<String>(
          value: 'unarchive',
          child: Text(
            'Unarchive Chat',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit',
              fontSize: 16,
            ),
          ),
        ),
      ],
    );

    if (selectedOption == 'unarchive') {
      final chat = archivedChats[index];
      // Dispatch unarchive event
      context.read<ChatBloc>().add(
        UnarchiveChat(appointmentId: chat['appointmentId']),
      );

      setState(() {
        archivedChats.removeAt(index);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Chat unarchived')));
    }
  }

  // ===== Helpers copied from Chats =====

  String _getStatusText(String status) {
    switch (status) {
      case 'confirmed':
        return 'Active';
      case 'requested':
        return 'Requested';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status.replaceRange(0, 1, status[0].toUpperCase());
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return AppColors.lightGreen;
      case 'requested':
        return Colors.orange;
      case 'completed':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'confirmed':
        return Icons.radio_button_checked;
      case 'requested':
        return Icons.schedule;
      case 'completed':
        return Icons.check_circle_outline;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildStatusBadge(String status) {
    final statusColor = _getStatusColor(status);
    final statusText = _getStatusText(status);
    final statusIcon = _getStatusIcon(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, size: 12, color: statusColor),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              fontFamily: 'Outfit',
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays == 0) {
        final hour = dateTime.hour;
        final minute = dateTime.minute;
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      }
    } catch (e) {
      return 'Recently';
    }
  }

  Widget _buildChatItem(Map<String, dynamic> chat, int index) {
    final size = MediaQuery.of(context).size;
    final chatPartner = chat['chatPartner'];
    final appointment = chat['appointment'];
    final chatContext = chat['chatContext'];
    final appointmentStatus = appointment['status'];
    final isActive = appointmentStatus == 'confirmed';
    final canChat = chatContext['canChat'] ?? false;

    final lastMessageData = chat['lastMessageData'];
    final lastMessageText = ContentFilter.filter(
      chat['lastMessageText'] ?? 'Tap to start chatting',
    );
    final int unreadMessageCount =
        int.tryParse(chat['unreadMessageCount']?.toString() ?? '0') ?? 0;
    final bool hasUnreadMessage = unreadMessageCount > 0;
    final lastMessageSender = chat['lastMessageSender'];

    // Create a User object for navigation compatibility
    final user = User(
      id: chatPartner['id'],
      firstName: chatPartner['firstName'],
      lastName: chatPartner['lastName'],
      profileImageId:
          chatPartner['profileImage'] != null
              ? Media(
                id: '',
                name: '',
                link: chatPartner['profileImage'],
                mediaType: 'image',
                size: 0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )
              : null,
      password: '',
      role: chatPartner['role'] ?? 'plant_parent',
      status: 'active',
      isActive: true,
      isVerified: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isOnboarded: true,
      tosAccepted: true,
      isCheckerStatus: false,
      currentStep: 'completed',
    );

    final lastActivityDate = chatContext['lastActivityDate'];
    final formattedTime = _formatDateTime(lastActivityDate);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap:
            canChat
                ? () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) => ChatScreen(
                            receiverFirstName: user.firstName ?? '',
                            receiverLastName: user.lastName ?? '',
                            receiverId: user.id ?? '',
                            receiverImage: user.profileImageId?.link ?? '',
                            appointmentId: chat['appointmentId'],
                            appointmentSlotId: chat['appointmentSlotId'],
                          ),
                    ),
                  );
                }
                : null,
        onLongPress: () async {
          final size = MediaQuery.of(context).size;
          final selected = await showMenu(
            context: context,
            position: RelativeRect.fromLTRB(
              size.width * 0.5,
              size.height * 0.3,
              size.width * 0.5,
              size.height * 0.3,
            ),
            items: const [
              PopupMenuItem(
                value: 'unarchive',
                child: Row(
                  children: [
                    Icon(
                      Icons.unarchive_outlined,
                      size: 20,
                      color: Colors.grey,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Unarchive Chat',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          if (selected == 'unarchive') {
            context.read<ChatBloc>().add(
              UnarchiveChat(appointmentId: chat['appointmentId']),
            );
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Chat unarchived')));
          }
        },
        child: Column(
          children: [
            Container(
              color:
                  isActive
                      ? AppColors.lightGreen.withOpacity(0.05)
                      : Colors.transparent,
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.04,
                vertical: 10,
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: size.width * 0.06,
                        backgroundImage:
                            chatPartner['profileImage'] != null
                                ? NetworkImage(chatPartner['profileImage'])
                                : const AssetImage('assets/images/profile.png')
                                    as ImageProvider,
                      ),
                      if (isActive)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                chatPartner['fullName'] ??
                                    '${chatPartner['firstName'] ?? ''} ${chatPartner['lastName'] ?? ''}'
                                        .trim(),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  fontFamily: 'Outfit',
                                  color:
                                      isActive
                                          ? Colors.black
                                          : Colors.grey[700],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  formattedTime,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        isActive
                                            ? AppColors.darkGreen
                                            : Colors.grey[500],
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (hasUnreadMessage) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkGreen,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Center(
                                      child: Text(
                                        unreadMessageCount > 9
                                            ? '9+'
                                            : unreadMessageCount.toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontFamily: 'Outfit',
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Text(
                              'Appointment ${chat['appointmentId'].toString().substring(0, 8)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '•',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[400],
                                fontFamily: 'Outfit',
                              ),
                            ),
                            const SizedBox(width: 6),
                            _buildStatusBadge(appointmentStatus),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  if (lastMessageData != null &&
                                      lastMessageSender != null)
                                    Text(
                                      '${lastMessageSender['firstName'] ?? 'Someone'}: ',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color:
                                            hasUnreadMessage
                                                ? AppColors.darkGreen
                                                : Colors.grey[600],
                                        fontFamily: 'Outfit',
                                        fontWeight:
                                            hasUnreadMessage
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                      ),
                                    ),
                                  Expanded(
                                    child: Text(
                                      lastMessageText,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color:
                                            hasUnreadMessage
                                                ? AppColors.darkGreen
                                                : (isActive
                                                    ? Colors.grey[600]
                                                    : Colors.grey[500]),
                                        fontFamily: 'Outfit',
                                        fontWeight:
                                            hasUnreadMessage
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              thickness: 0.5,
              color: Colors.grey[300],
              indent: size.width * 0.04 + size.width * 0.06 * 2 + 12,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -screenWidth * 0.01,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: Colors.white,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Archived Chats',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body:
          archivedChats.isEmpty
              ? const Center(child: Text('No archived chats'))
              : ListView.builder(
                padding: const EdgeInsets.only(top: 8),
                itemCount: archivedChats.length,
                itemBuilder: (context, index) {
                  final chat = archivedChats[index];
                  return _buildChatItem(chat, index);
                },
              ),
    );
  }
}
