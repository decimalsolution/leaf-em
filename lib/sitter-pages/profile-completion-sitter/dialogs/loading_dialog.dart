import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
      ),
    );
  }
}
