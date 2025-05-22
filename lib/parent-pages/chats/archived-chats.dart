import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/chats/chatscreen.dart';

class ArchivedChatsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> chats;

  const ArchivedChatsScreen({super.key, required this.chats});

  @override
  State<ArchivedChatsScreen> createState() => _ArchivedChatsScreenState();
}

class _ArchivedChatsScreenState extends State<ArchivedChatsScreen> {
  List<Map<String, dynamic>> get chats => widget.chats;

  void _showUnarchiveOptions(BuildContext context, int index) async {
    final selectedOption = await showMenu<String>(
      context: context,
      position: const RelativeRect.fromLTRB(200, 300, 100, 100),
      items: [
        const PopupMenuItem<String>(
          value: 'unarchive',
          child: Text('Unarchive'),
        ),
      ],
    );

    if (selectedOption == 'unarchive') {
      final unarchivedChat = chats[index];

      Navigator.pop(context, unarchivedChat);
    }
  }

  @override
  Widget build(BuildContext context) {
    // final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -screenWidth * 0.03,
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
          chats.isEmpty
              ? const Center(child: Text("No archived chats"))
              : ListView.separated(
                itemCount: chats.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  return GestureDetector(
                    onLongPress: () => _showUnarchiveOptions(context, index),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: AssetImage(chat['avatar']),
                      ),
                      title: Text(chat['name']),
                      subtitle: Text(chat['message']),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ChatScreen(),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
    );
  }
}
