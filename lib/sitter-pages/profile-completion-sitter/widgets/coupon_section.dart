import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/app-colors.dart';

class CouponSection extends StatelessWidget {
  final TextEditingController couponController;
  final VoidCallback onApplyPressed;

  const CouponSection({
    super.key,
    required this.couponController,
    required this.onApplyPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.yellow.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(
                  'assets/icons/coupon.svg',
                  height: 18,
                  color: AppColors.yellow,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Coupon Code',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),

        // Coupon Input
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.neutralBeige.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: couponController,
                  decoration: InputDecoration(
                    hintText: 'Enter coupon code (optional)',
                    hintStyle: TextStyle(
                      color: AppColors.gray,
                      fontFamily: 'Outfit-Regular',
                      fontSize: 14,
                    ),
                    prefixIcon: Container(
                      padding: EdgeInsets.all(12),
                      child: Icon(
                        Icons.local_offer_rounded,
                        color: AppColors.yellow,
                        size: 20,
                      ),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  style: TextStyle(fontFamily: 'Outfit-Regular', fontSize: 14),
                ),
              ),
              Container(
                margin: EdgeInsets.only(right: 8),
                child: TextButton(
                  onPressed: onApplyPressed,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.yellow.withOpacity(0.1),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Apply',
                    style: TextStyle(
                      color: AppColors.yellow,
                      fontSize: 14,
                      fontFamily: 'Outfit-SemiBold',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
