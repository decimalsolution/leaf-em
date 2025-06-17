import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';

class BottomNavBar extends StatelessWidget {
  final bool isPlantSitter;
  final int selectedIndex;
  final Function(int) onPageChanged;

  const BottomNavBar({
    super.key,
    required this.isPlantSitter,
    required this.selectedIndex,
    required this.onPageChanged,
  });

  final List<String> parentIcons = const [
    'assets/icons/home-4-.svg',
    'assets/icons/calendar-date-schedule.svg',
    'assets/icons/plant.svg',
    'assets/icons/chat.svg',
    'assets/icons/user-rounded.svg',
  ];

  final List<String> parentLabels = const [
    'Home',
    'Appointments',
    'My Plants',
    'Chats',
    'Profile',
  ];

  final List<String> sitterIcons = const [
    'assets/icons/home-4-.svg',
    'assets/icons/calendar-date-schedule.svg',
    'assets/icons/wallet.svg',
    'assets/icons/chat.svg',
    'assets/icons/user-rounded.svg',
  ];

  final List<String> sitterLabels = const [
    'Home',
    'Appointments',
    'Wallets',
    'Chats',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final navIcons = isPlantSitter ? sitterIcons : parentIcons;
    final navLabels = isPlantSitter ? sitterLabels : parentLabels;

    return Container(
      height: size.height * 0.09,
      margin: EdgeInsets.only(
        left: size.width * 0.005,
        right: size.width * 0.005,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        boxShadow: const [
          BoxShadow(color: Colors.grey, blurRadius: 10, spreadRadius: 3),
        ],
        color: Colors.grey[200],
        borderRadius: BorderRadius.all(Radius.circular(size.width * 0.03)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(navIcons.length, (index) {
          bool isSelected = selectedIndex == index;
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => onPageChanged(index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  navIcons[index],
                  colorFilter: ColorFilter.mode(
                    isSelected ? AppColors.coral : Colors.black,
                    BlendMode.srcIn,
                  ),
                  width: isSelected ? size.width * 0.08 : size.width * 0.06,
                ),
                if (isSelected)
                  Text(
                    navLabels[index],
                    style: TextStyle(
                      color: AppColors.coral,
                      fontSize: 16,
                      fontFamily: 'Outfit-Light',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
