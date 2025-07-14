import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class RadiusSliderWidget extends StatelessWidget {
  final double radius;
  final Function(double) onRadiusChanged;
  final double minRadius;
  final double maxRadius;
  final int divisions;
  final String title;

  const RadiusSliderWidget({
    super.key,
    required this.radius,
    required this.onRadiusChanged,
    this.minRadius = 0,
    this.maxRadius = 50,
    this.divisions = 50,
    this.title = 'Service Radius',
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.location_on,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                "$title: ${radius.toStringAsFixed(0)} miles",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6.0,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10.0),
              overlayShape: RoundSliderOverlayShape(overlayRadius: 20.0),
              activeTrackColor: AppColors.lightGreen,
              inactiveTrackColor: AppColors.neutralBeige,
              thumbColor: AppColors.darkGreen,
              overlayColor: AppColors.lightGreen.withOpacity(0.3),
            ),
            child: Slider(
              value: radius.clamp(minRadius, maxRadius),
              min: minRadius,
              max: maxRadius,
              divisions: divisions,
              onChanged: onRadiusChanged,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _buildTickLabels(),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTickLabels() {
    final tickCount = 6;
    final step = (maxRadius - minRadius) / (tickCount - 1);

    return List.generate(tickCount, (index) {
      final value = (minRadius + (step * index)).round();
      return _buildTickLabel(value.toString());
    });
  }

  Widget _buildTickLabel(String value) {
    return Text(
      "$value mi",
      style: TextStyle(
        fontSize: 12,
        color: AppColors.gray,
        fontFamily: 'Outfit-Regular',
      ),
    );
  }
}
