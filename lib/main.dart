import 'package:flutter/material.dart';
import 'splash_screen.dart'; // Import your splash screen

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Removes the 'Debug' banner
      title: 'GoReport',
      theme: ThemeData(
        // Using a seed color close to your dark theme
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E1E2C)),
        useMaterial3: true,
      ),
      home: SplashScreen(), // Starts the app here
    );
  }
}
