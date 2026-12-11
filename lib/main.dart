import 'package:flutter/material.dart';

import 'screens/main_screen.dart';

void main() {
  runApp(const BadmintonBookingApp());
}

class BadmintonBookingApp extends StatelessWidget {
  const BadmintonBookingApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EXCO Badminton Center',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // This is the theme of your application.
        scaffoldBackgroundColor: const Color(0xFFF5F3EE),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE5A93B),
          primary: const Color(0xFF24272B),
          secondary: const Color(0xFFE5A93B),
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF24272B),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}
