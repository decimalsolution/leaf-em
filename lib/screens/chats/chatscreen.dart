import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:super_context_menu/super_context_menu.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/chat_service.dart';
import 'package:leaf_em/services/socket_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/bloc/chat/chat_state.dart';
import 'package:leaf_em/models/chat_message.dart';

class ChatScreen extends StatefulWidget {
  final User user;
  final String? appointmentId;
  final String? appointmentSlotId;
  const ChatScreen({
    super.key,
    required this.user,
    this.appointmentId,
    this.appointmentSlotId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int? _editingIndex;
  bool _isSending = false;
  bool _isLoadingMessages = false;
  bool _isUserOnline = true;
  String? _senderId;
  List<ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    _loadMessages();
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
    final chatState = context.read<ChatBloc>().state;
    if (chatState is ChatLoaded &&
        chatState.messages.containsKey(widget.appointmentId!)) {
      // Messages already loaded, no need to show loading state
      setState(() {
        _isLoadingMessages = false;
      });
      return;
    }

    setState(() {
      _isLoadingMessages = true;
    });

    // Load messages through ChatBloc
    context.read<ChatBloc>().add(
      LoadChatMessages(
        appointmentId: widget.appointmentId!,
        senderId: senderId,
        receiverId: widget.user.id,
      ),
    );

    // Don't set loading to false here - let the BlocListener handle it
    // when messages are actually loaded
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSending) return;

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
          'receiver_id': widget.user.id,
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

    setState(() {
      _isSending = true;
    });

    final chatService = ChatService();
    final result = await chatService.sendMessage(
      receiverId: widget.user.id,
      message: text,
    );

    setState(() {
      _isSending = false;
    });

    if (result['success'] == true) {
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
          'receiver_id': widget.user.id,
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
            'receiverId': widget.user.id,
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
    } else {
      _showSnackBar(
        result['message'] ?? 'Failed to send message',
        isError: true,
      );
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.coral : AppColors.lightGreen,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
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
          (context) => _buildSimpleDialog(
            title: 'Delete Message',
            content: 'Are you sure you want to delete this message?',
            confirmText: 'Delete',
            onConfirm: () {
              setState(() {
                _messages.removeAt(index);
              });
              _showSnackBar('Message deleted');
            },
            isDestructive: true,
          ),
    );
  }

  void _reportMessage(int index) {
    showDialog(
      context: context,
      builder:
          (context) => _buildSimpleDialog(
            title: 'Report Message',
            content: 'Are you sure you want to report this message?',
            confirmText: 'Report',
            onConfirm: () => _showSnackBar('Message reported'),
          ),
    );
  }

  void _reportChat() {
    showDialog(
      context: context,
      builder:
          (context) => _buildSimpleDialog(
            title: 'Report Chat',
            content: 'Are you sure you want to report this chat?',
            confirmText: 'Report',
            onConfirm: () => _showSnackBar('Chat reported'),
          ),
    );
  }

