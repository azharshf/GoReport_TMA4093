import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import '../auth/login_screen.dart'; 

// --- CONSTANTS ---
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kGreyBg = Color(0xFFF3F4F6);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // --- STATE VARIABLES ---
  final PageController _controller = PageController();
  int _currentIndex = 0;

  // --- DATA ---
  final List<Map<String, String>> contents = [
    {
      "title": "Automate Your Reporting",
      "desc": "Leverage AI to instantly turn meeting notes and photos into structured documents.",
      "image": "https://images.unsplash.com/photo-1551288049-bebda4e38f71?q=80&w=800&auto=format&fit=crop", 
    },
    {
      "title": "Collaborate in Real-Time",
      "desc": "Share reports instantly with your team and edit together seamlessly.",
      "image": "https://images.unsplash.com/photo-1600880292203-757bb62b4baf?q=80&w=800&auto=format&fit=crop",
    },
    {
      "title": "Organize Events Easily",
      "desc": "Keep track of all your schedules and tasks in one place.",
      "image": "https://images.unsplash.com/photo-1506784983877-45594efa4cbe?q=80&w=800&auto=format&fit=crop", 
    },
  ];

  // --- LOGIC: FINISH ONBOARDING ---
  Future<void> _completeOnboarding(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true); // Save flag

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
            // 1. TOP BAR (SKIP BUTTON)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_currentIndex != contents.length - 1)
                    TextButton(
                      onPressed: () => _completeOnboarding(context),
                      child: Text(
                        "Skip",
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 2. IMAGE CAROUSEL
            Expanded(
              flex: 5,
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemCount: contents.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: kGreyBg,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          )
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: _buildImage(contents[index]['image']!),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 3. TEXT & CONTROLS
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                child: Column(
                  children: [
                    // Dot Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        contents.length,
                        (index) => _buildDot(index),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Title & Description
                    Expanded(
                      child: Column(
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              contents[_currentIndex]['title']!,
                              key: ValueKey<String>(contents[_currentIndex]['title']!),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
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
                              key: ValueKey<String>(contents[_currentIndex]['desc']!),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey[600],
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Navigation Buttons
                    _currentIndex == contents.length - 1
                        ? SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: () => _completeOnboarding(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kLimeGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                "Get Started",
                                style: GoogleFonts.poppins(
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
                                          duration: const Duration(milliseconds: 300),
                                          curve: Curves.easeIn,
                                        );
                                      },
                                      icon: const Icon(Icons.arrow_back, color: Colors.grey),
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
                                  child: const Icon(Icons.arrow_forward, color: Colors.white, size: 28),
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

  // --- HELPER WIDGETS ---

  Widget _buildImage(String path) {
    if (path.isEmpty) return const Icon(Icons.image, size: 50, color: Colors.grey);
    if (path.startsWith('http')) {
      return Image.network(
        path, 
        fit: BoxFit.cover,
        errorBuilder: (_,__,___) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
      );
    }
    return Image.asset(
      path, 
      fit: BoxFit.cover,
      errorBuilder: (_,__,___) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
    );
  }

  Widget _buildDot(int index) {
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