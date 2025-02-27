import 'package:flutter/material.dart';
import 'package:leaf_em/screens/welcome-screen.dart';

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
        scaffoldBackgroundColor: Colors.grey[200],
        fontFamily: 'Montserrat',
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: Colors.brown[200],
          selectionColor: Colors.brown[100],
          selectionHandleColor: Colors.brown[200],
        ),
      ),
      home: WelcomeScreen(),
    );
  }
}
