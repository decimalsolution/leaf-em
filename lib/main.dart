import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/splash.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        visualDensity: VisualDensity.adaptivePlatformDensity,
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: AppColors.cream,
        fontFamily: 'Unbounded',
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: Colors.green[900],
          selectionColor: Colors.green[700],
          selectionHandleColor: Colors.green[900],
        ),
      ),
      home: SplashScreen(),
    );
  }
}
