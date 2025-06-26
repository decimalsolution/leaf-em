import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/models/user.dart';

class ArchivedChatsScreen extends StatefulWidget {
  final List<User> chats;

  const ArchivedChatsScreen({super.key, required this.chats});

  @override
  State<ArchivedChatsScreen> createState() => _ArchivedChatsScreenState();
}

class _ArchivedChatsScreenState extends State<ArchivedChatsScreen> {
  List<User> get chats => widget.chats;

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
                  final user = chats[index];

                  return GestureDetector(
                    onLongPressStart:
                        (details) => _showUnarchiveOptions(
                          context,
                          index,
                          details.globalPosition,
                        ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage:
                            user.profileImageId != null &&
                                    user.profileImageId!.link.isNotEmpty
                                ? NetworkImage(user.profileImageId!.link)
                                : const AssetImage('assets/images/profile.png')
                                    as ImageProvider,
                      ),
                      title: Text(
                        '${user.firstName ?? ''} ${user.lastName ?? ''}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Outfit',
                          color: Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        user.email ?? '',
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
                            builder:
                                (context) => ChatScreen(
                                  receiverFirstName: user.firstName ?? '',
                                  receiverLastName: user.lastName ?? '',
                                  receiverId: user.id ?? '',
                                  receiverImage:
                                      user.profileImageId?.link ?? '',
                                  appointmentId: '',
                                  appointmentSlotId: '',
                                ),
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
