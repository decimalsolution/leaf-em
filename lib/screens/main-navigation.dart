import 'package:flutter/material.dart';
import 'package:leaf_em/parent-pages/parent-chats.dart';
import 'package:leaf_em/parent-pages/my-plants.dart';
import 'package:leaf_em/parent-pages/parent-profile-pages/parent-profile-info.dart';
import 'package:leaf_em/parent-pages/parentprofile.dart';
import 'package:leaf_em/screens/homescreen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointments-parent.dart';
import 'package:leaf_em/sitter-pages/appointment-sitter.dart';
import 'package:leaf_em/sitter-pages/chats-sitter.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/sitter-pages/wallet.dart';
import 'package:leaf_em/widgets/bottom-navigation.dart';

class MainScreen extends StatefulWidget {
  final String userType;
  final int? initialIndex; // New parameter for initial index
  const MainScreen({super.key, required this.userType, this.initialIndex});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool isPlantSitter = false;
  late int _selectedIndex; // Make it late to initialize in initState

  late final List<Widget> _parentPages;
  late final List<Widget> _sitterPages;

  @override
  void initState() {
    super.initState();
    _selectedIndex =
        widget.initialIndex ?? 0; // Use initialIndex if provided, else 0
    _initializePages();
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
      ParentChats(),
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
      const ChatsSitter(),
      SitterProfile(),
    ];
  }

  void _updateUserType(bool isSitter) {
    setState(() {
      isPlantSitter = isSitter;
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final currentPages = isPlantSitter ? _sitterPages : _parentPages;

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
          isPlantSitter: isPlantSitter,
          selectedIndex: _selectedIndex,
          onPageChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        ),
      ),
    );
  }
}
