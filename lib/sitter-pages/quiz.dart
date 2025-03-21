import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class Quiz extends StatelessWidget {
  const Quiz({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => MainScreen(userType: 'sitter'),
              ),
            );
          },
          child: Text(
            'NEXT',
            style: TextStyle(
              color: AppColors.coral,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.coral,
              decorationThickness: 2,
            ),
          ),
        ),
      ),
    );
  }
}
