import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/chats/archived-chats.dart';
import 'package:leaf_em/parent-pages/chats/chatscreen.dart';

class ParentChats extends StatefulWidget {
  const ParentChats({super.key});

  @override
  State<ParentChats> createState() => _ParentChatsState();
}

class _ParentChatsState extends State<ParentChats> {
  final List<Map<String, dynamic>> chatData = [
    {
      'name': 'Kirsten Michelle',
      'appointmentNo': '104',
      'message': 'Do these dates work?',
      'time': '07:07 PM',
      'unreadCount': 3,
      'avatar': 'assets/images/profile.png',
    },
    {
      'name': 'Danny Galbraith',
      'appointmentNo': '86',
      'message': 'No I need 15',
      'time': '12:21 PM',
      'unreadCount': 0,
      'avatar': 'assets/images/profile.png',
    },
  ];

  List<Map<String, dynamic>> archivedChats = [];
  bool hasChats = true;

  void _archiveChat(int index) {
    setState(() {
      archivedChats.add(chatData[index]);
      chatData.removeAt(index);
      hasChats = chatData.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        title: const Text(
          'Chats',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () {},
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Edit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(size.width * 0.04),
            child: TextField(
              style: const TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontFamily: 'Outfit-Thin',
                fontWeight: FontWeight.w900,
              ),
              decoration: InputDecoration(
                fillColor: Colors.white,
                filled: true,
                hintText: 'Search...',
                hintStyle: TextStyle(
                  color: AppColors.gray,
                  fontSize: 18,
                  fontFamily: 'Outfit-Thin',
                ),
                prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.025),
                  borderSide: BorderSide(
                    color: AppColors.darkGreen,
                    width: size.width * 0.003,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.025),
                  borderSide: BorderSide(
                    color: AppColors.darkGreen,
                    width: size.width * 0.003,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.025),
                  borderSide: BorderSide(
                    color: AppColors.darkGreen,
                    width: size.width * 0.003,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child:
                hasChats || archivedChats.isNotEmpty
                    ? ListView.separated(
                      itemCount:
                          chatData.length + (archivedChats.isNotEmpty ? 1 : 0),
                      separatorBuilder:
                          (_, __) =>
                              Divider(color: Colors.grey[300], height: 1),
                      itemBuilder: (context, index) {
                        if (archivedChats.isNotEmpty && index == 0) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.04,
                            ),
                            child: ListTile(
                              leading: const Icon(
                                Icons.archive,
                                color: Colors.grey,
                              ),
                              title: const Text(
                                'Archived Chats',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Outfit',
                                  fontSize: 16,
                                ),
                              ),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => ArchivedChatsScreen(
                                          chats: archivedChats,
                                        ),
                                  ),
                                );

                                if (result != null && mounted) {
                                  setState(() {
                                    chatData.insert(0, result);
                                    archivedChats.remove(result);
                                    hasChats = true;
                                  });
                                }
                              },
                            ),
                          );
                        }

                        final adjustedIndex =
                            archivedChats.isNotEmpty ? index - 1 : index;
                        final chat = chatData[adjustedIndex];

                        return GestureDetector(
                          onLongPressStart: (details) async {
                            final selected = await showMenu(
                              context: context,
                              position: RelativeRect.fromLTRB(
                                details.globalPosition.dx,
                                details.globalPosition.dy,
                                details.globalPosition.dx,
                                details.globalPosition.dy,
                              ),
                              items: [
                                const PopupMenuItem(
                                  value: 'archive',
                                  child: Text(
                                    'Archive Chat',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            );

                            if (selected == 'archive') {
                              _archiveChat(adjustedIndex);
                            }
                          },
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: size.width * 0.075,
                              backgroundImage: AssetImage(chat['avatar']),
                            ),
                            title: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: 'Outfit',
                                  color: Colors.black,
                                ),
                                children: [
                                  TextSpan(
                                    text: chat['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' Appointment No. ${chat['appointmentNo']}',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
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
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  chat['time'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Outfit',
                                  ),
                                ),
                                if (chat['unreadCount'] > 0)
                                  Container(
                                    margin: EdgeInsets.only(
                                      top: size.width * 0.01,
                                    ),
                                    padding: EdgeInsets.all(size.width * 0.02),
                                    decoration: BoxDecoration(
                                      color: AppColors.coral,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      chat['unreadCount'].toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Outfit',
                                      ),
                                    ),
                                  ),
                              ],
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
                    )
                    : const Center(
                      child: Text(
                        'No Result Found',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}
