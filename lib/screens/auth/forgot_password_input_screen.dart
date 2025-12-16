import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'forgot_password_otp_screen.dart';

const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);

class ForgotPasswordInputScreen extends StatelessWidget {
  final bool isEmail; 

  const ForgotPasswordInputScreen({super.key, required this.isEmail});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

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
                child: Text("Reset Password", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: kDarkBlue)),
              ),
              const SizedBox(height: 8),
              FadeInSlide(
                delay: 0.2,
                child: Text(
                  isEmail ? "Enter your email for the verification code." : "Enter your phone for the verification code.",
                  style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[600]),
                ),
              ),
              const SizedBox(height: 40),

              FadeInSlide(
                delay: 0.3,
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]),
                  child: TextField(
                    controller: controller,
                    keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.phone,
                    style: GoogleFonts.poppins(color: kDarkBlue),
                    decoration: InputDecoration(
                      prefixIcon: Icon(isEmail ? Icons.email_outlined : Icons.phone_android_rounded, color: Colors.grey[400]),
                      hintText: isEmail ? "Email Address" : "Phone Number",
                      hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
                      filled: true, fillColor: Colors.grey[50],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              FadeInSlide(
                delay: 0.4,
                child: BouncyBtn(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgotPasswordOTPScreen())),
                  child: Container(
                    width: double.infinity, height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: primaryGreen, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: primaryGreen.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]),
                    child: Text("Send Code", style: GoogleFonts.poppins(color: kDarkBlue, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ... Include FadeInSlide and BouncyBtn classes ...
class BouncyBtn extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const BouncyBtn({super.key, required this.child, required this.onTap});
  @override
  State<BouncyBtn> createState() => _BouncyBtnState();
}
class _BouncyBtnState extends State<BouncyBtn> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 100), lowerBound: 0.0, upperBound: 0.05)..addListener(() { setState(() {}); });
    super.initState();
  }
  @override void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) { _controller.reverse(); widget.onTap(); },
      onTapCancel: () => _controller.reverse(),
      child: Transform.scale(scale: 1 - _controller.value, child: widget.child),
    );
  }
}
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