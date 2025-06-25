import 'package:flutter/material.dart';
import 'package:leaf_em/screens/chats/chats.dart';
import 'package:leaf_em/parent-pages/my-plants.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/parent-profile-info.dart';
import 'package:leaf_em/parent-pages/parentprofile.dart';
import 'package:leaf_em/screens/homescreen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointments-parent.dart';
import 'package:leaf_em/sitter-pages/appointment-sitter.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/sitter-pages/wallet.dart';
import 'package:leaf_em/widgets/bottom-navigation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_state.dart';

class MainScreen extends StatefulWidget {
  final String userType;
  final int? initialIndex;
  const MainScreen({super.key, required this.userType, this.initialIndex});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _selectedIndex;
  late final List<Widget> _parentPages;
  late final List<Widget> _sitterPages;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();

    _selectedIndex = widget.initialIndex ?? 0;
    final isSitter = widget.userType == "sitter";
    // Set initial user type in BLoC
    context.read<UserTypeBloc>().add(SetUserType(isSitter));
    _initializePages();
    // Wait for the next frame to ensure BLoC state is updated
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _initializing = false;
      });
    });
  }

  void _initializePages() {
    _parentPages = [
      Homescreen(
        onUserTypeChanged: _updateUserType,
        onTabChange: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        initialIsPlantSitter: false,
      ),
      const AppointmentsParent(),
      const MyPlants(),
      const Chats(),
      Parentprofile(userType: widget.userType),
      const ParentProfileInfo(),
    ];

    _sitterPages = [
      Homescreen(
        onUserTypeChanged: _updateUserType,
        onTabChange: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        initialIsPlantSitter: true,
      ),
      AppointmentSitter(),
      Wallet(),
      const Chats(),
      SitterProfile(userType: widget.userType),
    ];
  }

  void _updateUserType(bool isSitter) {
    setState(() {
      _selectedIndex = 0;
    });
    context.read<UserTypeBloc>().add(SetUserType(isSitter));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    if (_initializing) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return BlocBuilder<UserTypeBloc, UserTypeState>(
      builder: (context, state) {
        final currentPages = state.isPlantSitter ? _sitterPages : _parentPages;
        // Listen to ChatBloc for unread conversations count. Using `context.select` ensures
        // the widget rebuilds only when the derived value changes.
        final int unreadChatCount = context.select<ChatBloc, int>((chatBloc) {
          final chatState = chatBloc.state;
          if (chatState is ChatLoaded) {
            return chatState.chatList
                .where((chat) => chat['hasUnreadMessage'] == true)
                .length;
          }
          return 0;
        });
        return Scaffold(
          body: IndexedStack(index: _selectedIndex, children: currentPages),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.only(
              left: size.width * 0.02,
              right: size.width * 0.02,
              bottom: size.height * 0.04,
              top: size.height * 0.02,
            ),
            child: BottomNavBar(
              isPlantSitter: state.isPlantSitter,
              selectedIndex: _selectedIndex,
              unreadChatCount: unreadChatCount,
              onPageChanged: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
            ),
          ),
        );
      },
    );
  }
}
