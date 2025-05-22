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
      final unarchivedChat = chats[index];
      Navigator.pop(context, unarchivedChat);
    }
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
          chats.isEmpty
              ? const Center(child: Text("No archived chats"))
              : ListView.separated(
                itemCount: chats.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final chat = chats[index];

                  return GestureDetector(
                    onLongPressStart:
                        (details) => _showUnarchiveOptions(
                          context,
                          index,
                          details.globalPosition,
                        ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: AssetImage(chat['avatar']),
                      ),
                      title: Text(
                        chat['name'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Outfit',
                          color: Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        chat['message'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Outfit',
                        ),
                      ),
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
