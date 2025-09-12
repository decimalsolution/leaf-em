import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class HeroSection extends StatelessWidget {
  final VoidCallback onDismiss;

  const HeroSection({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightGreen.withOpacity(0.1),
            AppColors.green.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.verified_user_rounded,
                  size: 24,
                  color: AppColors.mediumGreen,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Complete your background check!',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.darkGreen,
                    fontFamily: 'Outfit-Bold',
                    height: 1.2,
                  ),
                ),
              ),
              IconButton(
                onPressed: onDismiss,
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.neutralGray,
                  size: 20,
                ),
                padding: EdgeInsets.all(4),
                constraints: BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            "For everyone's peace of mind, all sitters need to complete a background check. You won't be able to start accepting appointments until this is completed and cleared.",
            style: TextStyle(
              color: AppColors.neutralGray,
              fontSize: 13,
              fontFamily: 'Outfit-Medium',
              height: 1.3,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}