  Widget _buildSimpleDialog({
    required String title,
    required String content,
    required String confirmText,
    required VoidCallback onConfirm,
    bool isDestructive = false,
  }) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontFamily: 'Outfit-SemiBold',
          color: AppColors.darkGreen,
        ),
      ),
      content: Text(
        content,
        style: TextStyle(
          fontFamily: 'Outfit-Regular',
          fontSize: 14,
          color: AppColors.gray,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: TextStyle(
              fontFamily: 'Outfit-Medium',
              color: AppColors.gray,
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          child: Text(
            confirmText,
            style: TextStyle(
              fontFamily: 'Outfit-Medium',
              color: isDestructive ? AppColors.coral : AppColors.lightGreen,
            ),
          ),
        ),
      ],
    );
  }

  List<MenuElement> _getMessageMenuItems(int index) {
    List<MenuElement> items = [
      MenuAction(
        title: 'Copy Message',
        image: MenuImage.icon(Icons.copy),
        callback: () => _copyMessage(_messages[index].text),
      ),
    ];

    if (_messages[index].isMe) {
      items.addAll([
        MenuAction(
          title: 'Edit Message',
          image: MenuImage.icon(Icons.edit),
          callback: () => _editMessage(index),
        ),
        MenuAction(
          title: 'Delete Message',
          image: MenuImage.icon(Icons.delete),
          callback: () => _deleteMessage(index),
        ),
      ]);
    }

    items.add(
      MenuAction(
        title: 'Report Message',
        image: MenuImage.icon(Icons.report),
        callback: () => _reportMessage(index),
      ),
    );

    return items;
  }

  Widget _buildUserAvatar() {
    return CircleAvatar(
      backgroundImage:
          widget.user.profileImageId != null &&
                  widget.user.profileImageId!.link.isNotEmpty
              ? NetworkImage(widget.user.profileImageId!.link)
              : Image.asset('assets/images/profile.png').image,
      radius: 18,
    );
  }

  Widget _buildDateHeader() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.gray.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _isLoadingMessages ? 'Loading...' : 'Today',
            style: TextStyle(
              color: AppColors.gray,
              fontSize: 12,
              fontFamily: 'Outfit-Medium',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, int index) {
    final isMe = message.isMe;
    return ContextMenuWidget(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Row(
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.lightGreen : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(isMe ? 16 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 16),
                      ),
                      border:
                          isMe
                              ? null
                              : Border.all(
                                color: AppColors.gray.withOpacity(0.2),
                              ),
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        fontSize: 15,
                        color: isMe ? Colors.white : AppColors.darkGreen,
                        fontFamily: 'Outfit-Regular',
                        height: 1.3,
                      ),
                    ),
                  ),
                  SizedBox(height: 4),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      message.formattedTime,
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      menuProvider: (request) {
        return Menu(children: _getMessageMenuItems(index));
      },
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.gray.withOpacity(0.2), width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(20),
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
                            ? 'Edit message...'
                            : 'Type a message...',
                    hintStyle: TextStyle(
                      color: AppColors.gray,
                      fontSize: 15,
                      fontFamily: 'Outfit-Regular',
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  maxLines: 3,
                  minLines: 1,
                ),
              ),
            ),
            SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                shape: BoxShape.circle,
              ),
              child:
                  _isSending
                      ? Container(
                        width: 44,
                        height: 44,
                        padding: EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                          strokeWidth: 2,
                        ),
                      )
                      : IconButton(
                        icon: Icon(
                          _editingIndex != null ? Icons.check : Icons.send,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: _isSending ? null : _sendMessage,
                      ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.darkGreen,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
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
                    '${widget.user.firstName ?? ''} ${widget.user.lastName ?? ''}',
                    style: TextStyle(
                      fontFamily: 'Outfit-SemiBold',
                      color: AppColors.darkGreen,
                      fontSize: 16,
                    ),
                  ),
                  if (_isUserOnline)
                    Text(
                      'Online',
                      style: TextStyle(
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.lightGreen,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: AppColors.darkGreen, size: 20),
            onPressed: () => _reportChat(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Container(height: 0.5, color: AppColors.gray.withOpacity(0.2)),
        ),
      ),
      body: BlocListener<ChatBloc, ChatState>(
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
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: AppColors.lightGreen,
                              strokeWidth: 2,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Loading messages...',
                              style: TextStyle(
                                color: AppColors.gray,
                                fontSize: 16,
                                fontFamily: 'Outfit-Medium',
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    if (messages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: 64,
                              color: AppColors.gray.withOpacity(0.5),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No messages yet',
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Outfit-Medium',
                                color: AppColors.gray,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Start the conversation with ${widget.user.firstName}',
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit-Regular',
                                color: AppColors.gray.withOpacity(0.7),
                              ),
                            ),
                          ],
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
                    return ListView.builder(
                      controller: _scrollController,
                      physics: BouncingScrollPhysics(),
                      itemCount: converted.length,
                      itemBuilder: (context, index) {
                        return _buildMessageBubble(converted[index], index);
                      },
                    );
                  }

                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColors.lightGreen,
                      strokeWidth: 2,
                    ),
                  );
                },
              ),
            ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }
}
