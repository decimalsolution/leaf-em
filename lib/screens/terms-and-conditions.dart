import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class TermsConditions extends StatelessWidget {
  const TermsConditions({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Terms & Conditions'),
        backgroundColor: AppColors.darkGreen,
      ),
      body: Center(child: Text('Terms and Conditions content goes here.')),
    );
  }
}
