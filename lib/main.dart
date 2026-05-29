import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const AnzanApp());
}

class AnzanApp extends StatelessWidget {
  const AnzanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '暗算',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0A0E1A),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
