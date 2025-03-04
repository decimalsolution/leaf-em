import 'package:flutter/material.dart';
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
        scaffoldBackgroundColor: Color(0XFFF8F7F2),
        // scaffoldBackgroundColor: Color(0XFFD8E9B5),
        fontFamily: 'Montserrat',
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: Colors.green[800],
          selectionColor: Colors.green[600],
          selectionHandleColor: Colors.green[600],
        ),
      ),
      home: SplashScreen(),
    );
  }
}
