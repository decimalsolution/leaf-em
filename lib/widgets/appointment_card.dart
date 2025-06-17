import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class AppointmentCard extends StatelessWidget {
  final AppointmentCardData data;

  const AppointmentCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: data.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(data.icon, color: data.color, size: 24),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: data.color,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      data.count,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Outfit-SemiBold',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              data.title,
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 16,
                fontFamily: 'Outfit-SemiBold',
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              data.subtitle,
              style: TextStyle(
                color: AppColors.gray,
                fontSize: 12,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppointmentCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String count;
  final VoidCallback onTap;

  AppointmentCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.count,
    required this.onTap,
  });
}
