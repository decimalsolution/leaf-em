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
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/services/app_initializer.dart';

class MainScreen extends StatefulWidget {
  final int? initialIndex;
  const MainScreen({super.key, this.initialIndex});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _selectedIndex;
  final Map<String, Widget> _cachedParentPages = {};
  final Map<String, Widget> _cachedSitterPages = {};
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex ?? 0;

    // Wait for the next frame to ensure BLoC state is updated
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _initializing = false;
      });

      // Check if this is a hot reload and reinitialize socket listeners if needed
      _checkAndReinitializeSocketListeners();
    });
  }

  /// Check if socket listeners need reinitialization (useful after hot reload)
  void _checkAndReinitializeSocketListeners() {
    try {
      // Check if user is loaded and socket listeners might need reinitialization
      final userState = context.read<UserBloc>().state;
      if (userState is UserLoaded) {
        // Force reinitialize socket listeners to ensure they're working after hot reload
        AppInitializer().forceReinitializeSocketListeners(context);
      }
    } catch (e) {
      print('Error checking socket listeners: $e');
    }
  }

  Widget _getParentPage(int index) {
    final key = 'parent_$index';
    if (_cachedParentPages.containsKey(key)) {
      return _cachedParentPages[key]!;
    }

    Widget page;
    switch (index) {
      case 0:
        page = Homescreen(
          onUserTypeChanged: _updateUserType,
          onTabChange: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          initialIsPlantSitter: false,
        );
        break;
      case 1:
        page = const AppointmentsParent();
        break;
      case 2:
        page = const MyPlants();
        break;
      case 3:
        page = const Chats();
        break;
      case 4:
        page = Parentprofile();
        break;
      case 5:
        page = const ParentProfileInfo();
        break;
      default:
        page = Container();
    }

    _cachedParentPages[key] = page;
    return page;
  }

  Widget _getSitterPage(int index) {
    final key = 'sitter_$index';
    if (_cachedSitterPages.containsKey(key)) {
      return _cachedSitterPages[key]!;
    }

    Widget page;
    switch (index) {
      case 0:
        page = Homescreen(
          onUserTypeChanged: _updateUserType,
          onTabChange: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          initialIsPlantSitter: true,
        );
        break;
      case 1:
        page = AppointmentSitter();
        break;
      case 2:
        page = Wallet(showBackChevron: false);
        break;
      case 3:
        page = const Chats();
        break;
      case 4:
        page = SitterProfile();
        break;
      default:
        page = Container();
    }

    _cachedSitterPages[key] = page;
    return page;
  }

  void _updateUserType(bool isSitter) {
    setState(() {
      _selectedIndex = 0;
    });
    context.read<UserTypeBloc>().add(SetUserType(isSitter));
  }

  List<Widget> _buildPages(int maxTabs, bool isPlantSitter) {
    return List.generate(maxTabs, (index) {
      // Only build the current page and leave others empty
      if (_selectedIndex == index) {
        return isPlantSitter ? _getSitterPage(index) : _getParentPage(index);
      }
      return Container();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    if (_initializing) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return BlocBuilder<UserTypeBloc, UserTypeState>(
      builder: (context, state) {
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

        // Get the maximum number of tabs for the current user type
        final maxTabs = state.isPlantSitter ? 5 : 6;

        return Scaffold(
          body: PopScope(
            canPop: false,
            child: IndexedStack(
              index: _selectedIndex,
              children: _buildPages(maxTabs, state.isPlantSitter),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: size.width * 0.02,
                right: size.width * 0.02,
                bottom: size.height * 0.02,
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
          ),
        );
      },
    );
  }
}
