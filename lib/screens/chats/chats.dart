import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/bloc/chat/chat_state.dart';
import 'package:leaf_em/models/media.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/services/app_initializer.dart';
import 'package:leaf_em/utils/content_filter.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/screens/chats/archived-chats.dart';
import 'package:leaf_em/widgets/awesome_loader.dart';

class Chats extends StatefulWidget {
  const Chats({super.key});

  @override
  State<Chats> createState() => _ChatsState();
}

class _ChatsState extends State<Chats> with TickerProviderStateMixin {
  late TabController _tabController;
  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> filteredChats = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    searchController.addListener(() {
      final chatState = context.read<ChatBloc>().state;
      if (chatState is ChatLoaded) {
        _filterChats(chatState.chatList);
      }
    });

    // Initialize app data if not already done
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatState = context.read<ChatBloc>().state;

      // Only initialize if we're not already in a loaded state
      if (chatState is! ChatLoaded) {
        // Directly fetch chat list instead of relying on AppInitializer
        context.read<ChatBloc>().add(FetchChatList());
      } else {
        // If already loaded, just filter the chats
        _filterChats(chatState.chatList);
      }

      // Check if socket needs reinitialization after hot reload
      _checkSocketReinitialization();
    });
  }

  /// Check if socket listeners need reinitialization after hot reload
  void _checkSocketReinitialization() {
    try {
      final userState = context.read<UserBloc>().state;
      if (userState is UserLoaded) {
        // Force reinitialize socket listener to ensure it's working after hot reload
        context.read<ChatBloc>().forceReinitializeSocketListener(
          userState.user.id,
        );
      }
    } catch (e) {
      print('Error reinitializing socket listener: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _filterChats(List<Map<String, dynamic>> chatList) {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredChats =
          chatList.where((chat) {
            final chatPartner = chat['chatPartner'];
            final name =
                '${chatPartner['firstName'] ?? ''} ${chatPartner['lastName'] ?? ''}'
                    .toLowerCase();
            return name.contains(query);
          }).toList();
    });
  }

  void _archiveChat(int index, List<Map<String, dynamic>> chatList) {
    // TODO: Implement archive functionality with global state
    final chat = chatList[index];
    final String appointmentId = chat['appointmentId'];
    context.read<ChatBloc>().add(ArchiveChat(appointmentId: appointmentId));

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Chat archived')));
  }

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
        // Today - show time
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

    // Use the processed last message data from global context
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
                            appointmentId:
                                chat['appointmentId'] != null &&
                                        chat['appointmentId'] != ''
                                    ? chat['appointmentId']
                                    : null,
                            appointmentSlotId:
                                chat['appointmentSlotId'] != null &&
                                        chat['appointmentSlotId'] != ''
                                    ? chat['appointmentSlotId']
                                    : null,
                          ),
                    ),
                  );
                }
                : null,
        onLongPress: () async {
          final selected = await showMenu(
            context: context,
            position: RelativeRect.fromLTRB(
              size.width * 0.5,
              size.height * 0.3,
              size.width * 0.5,
              size.height * 0.3,
            ),
            items: [
              const PopupMenuItem(
                value: 'archive',
                child: Row(
                  children: [
                    Icon(Icons.archive_outlined, size: 20, color: Colors.grey),
                    SizedBox(width: 8),
                    Text(
                      'Archive Chat',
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
          if (selected == 'archive') {
            final state = context.read<ChatBloc>().state;
            if (state is ChatLoaded) {
              _archiveChat(index, state.chatList);
            }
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
                        if (chat['appointmentId'] != null &&
                            chat['appointmentId'] != '')
                          Row(
                            children: [
                              Text(
                                chat['appointmentNo'] != null
                                    ? 'Appointment # ${chat['appointmentNo']}'
                                    : 'Appointment #  ${chat['appointmentId'].toString().substring(0, 8)}',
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

  Widget _buildActiveChats(List<Map<String, dynamic>> chatList) {
    // Use filteredChats if search is active, otherwise use the chatList
    final chatsToFilter =
        filteredChats.isNotEmpty || searchController.text.isNotEmpty
            ? filteredChats
            : chatList;

    final activeChats =
        chatsToFilter.where((chat) {
          final appointmentStatus = chat['appointment']['status'];
          return appointmentStatus == 'requested' ||
              appointmentStatus == 'negotiated' ||
              appointmentStatus == 'current' ||
              appointmentStatus == 'rescheduled' ||
              appointmentStatus == 'confirmed';
        }).toList();

    if (activeChats.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Active Chats',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
                fontFamily: 'Outfit',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Chats will appear here when\nyour appointments are confirmed',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                fontFamily: 'Outfit',
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8),
      itemCount: activeChats.length,
      itemBuilder: (context, index) {
        final chat = activeChats[index];
        return _buildChatItem(chat, index);
      },
    );
  }

  Widget _buildAllChats(List<Map<String, dynamic>> archivedChats) {
    // Use filteredChats if search is active, otherwise show message if no chats at all
    final chatsToShow =
        filteredChats.isNotEmpty || searchController.text.isNotEmpty
            ? filteredChats
            : (context.read<ChatBloc>().state is ChatLoaded
                ? (context.read<ChatBloc>().state as ChatLoaded).chatList
                : <Map<String, dynamic>>[]);

    if (chatsToShow.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Chats Found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
                fontFamily: 'Outfit',
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(top: 8),
      itemCount: chatsToShow.length + (archivedChats.isNotEmpty ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox.shrink(),
      itemBuilder: (context, index) {
        if (archivedChats.isNotEmpty && index == 0) {
          return Column(
            children: [
              Container(
                color: Colors.grey[100],
                child: ListTile(
                  leading: Icon(
                    Icons.archive_outlined,
                    color: Colors.grey[600],
                    size: 22,
                  ),
                  title: const Text(
                    'Archived Chats',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Outfit',
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    '${archivedChats.length} archived',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  trailing: Icon(Icons.chevron_right, color: Colors.grey[600]),
                  onTap: () async {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (_) => ArchivedChatsScreen(
                              archivedChats: archivedChats,
                            ),
                      ),
                    );
                  },
                ),
              ),
              Divider(height: 1, thickness: 0.5, color: Colors.grey[300]),
            ],
          );
        }
        final adjustedIndex = archivedChats.isNotEmpty ? index - 1 : index;
        final chat = chatsToShow[adjustedIndex];
        return _buildChatItem(chat, adjustedIndex);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        title: const Text(
          'Messages',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<ChatBloc>().add(FetchChatList());
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
          tabs: const [Tab(text: 'Active'), Tab(text: 'All Chats')],
        ),
      ),
      body: BlocConsumer<ChatBloc, ChatState>(
        listener: (context, state) {
          if (state is ChatLoaded) {
            _filterChats(state.chatList);
          }
        },
        builder: (context, state) {
          if (state is ChatLoading) {
            return AwesomeLoader(message: 'Loading chats...');
          } else if (state is ChatError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Oops! Something went wrong',
                    style: TextStyle(
                      color: Colors.red[600],
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.red[500],
                      fontSize: 14,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ChatBloc>().add(FetchChatList());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Try Again',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else if (state is ChatLoaded) {
            return Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(
                    size.width * 0.04,
                    12,
                    size.width * 0.04,
                    8,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: searchController,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search conversations...',
                        hintStyle: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 15,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.grey[600],
                          size: 20,
                        ),
                        suffixIcon:
                            searchController.text.isNotEmpty
                                ? IconButton(
                                  icon: Icon(
                                    Icons.clear,
                                    color: Colors.grey[600],
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    searchController.clear();
                                  },
                                )
                                : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildActiveChats(state.chatList),
                      _buildAllChats(state.archivedChats),
                    ],
                  ),
                ),
              ],
            );
          } else {
            // Initial state - show loading
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.darkGreen),
              ),
            );
          }
        },
      ),
    );
  }
}
