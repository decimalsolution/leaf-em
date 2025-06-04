import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:super_context_menu/super_context_menu.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/chat_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';

class ChatScreen extends StatefulWidget {
  final User user;
  const ChatScreen({super.key, required this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int? _editingIndex;
  bool _isSending = false;
  bool _isLoadingMessages = false;
  String? _senderId;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() {
      _isLoadingMessages = true;
    });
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
    final chatService = ChatService();
    final result = await chatService.fetchMessages(
      senderId: senderId,
      receiverId: widget.user.id,
    );
    if (result['success'] == true && result['data'] is List) {
      setState(() {
        _messages.clear();
        for (final msg in result['data']) {
          _messages.add({
            'sender':
                msg['sender_id'] == senderId
                    ? 'Me'
                    : widget.user.firstName ?? '',
            'text': msg['message'],
            'time':
                msg['created_at'] != null ? _formatTime(msg['created_at']) : '',
            'isMe': msg['sender_id'] == senderId,
          });
        }
        _isLoadingMessages = false;
      });
    } else {
      setState(() {
        _isLoadingMessages = false;
      });
    }
  }

  String _formatTime(String isoString) {
    try {
      final dt = DateTime.parse(isoString).toLocal();
      final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      final min = dt.minute.toString().padLeft(2, '0');
      return '${hour == 0 ? 12 : hour}:$min $ampm';
    } catch (_) {
      return '';
    }
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSending) return;
    if (_editingIndex != null) {
      // Local edit only
      setState(() {
        _messages[_editingIndex!] = {
          'sender': 'Me',
          'text': text,
          'time': TimeOfDay.now().format(context),
          'isMe': true,
        };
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
      setState(() {
        _messages.add({
          'sender': 'Me',
          'text': text,
          'time': formattedTime,
          'isMe': true,
        });
        _textController.clear();
      });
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Failed to send message')),
      );
    }
  }

  void _copyMessage(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message copied to clipboard'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _editMessage(int index) {
    setState(() {
      _textController.text = _messages[index]['text'];
      _editingIndex = index;
    });
  }

  void _deleteMessage(int index) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Message'),
            content: const Text(
              'Are you sure you want to delete this message?',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _messages.removeAt(index);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Message deleted')),
                  );
                },
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  void _reportMessage(int index) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Report Message'),
            content: const Text(
              'Are you sure you want to report this message?',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Message reported')),
                  );
                },
                child: const Text('Report'),
              ),
            ],
          ),
    );
  }

  void _reportChat() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Report Chat'),
            content: const Text(
              'Are you sure you want to report this chat?',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Chat reported')),
                  );
                },
                child: const Text('Report'),
              ),
            ],
          ),
    );
  }

  List<MenuElement> _getMessageMenuItems(int index) {
    List<MenuElement> items = [
      MenuAction(
        title: 'Copy Message',
        image: MenuImage.icon(Icons.copy),
        callback: () => _copyMessage(_messages[index]['text']),
      ),
    ];

    if (_messages[index]['isMe']) {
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

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.neutralBeige,
      appBar: AppBar(
        titleSpacing: size.width * -0.02,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
            size: size.width * 0.05,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage:
                  widget.user.profileImageId != null &&
                          widget.user.profileImageId!.link.isNotEmpty
                      ? NetworkImage(widget.user.profileImageId!.link)
                      : Image.asset('assets/images/profile.png').image,
              radius: size.width * 0.05,
            ),
            SizedBox(width: size.width * 0.03),
            Text(
              '${widget.user.firstName ?? ''} ${widget.user.lastName ?? ''}',
              style: TextStyle(fontFamily: 'Outfit-Bold', color: Colors.black),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(size.height * 0.01),
          child: Divider(
            color: AppColors.gray,
            thickness: size.height * 0.002,
            indent: size.width * 0.03,
            endIndent: size.width * 0.03,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: Colors.black,
              size: size.width * 0.05,
            ),
            offset: Offset(0, size.width * 0.05 + 12),
            onSelected: (value) {
              if (value == 'report') _reportChat();
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem<String>(
                    value: 'report',
                    child: Text(
                      'Report Chat',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: Column(
        children: [
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: size.width * 0.03),
              child: Text(
                _isLoadingMessages ? 'Loading messages...' : 'Today',
                style: TextStyle(
                  color: AppColors.neutralGray,
                  fontSize: 14,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ),
          Expanded(
            child:
                _isLoadingMessages
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                      controller: _scrollController,
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return ContextMenuWidget(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.03,
                              vertical: size.width * 0.02,
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  _messages[index]['isMe']
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.start,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      _messages[index]['isMe']
                                          ? CrossAxisAlignment.end
                                          : CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(
                                        size.width * 0.03,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            _messages[index]['isMe']
                                                ? AppColors.darkGreen
                                                : AppColors.cream,
                                        borderRadius: BorderRadius.circular(
                                          size.width * 0.02,
                                        ),
                                      ),
                                      child: Text(
                                        _messages[index]['text'],
                                        style: TextStyle(
                                          fontSize: 18,
                                          color:
                                              _messages[index]['isMe']
                                                  ? Colors.white
                                                  : Colors.black,
                                          fontFamily: 'Outfit',
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: size.width * 0.01),
                                    Text(
                                      _messages[index]['time'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'Outfit',
                                        color: AppColors.neutralGray,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          menuProvider: (request) {
                            return Menu(children: _getMessageMenuItems(index));
                          },
                        );
                      },
                    ),
          ),
          Container(
            padding: EdgeInsets.all(size.width * 0.03),
            color: Colors.transparent,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontFamily: 'Outfit-Thin',
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          _editingIndex != null
                              ? 'Edit message...'
                              : 'Type a message...',
                      hintStyle: TextStyle(
                        color: AppColors.gray,
                        fontSize: 18,
                        fontFamily: 'Outfit-Thin',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      fillColor: Colors.grey[200],
                      filled: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.04,
                        vertical: size.height * 0.015,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: size.width * 0.03),
                CircleAvatar(
                  radius: size.width * 0.06,
                  backgroundColor: AppColors.coral,
                  child: Center(
                    child:
                        _isSending
                            ? SizedBox(
                              width: size.width * 0.06,
                              height: size.width * 0.06,
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                                strokeWidth: 2.5,
                              ),
                            )
                            : IconButton(
                              icon: Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                              ),
                              onPressed: _isSending ? null : _sendMessage,
                            ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: size.width * 0.05),
        ],
      ),
    );
  }
}
