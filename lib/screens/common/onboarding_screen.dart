import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_screen.dart'; // IMPORTANT: Imports your Login Screen

// Unified Color Constants
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kGreyBg = Color(0xFFF3F4F6);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  // Content Data
  List<Map<String, String>> contents = [
    {
      "title": "Automate Your Reporting",
      "desc":
          "Leverage AI to instantly turn meeting notes and photos into structured documents.",
      "image": "", // Shows placeholder icon
    },
    {
      "title": "Collaborate in Real-Time",
      "desc":
          "Share reports instantly with your team and edit together seamlessly.",
      "image": "", // Shows placeholder icon
    },
    {
      "title": "Organize Events Easily",
      "desc": "Keep track of all your schedules and tasks in one place.",
      "image": "assets/onboarding_bg.png", // Loads your actual asset
    },
  ];

  // Logic to save "seen" status and navigate
  Future<void> _completeOnboarding(BuildContext context) async {
    // 1. Save the flag so this screen never shows again
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);

    // 2. Navigate to Login
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. TOP BAR (Skip Button)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Only show Skip if not on the last page
                  if (_currentIndex != contents.length - 1)
                    TextButton(
                      onPressed: () => _completeOnboarding(context),
                      child: Text(
                        "Skip",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 2. IMAGE SECTION
            Expanded(
              flex: 5,
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemCount: contents.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: kGreyBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      width: double.infinity,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: contents[index]['image']!.isNotEmpty
                            ? Image.asset(
                                contents[index]['image']!,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                            : Center(
                                child: Icon(
                                  Icons.auto_awesome_motion,
                                  size: 80,
                                  color: Colors.grey[400],
                                ),
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 3. TEXT & CONTROLS SECTION
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    // Animated Dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        contents.length,
                        (index) => buildDot(index, context),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Title & Description (Animated Switcher for smoothness)
                    Expanded(
                      child: Column(
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              contents[_currentIndex]['title']!,
                              key: ValueKey<String>(
                                contents[_currentIndex]['title']!,
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: kDarkBlue,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              contents[_currentIndex]['desc']!,
                              key: ValueKey<String>(
                                contents[_currentIndex]['desc']!,
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom Buttons
                    _currentIndex == contents.length - 1
                        ? SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: () => _completeOnboarding(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kLimeGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                "Get Started",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Back Button
                              _currentIndex > 0
                                  ? IconButton(
                                      onPressed: () {
                                        _controller.previousPage(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeIn,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.arrow_back,
                                        color: Colors.grey,
                                      ),
                                    )
                                  : const SizedBox(width: 48),

                              // Next Button
                              GestureDetector(
                                onTap: () {
                                  _controller.nextPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeIn,
                                  );
                                },
                                child: Container(
                                  height: 60,
                                  width: 60,
                                  decoration: const BoxDecoration(
                                    color: kLimeGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Animated Dot Builder
  AnimatedContainer buildDot(int index, BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 6,
      width: _currentIndex == index ? 25 : 8,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _currentIndex == index ? kLimeGreen : Colors.grey[300],
      ),
    );
  }
}
