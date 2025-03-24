import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class SitterChatScreen extends StatefulWidget {
  const SitterChatScreen({super.key});

  @override
  State<SitterChatScreen> createState() => _SitterChatScreenState();
}

class _SitterChatScreenState extends State<SitterChatScreen> {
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
              'Kirsten',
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
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return Padding(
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
                      hintText: 'Type a message...',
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
                    child: IconButton(
                      icon: Icon(Icons.send_rounded, color: Colors.white),
                      onPressed: () {},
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
