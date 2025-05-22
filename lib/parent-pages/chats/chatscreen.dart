import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:super_context_menu/super_context_menu.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> _messages = [
    {
      'sender': 'Kirsten',
      'text': 'Do these dates work?',
      'time': '07:07 PM',
      'isMe': false,
    },
    {'sender': 'Me', 'text': 'Yes they do', 'time': '07:08 PM', 'isMe': true},
  ];

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int? _editingIndex;

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final time = TimeOfDay.now().format(context);

    setState(() {
      if (_editingIndex != null) {
        _messages[_editingIndex!] = {
          'sender': 'Me',
          'text': text,
          'time': time,
          'isMe': true,
        };
        _editingIndex = null;
      } else {
        _messages.add({
          'sender': 'Me',
          'text': text,
          'time': time,
          'isMe': true,
        });
      }
      _textController.clear();
    });

    // Scroll to bottom
    Future.delayed(Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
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
              backgroundImage: Image.asset('assets/images/profile.png').image,
              radius: size.width * 0.05,
            ),
            SizedBox(width: size.width * 0.03),
            Text(
              'Sitter Name',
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
                'Today, 07:07 PM',
                style: TextStyle(
                  color: AppColors.neutralGray,
                  fontSize: 14,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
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
                              padding: EdgeInsets.all(size.width * 0.03),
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
                  child: IconButton(
                    icon: Icon(Icons.send_rounded, color: Colors.white),
                    onPressed: _sendMessage,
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
