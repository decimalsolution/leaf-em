import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';

class BottomNavBar extends StatelessWidget {
  final bool isPlantSitter;
  final int selectedIndex;
  final Function(int) onPageChanged;
  final int unreadChatCount;

  const BottomNavBar({
    super.key,
    required this.isPlantSitter,
    required this.selectedIndex,
    required this.onPageChanged,
    this.unreadChatCount = 0,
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
    'Appts.',
    'Plants',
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
    'Appts.',
    'Wallet',
    'Chats',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final navIcons = isPlantSitter ? sitterIcons : parentIcons;
    final navLabels = isPlantSitter ? sitterLabels : parentLabels;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: size.width * 0.04),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey[50]!],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: AppColors.coral.withOpacity(0.08),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: size.height * 0.09,
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.01,
            vertical: size.height * 0.005,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navIcons.length, (index) {
              bool isSelected = selectedIndex == index;
              return Expanded(
                child: _NavItem(
                  icon: navIcons[index],
                  label: navLabels[index],
                  isSelected: isSelected,
                  onTap: () => onPageChanged(index),
                  size: size,
                  badgeCount: index == 3 ? unreadChatCount : 0,
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Size size;
  final int badgeCount;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.size,
    this.badgeCount = 0,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    if (widget.isSelected) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(_NavItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.translucent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOutCubic,
        margin: EdgeInsets.symmetric(horizontal: widget.size.width * 0.005),
        padding: EdgeInsets.symmetric(
          horizontal: widget.size.width * 0.015,
          vertical: widget.size.height * 0.006,
        ),
        decoration: BoxDecoration(
          color:
              widget.isSelected
                  ? AppColors.coral.withOpacity(0.15)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border:
              widget.isSelected
                  ? Border.all(
                    color: AppColors.coral.withOpacity(0.3),
                    width: 1.5,
                  )
                  : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: EdgeInsets.all(widget.size.width * 0.008),
                        child: SvgPicture.asset(
                          widget.icon,
                          colorFilter: ColorFilter.mode(
                            widget.isSelected
                                ? AppColors.coral
                                : Colors.grey[600]!,
                            BlendMode.srcIn,
                          ),
                          width:
                              widget.isSelected
                                  ? widget.size.width * 0.06
                                  : widget.size.width * 0.055,
                          height:
                              widget.isSelected
                                  ? widget.size.width * 0.06
                                  : widget.size.width * 0.055,
                        ),
                      ),
                      if (widget.badgeCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: EdgeInsets.all(widget.size.width * 0.004),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                            constraints: BoxConstraints(
                              minWidth: widget.size.width * 0.03,
                              minHeight: widget.size.width * 0.03,
                            ),
                            child: Center(
                              child: Text(
                                widget.badgeCount > 99
                                    ? '99+'
                                    : widget.badgeCount.toString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: widget.size.width * 0.02,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: widget.isSelected ? widget.size.height * 0.02 : 0,
              child: AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: widget.isSelected ? _fadeAnimation.value : 0,
                    child:
                        widget.isSelected
                            ? Text(
                              widget.label,
                              style: TextStyle(
                                color: AppColors.coral,
                                fontSize: widget.size.width * 0.028,
                                fontFamily: 'Outfit-Medium',
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                            : const SizedBox.shrink(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
