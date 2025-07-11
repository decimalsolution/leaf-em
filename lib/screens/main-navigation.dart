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
import 'package:leaf_em/widgets/lazy_page_builder.dart';
import 'package:leaf_em/utils/page_lifecycle_mixin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_state.dart';

class MainScreen extends StatefulWidget {
  final int? initialIndex;
  const MainScreen({super.key, this.initialIndex});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _selectedIndex;
  int? _previousSelectedIndex;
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
    });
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
    _notifyPageInactive(_selectedIndex, !isSitter);
    setState(() {
      _selectedIndex = 0;
      _previousSelectedIndex = null;
    });
    context.read<UserTypeBloc>().add(SetUserType(isSitter));
    // Notify the new home page that it's active
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyPageActive(0, isSitter);
    });
  }

  void _notifyPageActive(int index, bool isPlantSitter) {
    final key = isPlantSitter ? 'sitter_$index' : 'parent_$index';
    final cache = isPlantSitter ? _cachedSitterPages : _cachedParentPages;

    if (cache.containsKey(key)) {
      final widget = cache[key]!;
      _tryNotifyPageLifecycle(widget, true);
    }
  }

  void _notifyPageInactive(int index, bool isPlantSitter) {
    final key = isPlantSitter ? 'sitter_$index' : 'parent_$index';
    final cache = isPlantSitter ? _cachedSitterPages : _cachedParentPages;

    if (cache.containsKey(key)) {
      final widget = cache[key]!;
      _tryNotifyPageLifecycle(widget, false);
    }
  }

  void _tryNotifyPageLifecycle(Widget widget, bool isActive) {
    // Try to find a StatefulWidget that uses PageLifecycleMixin
    if (widget is StatefulWidget) {
      try {
        final element = widget.createElement();
        if (element.state is PageLifecycleMixin) {
          (element.state as PageLifecycleMixin).setPageActive(isActive);
        }
      } catch (e) {
        // Widget might not be mounted yet, ignore
      }
    }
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
          body: IndexedStack(
            index: _selectedIndex,
            children: List.generate(maxTabs, (index) {
              return LazyPageBuilder(
                isActive: _selectedIndex == index,
                builder:
                    () =>
                        state.isPlantSitter
                            ? _getSitterPage(index)
                            : _getParentPage(index),
              );
            }),
          ),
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
                // Notify previous page that it's inactive
                if (_previousSelectedIndex != null) {
                  _notifyPageInactive(
                    _previousSelectedIndex!,
                    state.isPlantSitter,
                  );
                }

                setState(() {
                  _previousSelectedIndex = _selectedIndex;
                  _selectedIndex = index;
                });

                // Notify new page that it's active
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _notifyPageActive(index, state.isPlantSitter);
                });
              },
            ),
          ),
        );
      },
    );
  }
}
