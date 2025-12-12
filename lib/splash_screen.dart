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
        // Replace with your actual logo asset
        child: Image.asset(
          'assets/logo.png', 
          width: 150, 
          height: 150,
          errorBuilder: (context, error, stackTrace) {
            // Fallback if image isn't added yet
            return Text("GR Logo", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: kLimeGreen));
          },
        ),
      ),
    );
  }
}