import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/chats/archived-chats.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/services/users_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';

class Chats extends StatefulWidget {
  const Chats({super.key});

  @override
  State<Chats> createState() => _ChatsState();
}

class _ChatsState extends State<Chats> {
  List<User> users = [];
  List<User> archivedUsers = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final result = await UsersService().fetchAllUsers();
      if (result['success'] == true && result['data'] != null) {
        final List<dynamic> data = result['data'];
        final userState = context.read<UserBloc>().state;
        String? currentUserId;
        if (userState is UserLoaded) {
          currentUserId = userState.user.id;
        }
        users =
            data
                .map((json) => User.fromJson(json))
                .where((u) => currentUserId == null || u.id != currentUserId)
                .toList();
        setState(() {
          isLoading = false;
        });
      } else {
        setState(() {
          error = result['message'] ?? 'Failed to fetch users';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  void _archiveUser(int index) {
    setState(() {
      archivedUsers.add(users[index]);
      users.removeAt(index);
    });
  }

  void _unarchiveUser(User user) {
    setState(() {
      users.insert(0, user);
      archivedUsers.remove(user);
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
        // actions: [
        //   GestureDetector(
        //     onTap: () {},
        //     child: const Padding(
        //       padding: EdgeInsets.symmetric(horizontal: 16),
        //       child: Text(
        //         'Edit',
        //         style: TextStyle(
        //           color: Colors.white,
        //           fontSize: 16,
        //           fontFamily: 'Outfit',
        //           fontWeight: FontWeight.w600,
        //         ),
        //       ),
        //     ),
        //   ),
        // ],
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
                isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : error != null
                    ? Center(
                      child: Text(
                        error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                    : (users.isEmpty && archivedUsers.isEmpty)
                    ? const Center(
                      child: Text(
                        'No Result Found',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit-Bold',
                        ),
                      ),
                    )
                    : ListView.separated(
                      itemCount:
                          users.length + (archivedUsers.isNotEmpty ? 1 : 0),
                      separatorBuilder:
                          (_, __) =>
                              Divider(color: Colors.grey[300], height: 1),
                      itemBuilder: (context, index) {
                        if (archivedUsers.isNotEmpty && index == 0) {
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
                                          chats: archivedUsers,
                                        ),
                                  ),
                                );
                                if (result != null &&
                                    mounted &&
                                    result is User) {
                                  _unarchiveUser(result);
                                }
                              },
                            ),
                          );
                        }
                        final adjustedIndex =
                            archivedUsers.isNotEmpty ? index - 1 : index;
                        final user = users[adjustedIndex];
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
                              _archiveUser(adjustedIndex);
                            }
                          },
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: size.width * 0.075,
                              backgroundImage:
                                  user.profileImageId != null &&
                                          user.profileImageId!.link.isNotEmpty
                                      ? NetworkImage(user.profileImageId!.link)
                                      : const AssetImage(
                                            'assets/images/profile.png',
                                          )
                                          as ImageProvider,
                            ),
                            title: Text(
                              '${user.firstName ?? ''} ${user.lastName ?? ''}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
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
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(user: user),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
