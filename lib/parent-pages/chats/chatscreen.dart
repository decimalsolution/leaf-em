import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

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

  void _showMessageOptions(
    BuildContext context,
    int index,
    Offset tapPosition,
  ) async {
    // Calculate position relative to the tap
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        tapPosition,
        tapPosition.translate(0, 40), // Position 40 pixels below the tap
      ),
      Offset.zero & overlay.size,
    );

    final selected = await showMenu<String>(
      context: context,
      position: position,
      items: [
        if (_messages[index]['isMe'])
          PopupMenuItem<String>(
            value: 'edit',
            child: Text(
              'Edit Message',
              style: TextStyle(
                color: AppColors.gray,
                fontFamily: 'Outfit-Bold',
                fontSize: 12,
              ),
            ),
          ),
        if (_messages[index]['isMe'])
          PopupMenuItem<String>(
            value: 'delete',
            child: Text(
              'Delete Message',
              style: TextStyle(
                color: AppColors.gray,
                fontFamily: 'Outfit-Bold',
                fontSize: 12,
              ),
            ),
          ),
        if (_messages[index]['isMe'])
          PopupMenuItem<String>(
            value: 'report',
            child: Text(
              'Report Message',
              style: TextStyle(
                color: AppColors.gray,
                fontFamily: 'Outfit-Bold',
                fontSize: 12,
              ),
            ),
          ),
      ],
    );

    if (selected == 'edit') {
      setState(() {
        _textController.text = _messages[index]['text'];
        _editingIndex = index;
      });
    } else if (selected == 'delete') {
      setState(() {
        _deleteMessage(index);
        _messages.removeAt(index);
      });
    }
    if (selected == 'report') {
      _reportMessage(index);
    }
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
            onSelected: (value) {
              if (value == 'report') _reportChat();
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem<String>(
                    value: 'report',
                    child: Text('Report Chat'),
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
                return GestureDetector(
                  onLongPressStart: (details) {
                    _showMessageOptions(context, index, details.globalPosition);
                  },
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
