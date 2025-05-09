import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/splash.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        datePickerTheme: DatePickerThemeData(
          cancelButtonStyle: ButtonStyle(
            foregroundColor: MaterialStateProperty.all(AppColors.darkGreen),
          ),
          confirmButtonStyle: ButtonStyle(
            foregroundColor: MaterialStateProperty.all(AppColors.darkGreen),
          ),
          backgroundColor: AppColors.cream,
          yearStyle: TextStyle(color: AppColors.darkGreen),
          dayStyle: TextStyle(color: AppColors.darkGreen),
          inputDecorationTheme: InputDecorationTheme(
            labelStyle: TextStyle(color: AppColors.darkGreen),
            hintStyle: TextStyle(color: AppColors.darkGreen),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          contentTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontFamily: 'Outfit',
          ),
          actionTextColor: AppColors.cream,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.darkGreen,
          titleSpacing: -screenWidth * 0.03,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
          iconTheme: IconThemeData(color: AppColors.cream),
          actionsIconTheme: IconThemeData(color: AppColors.cream),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: AppColors.cream,
        fontFamily: 'Unbounded',
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColors.mediumGreen,
          selectionColor: AppColors.mediumGreen,
          selectionHandleColor: AppColors.mediumGreen,
        ),
      ),
      home: SplashScreen(),
    );
  }
}
