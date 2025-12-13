import 'package:flutter/material.dart';
import 'dart:async';
import 'onboarding_screen.dart'; // Links to the next screen

// Define Colors locally so this file is self-contained
const Color kLimeGreen = Color(0xFFC0E945);

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to Onboarding after 3 seconds
    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/logo.png',
          width: 150,
          height: 150,
          errorBuilder: (context, error, stackTrace) {
            // Fallback text if the image asset is missing
            return Text(
              "GR",
              style: TextStyle(
                  fontSize: 80, fontWeight: FontWeight.w900, color: kLimeGreen),
            );
          },
        ),
      ),
    );
  }
}
