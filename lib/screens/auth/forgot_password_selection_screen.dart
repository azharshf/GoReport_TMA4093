import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'forgot_password_input_screen.dart';

const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);

class ForgotPasswordSelectionScreen extends StatelessWidget {
  const ForgotPasswordSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              FadeInSlide(
                delay: 0,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: kDarkBlue),
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(backgroundColor: Colors.white, padding: const EdgeInsets.all(12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                ),
              ),
              const SizedBox(height: 30),
              FadeInSlide(
                delay: 0.1,
                child: Text("Forgot Password", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: kDarkBlue)),
              ),
              const SizedBox(height: 8),
              FadeInSlide(
                delay: 0.2,
                child: Text("Select a method to reset your password.", style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[600])),
              ),
              const SizedBox(height: 40),

              FadeInSlide(
                delay: 0.3,
                child: _buildSelectionCard(
                  context,
                  icon: Icons.email_outlined,
                  title: "Email Address",
                  subtitle: "Send via email",
                  isEmail: true,
                ),
              ),
              const SizedBox(height: 20),
              FadeInSlide(
                delay: 0.4,
                child: _buildSelectionCard(
                  context,
                  icon: Icons.phone_android_rounded,
                  title: "Phone Number",
                  subtitle: "Send via SMS",
                  isEmail: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionCard(BuildContext context, {required IconData icon, required String title, required String subtitle, required bool isEmail}) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ForgotPasswordInputScreen(isEmail: isEmail))),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kLightBg, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, size: 28, color: kDarkBlue),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: kDarkBlue)),
                Text(subtitle, style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 13)),
              ],
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }
}

// ... FadeInSlide Class ...
class FadeInSlide extends StatelessWidget {
  final Widget child;
  final double delay;
  const FadeInSlide({super.key, required this.child, required this.delay});
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        double delayedValue = (value - (delay * 0.2)).clamp(0.0, 1.0);
        delayedValue = (delayedValue * (1 / (1 - (delay * 0.2)))).clamp(0.0, 1.0);
        return Opacity(
          opacity: delayedValue,
          child: Transform.translate(offset: Offset(0, 20 * (1 - delayedValue)), child: child),
        );
      },
      child: child,
    );
  }
}