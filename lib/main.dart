import 'package:flutter/material.dart';

import 'screens/menu_screen.dart';

void main() => runApp(const MkApp());

class MkApp extends StatelessWidget {
  const MkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mk.js Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A12),
        fontFamily: 'monospace',
      ),
      home: const MenuScreen(),
    );
  }
}
