import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:super_context_menu/super_context_menu.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/chat_service.dart';
import 'package:leaf_em/services/socket_service.dart';
import 'package:leaf_em/services/push_notification_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/bloc/chat/chat_state.dart';
import 'package:leaf_em/models/chat_message.dart';

class ChatScreen extends StatefulWidget {
  final String receiverFirstName;
  final String receiverLastName;
  final String receiverId;
  final String? receiverImage;
  final String appointmentId;
  final String appointmentSlotId;
  const ChatScreen({
    super.key,

    required this.receiverFirstName,
    required this.receiverLastName,
    required this.receiverId,
    required this.appointmentId,
    required this.appointmentSlotId,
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

  @override
  void initState() {
    super.initState();

    // Set this appointment as the currently active one to suppress notifications
    if (widget.appointmentId != null) {
      PushNotificationService.setCurrentActiveAppointment(widget.appointmentId);
    }

    _loadMessages();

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

    if (senderId == null || widget.appointmentId == null) {
      setState(() {
        _isLoadingMessages = false;
      });
      return;
    }

    // Check if messages are already loaded
    // final chatState = context.read<ChatBloc>().state;
    // if (chatState is ChatLoaded &&
    //     chatState.messages.containsKey(widget.appointmentId!)) {
    //   // Messages already loaded, no need to show loading state
    //   setState(() {
    //     _isLoadingMessages = false;
    //   });
    //   return;
    // }

    setState(() {
      _isLoadingMessages = true;
    });

    // Load messages through ChatBloc
    context.read<ChatBloc>().add(
      LoadChatMessages(
        appointmentId: widget.appointmentId!,
        senderId: senderId,
        receiverId: widget.receiverId,
      ),
    );

    // Don't set loading to false here - let the BlocListener handle it
    // when messages are actually loaded
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    // Trigger send animation
    _sendAnimationController.forward().then((_) {
      _sendAnimationController.reverse();
    });

    if (_editingIndex != null) {
      // Local edit only - update the global message
      final userState = context.read<UserBloc>().state;
      if (userState is UserLoaded && widget.appointmentId != null) {
        final now = TimeOfDay.now();
        final formattedTime = now.format(context);

        final updatedMessage = {
          'sender': 'Me',
          'text': text,
          'time': formattedTime,
          'isMe': true,
          'sender_id': userState.user.id,
          'receiver_id': widget.receiverId,
          'created_at': DateTime.now().toIso8601String(),
        };

        // Add to global messages
        context.read<ChatBloc>().add(
          AddChatMessage(
            appointmentId: widget.appointmentId!,
            message: updatedMessage,
          ),
        );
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

    if (userState is UserLoaded && widget.appointmentId != null) {
      final newMessage = {
        'sender': 'Me',
        'text': text,
        'time': formattedTime,
        'isMe': true,
        'sender_id': userState.user.id,
        'receiver_id': widget.receiverId,
        'created_at': DateTime.now().toIso8601String(),
      };

      // Add to global messages
      context.read<ChatBloc>().add(
        AddChatMessage(
          appointmentId: widget.appointmentId!,
          message: newMessage,
        ),
      );

      // Update global chat list with new message
      context.read<ChatBloc>().add(
        UpdateLastMessage(
          appointmentId: widget.appointmentId!,
          lastMessage: text,
          timestamp: DateTime.now(),
        ),
      );

      // Emit socket event for new message
      final socketService = SocketService();
      if (socketService.socket != null) {
        socketService.socket!.emit('message', {
          'appointmentId': widget.appointmentId,
          'appointmentSlotId': widget.appointmentSlotId,
          'senderId': _senderId,
          'receiverId': widget.receiverId,
          'message': text,
          'timestamp': DateTime.now().toIso8601String(),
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
    Clipboard.setData(ClipboardData(text: text));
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
              setState(() {
                _messages.removeAt(index);
              });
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
            onConfirm: () => _showSnackBar('Message reported'),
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

    if (_messages[index].isMe) {
      items.addAll([
        // MenuAction(
        //   title: 'Edit Message',
        //   image: MenuImage.icon(Icons.edit_rounded),
        //   callback: () => _editMessage(index),
        // ),
        MenuAction(
          title: 'Delete Message',
          image: MenuImage.icon(Icons.delete_rounded),
          callback: () => _deleteMessage(index),
        ),
      ]);
    }

    // items.add(
    //   MenuAction(
    //     title: 'Report Message',
    //     image: MenuImage.icon(Icons.report_rounded),
    //     callback: () => _reportMessage(index),
    //   ),
    // );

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

  Widget _buildDateHeader() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.cream,
                AppColors.neutralBeige.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            _isLoadingMessages ? 'Loading messages...' : 'Today',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 13,
              fontFamily: 'Outfit-SemiBold',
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
          Flexible(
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
                      message.text,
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
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    message.formattedTime,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.gray.withOpacity(0.8),
                    ),
                  ),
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
      extendBodyBehindAppBar: true,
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
          decoration: BoxDecoration(
            color: AppColors.cream,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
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
            _buildUserAvatar(),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.receiverFirstName} ${widget.receiverLastName}',
                    style: TextStyle(
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                      fontSize: 17,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_isUserOnline)
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.lightGreen.withOpacity(0.5),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Online',
                          style: TextStyle(
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.lightGreen,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.flag_outlined,
                color: AppColors.darkGreen,
                size: 20,
              ),
              onPressed: () => _reportChat(),
            ),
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
            if (state is ChatLoaded && widget.appointmentId != null) {
              final rawMessages = state.messages[widget.appointmentId!] ?? [];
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
          },
          child: Column(
            children: [
              _buildDateHeader(),
              Expanded(
                child: BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) {
                    if (state is ChatLoaded && widget.appointmentId != null) {
                      final messages =
                          state.messages[widget.appointmentId!] ?? [];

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
                                      colors: [
                                        AppColors.lightGreen.withOpacity(0.1),
                                        AppColors.mediumGreen.withOpacity(0.05),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.lightGreen.withOpacity(
                                          0.1,
                                        ),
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
                                        Icons.chat_bubble_outline_rounded,
                                        size: 36,
                                        color: AppColors.lightGreen,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 32),
                                Text(
                                  'Start your conversation',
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
                                    'Send a message to ${widget.receiverFirstName} and start chatting about your plant care needs',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Regular',
                                      color: AppColors.gray,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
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
                        child: ListView.builder(
                          controller: _scrollController,
                          physics: BouncingScrollPhysics(),
                          padding: EdgeInsets.only(bottom: 16),
                          itemCount: converted.length,
                          itemBuilder: (context, index) {
                            return _buildMessageBubble(converted[index], index);
                          },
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
