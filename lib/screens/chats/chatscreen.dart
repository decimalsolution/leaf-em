import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/bloc/chat/chat_state.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/chat_message.dart';
import 'package:leaf_em/services/push_notification_service.dart';
import 'package:leaf_em/services/socket_service.dart';
import 'package:super_context_menu/super_context_menu.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';
import 'package:objectid/objectid.dart';
import 'package:leaf_em/utils/content_filter.dart';

class ChatScreen extends StatefulWidget {
  final String receiverFirstName;
  final String receiverLastName;
  final String receiverId;
  final String? receiverImage;
  final String? appointmentId;
  final String? appointmentSlotId;
  const ChatScreen({
    super.key,

    required this.receiverFirstName,
    required this.receiverLastName,
    required this.receiverId,
    this.appointmentId,
    this.appointmentSlotId,
    this.receiverImage,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _sendAnimationController;
  late AnimationController _fadeAnimationController;
  late Animation<double> _sendAnimation;
  late Animation<double> _fadeAnimation;

  int? _editingIndex;
  bool _isLoadingMessages = false;
  bool _isUserOnline = true;
  String? _senderId;
  List<ChatMessage> _messages = [];
  String? _appointmentStatus;
  bool _isChatReadOnly = false;

  @override
  void initState() {
    super.initState();

    // Set this appointment as the currently active one to suppress notifications

    PushNotificationService.setCurrentActiveAppointment(widget.appointmentId);

    _loadMessages();
    _fetchAppointmentStatus();

    // Initialize animations
    _sendAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimationController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );

    _sendAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _sendAnimationController,
        curve: Curves.elasticOut,
      ),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeAnimationController.forward();

    // Mark this chat as read in global state so unread count resets
    if (widget.appointmentId != null) {
      // Use addPostFrameCallback to ensure context is fully mounted
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<ChatBloc>().add(
            MarkMessagesAsRead(appointmentId: widget.appointmentId!),
          );
        }
      });
    }
  }

  Future<void> _loadMessages() async {
    final userState = context.read<UserBloc>().state;
    String? senderId;
    if (userState is UserLoaded) {
      senderId = userState.user.id;
      _senderId = senderId;
    }

    if (senderId == null) {
      setState(() {
        _isLoadingMessages = false;
      });
      return;
    }

    // First, check if we have cached messages and show them immediately
    final currentState = context.read<ChatBloc>().state;
    if (currentState is ChatLoaded) {
      final messageKey = widget.appointmentId ?? widget.receiverId;
      if (currentState.messages.containsKey(messageKey)) {
        final cachedMessages = currentState.messages[messageKey] ?? [];
        final converted =
            cachedMessages
                .map(
                  (m) => ChatMessage.fromJson(m, currentUserId: senderId ?? ''),
                )
                .toList();

        setState(() {
          _messages = converted;
          _isLoadingMessages =
              true; // Keep loading state true as we fetch fresh data
        });
      }
    }

    // Always fetch fresh messages from backend
    if (widget.appointmentId != null && widget.appointmentSlotId != null) {
      // Load messages using appointment info
      context.read<ChatBloc>().add(
        LoadChatMessages(
          appointmentId: widget.appointmentId!,
          appointmentSlotId: widget.appointmentSlotId!,
          senderId: senderId,
          receiverId: widget.receiverId,
          forceRefresh: true, // Indicate this should bypass any caching
        ),
      );
    } else {
      // Load messages using receiver ID for admin/support chat
      context.read<ChatBloc>().add(
        LoadChatMessagesByReceiver(
          senderId: senderId,
          receiverId: widget.receiverId,
          forceRefresh: true, // Indicate this should bypass any caching
        ),
      );
    }
  }

  Future<void> _fetchAppointmentStatus() async {
    if (widget.appointmentId == null || widget.appointmentId!.isEmpty) return;

    final appointmentService = AppointmentService();
    final result = await appointmentService.fetchAppointmentStatus(
      widget.appointmentId!,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      final statusData = result['data'];
      print('statusData: $statusData');
      String? status;
      if (statusData is Map && statusData.containsKey('status')) {
        status = statusData['status'] as String?;
      } else if (statusData is String) {
        status = statusData;
      }

      if (status != null && status != _appointmentStatus) {
        setState(() {
          _appointmentStatus = status;
          final allowedStatuses = [
            'requested',
            'confirmed',
            'current',
            'rescheduled',
            'negotiated',
            // 'completed',
          ];
          _isChatReadOnly = !allowedStatuses.contains(status!.toLowerCase());
        });
      }
    } else {
      // Optionally handle error, but avoid UI disruption
      print('Failed to fetch appointment status: ${result['message']}');
    }
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (_isChatReadOnly) {
      _showSnackBar('Chat disabled for this appointment', isError: true);
      return;
    }
    if (text.isEmpty) return;

    // Trigger send animation
    _sendAnimationController.forward().then((_) {
      _sendAnimationController.reverse();
    });

    if (_editingIndex != null) {
      // Local edit only - update the existing message
      final userState = context.read<UserBloc>().state;
      if (userState is UserLoaded) {
        final messageToEdit = _messages[_editingIndex!];

        String oldMessage = _messages[_editingIndex!].text;
        final messageKey = widget.appointmentId ?? widget.receiverId;

        // Dispatch bloc event to update the message locally
        context.read<ChatBloc>().add(
          ChatMessageUpdated(
            appointmentId: messageKey,
            messageId: messageToEdit.id,
            updatedContent: text,
          ),
        );

        // Emit socket event for edit message
        final socketService = SocketService();
        if (socketService.socket != null) {
          socketService.socket!.emit('updateMessage', {
            'appointmentId': widget.appointmentId,
            'appointmentSlotId': widget.appointmentSlotId,
            'receiverId': widget.receiverId,
            'content': oldMessage,
            'messageId': messageToEdit.id,
            'updatedContent': text,
            'createdAt': messageToEdit.createdAt.toIso8601String(),
            'senderFirstName': userState.user.firstName,
            'senderLastName': userState.user.lastName,
            'receiverFirstName': widget.receiverFirstName,
            'receiverLastName': widget.receiverLastName,
          });
        }
      }

      setState(() {
        _editingIndex = null;
        _textController.clear();
      });
      return;
    }

    final now = TimeOfDay.now();
    final formattedTime = now.format(context);
    final userState = context.read<UserBloc>().state;

    if (userState is UserLoaded) {
      final messageId =
          ObjectId().hexString; // Generate ObjectId for new message
      final newMessage = {
        'id': messageId,
        'sender': 'Me',
        'text': text,
        'time': formattedTime,
        'isMe': true,
        'sender_id': userState.user.id,
        'receiver_id': widget.receiverId,
        'created_at': DateTime.now().toIso8601String(),
        'isDeleted': false,
      };

      final messageKey = widget.appointmentId ?? widget.receiverId;

      // Add to global messages
      context.read<ChatBloc>().add(
        AddChatMessage(appointmentId: messageKey, message: newMessage),
      );

      // Update global chat list with new message only for appointment-based chats
      if (widget.appointmentId != null) {
        context.read<ChatBloc>().add(
          UpdateLastMessage(
            appointmentId: widget.appointmentId!,
            lastMessage: text,
            timestamp: DateTime.now(),
          ),
        );
      }

      // Emit socket event for new message
      final socketService = SocketService();
      if (socketService.socket != null) {
        socketService.socket!.emit('message', {
          'id': messageId, // Include the generated ObjectId
          'appointmentId': widget.appointmentId,
          'appointmentSlotId': widget.appointmentSlotId,
          'senderId': _senderId,
          'receiverId': widget.receiverId,
          'message': text,
          'timestamp': DateTime.now().toIso8601String(),
          'senderFirstName': userState.user.firstName,
          'senderLastName': userState.user.lastName,
          'receiverFirstName': widget.receiverFirstName,
          'receiverLastName': widget.receiverLastName,
        });
      }
    }

    _textController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.coral : AppColors.lightGreen,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 8,
      ),
    );
  }

  void _copyMessage(String text) {
    Clipboard.setData(ClipboardData(text: ContentFilter.filter(text)));
    _showSnackBar('Message copied to clipboard');
  }

  void _editMessage(int index) {
    setState(() {
      _textController.text = _messages[index].text;
      _editingIndex = index;
    });
  }

  void _deleteMessage(int index) {
    showDialog(
      context: context,
      builder:
          (context) => _buildModernDialog(
            title: 'Delete Message',
            content:
                'Are you sure you want to delete this message? This action cannot be undone.',
            confirmText: 'Delete',
            onConfirm: () {
              final messageToDelete = _messages[index];
              final userState = context.read<UserBloc>().state;

              // Emit socket event for delete message
              final socketService = SocketService();
              if (socketService.socket != null && userState is UserLoaded) {
                socketService.socket!.emit('deleteMessage', {
                  'appointmentId': widget.appointmentId,
                  'appointmentSlotId': widget.appointmentSlotId,
                  'receiverId': widget.receiverId,
                  'messageId': messageToDelete.id,
                  'content': messageToDelete.text,
                  'createdAt': messageToDelete.createdAt.toIso8601String(),
                  'senderFirstName': userState.user.firstName,
                  'senderLastName': userState.user.lastName,
                  'receiverFirstName': widget.receiverFirstName,
                  'receiverLastName': widget.receiverLastName,
                });
              }

              final messageKey = widget.appointmentId ?? widget.receiverId;

              // Update local state: mark the message as deleted instead of removing
              context.read<ChatBloc>().add(
                ChatMessageDeleted(
                  appointmentId: messageKey,
                  messageId: messageToDelete.id,
                ),
              );
              _showSnackBar('Message deleted');
            },
            isDestructive: true,
            icon: Icons.delete_outline,
          ),
    );
  }

  void _reportMessage(int index) {
    showDialog(
      context: context,
      builder:
          (context) => _buildModernDialog(
            title: 'Report Message',
            content:
                'Are you sure you want to report this message? Our team will review it.',
            confirmText: 'Report',
            onConfirm: () {
              final messageToReport = _messages[index];

              // Dispatch bloc event to report the message
              context.read<ChatBloc>().add(
                ReportMessage(messageId: messageToReport.id),
              );

              _showSnackBar('Message reported');
            },
            icon: Icons.report_outlined,
          ),
    );
  }

  void _reportChat() {
    showDialog(
      context: context,
      builder:
          (context) => _buildModernDialog(
            title: 'Report Chat',
            content:
                'Are you sure you want to report this conversation? Our team will review it.',
            confirmText: 'Report',
            onConfirm: () => _showSnackBar('Chat reported'),
            icon: Icons.flag_outlined,
          ),
    );
  }

  Color _getStatusColor() {
    if (_appointmentStatus == null) return AppColors.gray;

    switch (_appointmentStatus!.toLowerCase()) {
      case 'confirmed':
      case 'current':
      case 'completed':
        return AppColors.lightGreen;
      case 'requested':
      case 'negotiated':
        return AppColors.mediumGreen;
      case 'cancelled':
      case 'missed':
        return AppColors.coral;
      case 'rescheduled':
        return Colors.orange;
      default:
        return AppColors.gray;
    }
  }

  void _navigateToAppointmentDetails() {
    if (widget.appointmentId == null || widget.appointmentId!.isEmpty) return;

    final userState = context.read<UserBloc>().state;
    String? role;
    if (userState is UserLoaded) {
      role = userState.user.role;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => AppointmentOverview(appointmentId: widget.appointmentId!),
      ),
    );
  }

  Widget _buildModernDialog({
    required String title,
    required String content,
    required String confirmText,
    required VoidCallback onConfirm,
    required IconData icon,
    bool isDestructive = false,
  }) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with gradient background
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    isDestructive
                        ? AppColors.coral.withOpacity(0.1)
                        : AppColors.lightGreen.withOpacity(0.1),
                    isDestructive
                        ? AppColors.coral.withOpacity(0.05)
                        : AppColors.lightGreen.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color:
                          isDestructive
                              ? AppColors.coral
                              : AppColors.lightGreen,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (isDestructive
                                  ? AppColors.coral
                                  : AppColors.lightGreen)
                              .withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 28),
                  ),
                  SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                content,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Outfit-Regular',
                  fontSize: 16,
                  color: AppColors.gray,
                  height: 1.5,
                ),
              ),
            ),

            // Buttons
            Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.grey.shade100,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontFamily: 'Outfit-SemiBold',
                            color: AppColors.gray,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors:
                              isDestructive
                                  ? [
                                    AppColors.coral,
                                    AppColors.coral.withOpacity(0.8),
                                  ]
                                  : [
                                    AppColors.lightGreen,
                                    AppColors.mediumGreen,
                                  ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: (isDestructive
                                    ? AppColors.coral
                                    : AppColors.lightGreen)
                                .withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onConfirm();
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          confirmText,
                          style: TextStyle(
                            fontFamily: 'Outfit-SemiBold',
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<MenuElement> _getMessageMenuItems(int index) {
    List<MenuElement> items = [
      MenuAction(
        title: 'Copy Message',
        image: MenuImage.icon(Icons.copy_rounded),
        callback: () => _copyMessage(_messages[index].text),
      ),
    ];

    if (_messages[index].isMe && !_messages[index].isDeleted) {
      items.addAll([
        MenuAction(
          title: 'Edit Message',
          image: MenuImage.icon(Icons.edit_rounded),
          callback: () => _editMessage(index),
        ),
        MenuAction(
          title: 'Delete Message',
          image: MenuImage.icon(Icons.delete_rounded),
          callback: () => _deleteMessage(index),
        ),
      ]);
    }

    // Only add report option if:
    // 1. Message is not from the current user (isMe is false)
    // 2. Message is not already reported
    if (!_messages[index].isMe && !_messages[index].isReported) {
      items.add(
        MenuAction(
          title: 'Report Message',
          image: MenuImage.icon(Icons.report_rounded),
          callback: () => _reportMessage(index),
        ),
      );
    }

    return items;
  }

  Widget _buildUserAvatar() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightGreen.withOpacity(0.2),
            AppColors.mediumGreen.withOpacity(0.1),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: CircleAvatar(
        backgroundImage:
            widget.receiverImage != null && widget.receiverImage!.isNotEmpty
                ? NetworkImage(widget.receiverImage!)
                : Image.asset('assets/images/profile.png').image,
        radius: 20,
        backgroundColor: Colors.transparent,
      ),
    );
  }

  // Helper method to format date headers
  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else {
      // Format as "Mon, Jan 15" or similar
      return DateFormat('EEE, MMM d').format(date);
    }
  }

  // Helper method to group messages by date
  Map<String, List<ChatMessage>> _groupMessagesByDate(
    List<ChatMessage> messages,
  ) {
    Map<String, List<ChatMessage>> groupedMessages = {};

    for (var message in messages) {
      final dateKey = _formatDateHeader(message.createdAt);
      if (!groupedMessages.containsKey(dateKey)) {
        groupedMessages[dateKey] = [];
      }
      groupedMessages[dateKey]!.add(message);
    }

    return groupedMessages;
  }

  Widget _buildStickyDateHeader(String dateLabel) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4),
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.cream.withOpacity(0.6),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            dateLabel,
            style: TextStyle(
              color: AppColors.gray.withOpacity(0.8),
              fontSize: 11,
              fontFamily: 'Outfit-Medium',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, int index) {
    final isMe = message.isMe;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            Container(
              margin: EdgeInsets.only(right: 8, bottom: 20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: CircleAvatar(
                backgroundImage:
                    widget.receiverImage != null &&
                            widget.receiverImage!.isNotEmpty
                        ? NetworkImage(widget.receiverImage!)
                        : Image.asset('assets/images/profile.png').image,
                radius: 16,
              ),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                ContextMenuWidget(
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient:
                          isMe
                              ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.lightGreen,
                                  AppColors.mediumGreen,
                                ],
                              )
                              : null,
                      color: isMe ? null : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                        bottomLeft: Radius.circular(isMe ? 20 : 6),
                        bottomRight: Radius.circular(isMe ? 6 : 20),
                      ),
                      border:
                          isMe
                              ? null
                              : Border.all(
                                color: AppColors.neutralBeige,
                                width: 1,
                              ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isMe ? 0.15 : 0.08),
                          blurRadius: isMe ? 12 : 8,
                          offset: Offset(0, isMe ? 4 : 2),
                        ),
                      ],
                    ),
                    child: Text(
                      message.censoredText,
                      style: TextStyle(
                        fontSize: 15,
                        color: isMe ? Colors.white : AppColors.darkGreen,
                        fontFamily: 'Outfit-Regular',
                        height: 1.4,
                      ),
                    ),
                  ),
                  menuProvider: (request) {
                    return Menu(children: _getMessageMenuItems(index));
                  },
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message.formattedTime,
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray.withOpacity(0.8),
                      ),
                    ),
                    if (message.isReported && !message.isMe) ...[
                      SizedBox(width: 4),
                      Icon(
                        Icons.report_problem_outlined,
                        size: 12,
                        color: Colors.red.withOpacity(0.7),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Reported',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Outfit-Regular',
                          color: Colors.red.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (isMe) SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    if (_isChatReadOnly) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.neutralBeige, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.gray.withOpacity(0.05),
                    AppColors.gray.withOpacity(0.02),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.gray.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.gray.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.gray.withOpacity(0.7),
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Chat is in read-only mode',
                          style: TextStyle(
                            fontFamily: 'Outfit-SemiBold',
                            color: AppColors.gray,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          _appointmentStatus != null
                              ? 'This appointment is ${_appointmentStatus!.toLowerCase()}'
                              : 'Messaging is disabled for this appointment',
                          style: TextStyle(
                            fontFamily: 'Outfit-Regular',
                            color: AppColors.gray.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.neutralBeige, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.cream,
                          AppColors.neutralBeige.withOpacity(0.5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.neutralBeige,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _textController,
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 15,
                        fontFamily: 'Outfit-Regular',
                      ),
                      decoration: InputDecoration(
                        hintText:
                            _editingIndex != null
                                ? 'Edit your message...'
                                : 'Type a message...',
                        hintStyle: TextStyle(
                          color: AppColors.gray.withOpacity(0.7),
                          fontSize: 15,
                          fontFamily: 'Outfit-Regular',
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      maxLines: 4,
                      minLines: 1,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                AnimatedBuilder(
                  animation: _sendAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_sendAnimation.value * 0.1),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.lightGreen,
                              AppColors.mediumGreen,
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.lightGreen.withOpacity(0.4),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(
                            _editingIndex != null
                                ? Icons.check_rounded
                                : Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: _sendMessage,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Clear the current active appointment when leaving the chat
    PushNotificationService.setCurrentActiveAppointment(null);

    _scrollController.dispose();
    _textController.dispose();
    _sendAnimationController.dispose();
    _fadeAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      // extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.95),
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Colors.white.withOpacity(0.95)],
            ),
          ),
        ),
        leading: Container(
          margin: EdgeInsets.all(8),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.darkGreen,
              size: 18,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Row(
          children: [
            Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.lightGreen.withOpacity(0.15),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildUserAvatar(),
                ),
                if (_isUserOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.lightGreen.withOpacity(0.3),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${widget.receiverFirstName} ${widget.receiverLastName}',
                    style: TextStyle(
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                      fontSize: 16,
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 3),
                  Row(
                    children: [
                      if (_appointmentStatus != null &&
                          _appointmentStatus!.isNotEmpty) ...[
                        Container(
                          height: 6,
                          width: 6,
                          decoration: BoxDecoration(
                            color: _getStatusColor(),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${_appointmentStatus!.substring(0, 1).toUpperCase()}${_appointmentStatus!.substring(1).toLowerCase()} appointment',
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.gray.withOpacity(0.9),
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else if (_isUserOnline) ...[
                        Container(
                          height: 6,
                          width: 6,
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Active now',
                          style: TextStyle(
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.lightGreen,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            padding: EdgeInsets.symmetric(horizontal: 4),
            icon: Icon(
              Icons.event_note_outlined,
              color: AppColors.darkGreen,
              size: 20,
            ),
            onPressed: _navigateToAppointmentDetails,
            constraints: BoxConstraints(minWidth: 40, minHeight: 40),
          ),
          IconButton(
            padding: EdgeInsets.symmetric(horizontal: 4),
            icon: Icon(
              Icons.flag_outlined,
              color: AppColors.darkGreen,
              size: 20,
            ),
            onPressed: _reportChat,
            constraints: BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.neutralBeige.withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: BlocListener<ChatBloc, ChatState>(
          listener: (context, state) {
            if (state is ChatLoaded) {
              final messageKey = widget.appointmentId ?? widget.receiverId;
              if (state.messages.containsKey(messageKey)) {
                final rawMessages = state.messages[messageKey] ?? [];
                // Convert to ChatMessage
                final converted =
                    rawMessages
                        .map(
                          (m) => ChatMessage.fromJson(
                            m,
                            currentUserId: _senderId ?? '',
                          ),
                        )
                        .toList();
                if (converted != _messages) {
                  setState(() {
                    _messages = converted;
                    // Set loading to false when messages are actually loaded
                    _isLoadingMessages = false;
                  });
                  // Auto-scroll to bottom when new message arrives
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_scrollController.hasClients) {
                      _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  });
                }
              }
            }
          },
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) {
                    if (state is ChatLoaded) {
                      final messageKey =
                          widget.appointmentId ?? widget.receiverId;
                      final messages = state.messages[messageKey] ?? [];

                      if (_isLoadingMessages) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.cream,
                                AppColors.neutralBeige.withOpacity(0.3),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.lightGreen.withOpacity(
                                          0.2,
                                        ),
                                        blurRadius: 20,
                                        offset: Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: CircularProgressIndicator(
                                    color: AppColors.lightGreen,
                                    strokeWidth: 3,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Loading your conversation...',
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-SemiBold',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Just a moment please',
                                  style: TextStyle(
                                    color: AppColors.gray,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Regular',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (messages.isEmpty) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.cream,
                                AppColors.neutralBeige.withOpacity(0.3),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors:
                                          _isChatReadOnly
                                              ? [
                                                AppColors.gray.withOpacity(
                                                  0.08,
                                                ),
                                                AppColors.gray.withOpacity(
                                                  0.03,
                                                ),
                                              ]
                                              : [
                                                AppColors.lightGreen
                                                    .withOpacity(0.1),
                                                AppColors.mediumGreen
                                                    .withOpacity(0.05),
                                              ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: (_isChatReadOnly
                                                ? AppColors.gray
                                                : AppColors.lightGreen)
                                            .withOpacity(0.1),
                                        blurRadius: 20,
                                        offset: Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.1,
                                            ),
                                            blurRadius: 15,
                                            offset: Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        _isChatReadOnly
                                            ? Icons.visibility_outlined
                                            : Icons.chat_bubble_outline_rounded,
                                        size: 36,
                                        color:
                                            _isChatReadOnly
                                                ? AppColors.gray
                                                : AppColors.lightGreen,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 32),
                                Text(
                                  _isChatReadOnly
                                      ? 'No conversation history'
                                      : 'Start your conversation',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontFamily: 'Outfit-Bold',
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Container(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width * 0.8,
                                  ),
                                  child: Text(
                                    _isChatReadOnly
                                        ? 'This ${_appointmentStatus?.toLowerCase() ?? 'appointment'} has no chat messages. The conversation is now in read-only mode.'
                                        : 'Send a message to ${widget.receiverFirstName} and start chatting about your plant care needs',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Regular',
                                      color: AppColors.gray,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                                if (_isChatReadOnly) ...[
                                  SizedBox(height: 24),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.gray.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.gray.withOpacity(0.2),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.lock_outline_rounded,
                                          color: AppColors.gray.withOpacity(
                                            0.7,
                                          ),
                                          size: 18,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Read-only mode',
                                          style: TextStyle(
                                            fontFamily: 'Outfit-SemiBold',
                                            color: AppColors.gray.withOpacity(
                                              0.8,
                                            ),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }

                      final converted =
                          messages
                              .map(
                                (m) => ChatMessage.fromJson(
                                  m,
                                  currentUserId: _senderId ?? '',
                                ),
                              )
                              .toList();

                      // Group messages by date
                      final groupedMessages = _groupMessagesByDate(converted);
                      final dateKeys = groupedMessages.keys.toList();

                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.cream,
                              AppColors.neutralBeige.withOpacity(0.3),
                            ],
                          ),
                        ),
                        child: CustomScrollView(
                          controller: _scrollController,
                          physics: BouncingScrollPhysics(),
                          slivers: [
                            ...dateKeys.map((dateKey) {
                              final messagesForDate = groupedMessages[dateKey]!;
                              return SliverStickyHeader(
                                header: _buildStickyDateHeader(dateKey),
                                sliver: SliverList(
                                  delegate: SliverChildBuilderDelegate((
                                    context,
                                    index,
                                  ) {
                                    final globalIndex = converted.indexOf(
                                      messagesForDate[index],
                                    );
                                    return _buildMessageBubble(
                                      messagesForDate[index],
                                      globalIndex,
                                    );
                                  }, childCount: messagesForDate.length),
                                ),
                              );
                            }),
                            // Add some bottom padding to ensure the last message is visible
                            SliverPadding(padding: EdgeInsets.only(bottom: 16)),
                          ],
                        ),
                      );
                    }

                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.cream,
                            AppColors.neutralBeige.withOpacity(0.3),
                          ],
                        ),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.lightGreen,
                          strokeWidth: 3,
                        ),
                      ),
                    );
                  },
                ),
              ),
              _buildMessageInput(),
            ],
          ),
        ),
      ),
    );
  }
}
