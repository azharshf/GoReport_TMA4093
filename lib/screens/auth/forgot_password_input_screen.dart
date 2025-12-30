import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math'; 
import 'forgot_password_otp_screen.dart';

const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);

class ForgotPasswordInputScreen extends StatefulWidget {
  final bool isEmail; 
  const ForgotPasswordInputScreen({super.key, required this.isEmail});

  @override
  State<ForgotPasswordInputScreen> createState() => _ForgotPasswordInputScreenState();
}

class _ForgotPasswordInputScreenState extends State<ForgotPasswordInputScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  // --- TOP BANNER STATE ---
  bool _showBanner = false;
  String _bannerMsg = "";
  String _bannerTitle = "";
  Color _bannerColor = kDarkBlue;
  IconData _bannerIcon = Icons.info;

  void _handleSendCode() async {
    String input = _controller.text.trim();
    
    // 1. Validation
    if (widget.isEmail) {
      if (input.isEmpty || !input.contains('@')) {
         _triggerTopBanner("Error", "Please enter a valid email address.", Colors.redAccent, Icons.error_outline);
         return;
      }
    } else {
      if (input.isEmpty || input.length < 9) {
         _triggerTopBanner("Error", "Please enter a valid phone number.", Colors.redAccent, Icons.error_outline);
         return;
      }
    }

    setState(() => _isLoading = true);

    // 2. Simulate Delay
    await Future.delayed(const Duration(seconds: 2));

    // 3. Generate Code
    String generatedOTP = (1000 + Random().nextInt(9000)).toString();

    if (!mounted) return;

    // --- 4. SHOW TOP NOTIFICATION ---
    _triggerTopBanner(
      "New Message", 
      "Your verification code is: $generatedOTP", 
      const Color(0xFF2C2C35), // Dark sleek color
      Icons.mark_email_unread_rounded
    );

    // 5. Navigate (Delay slightly so user sees banner first)
    await Future.delayed(const Duration(milliseconds: 500));
    Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => ForgotPasswordOTPScreen(
        contactInfo: input, 
        correctOtp: generatedOTP, 
      ))
    );

    setState(() => _isLoading = false);
  }

  // --- HELPER: TRIGGER ANIMATION ---
  void _triggerTopBanner(String title, String msg, Color color, IconData icon) {
    setState(() {
      _showBanner = true;
      _bannerTitle = title;
      _bannerMsg = msg;
      _bannerColor = color;
      _bannerIcon = icon;
    });

    // Hide after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showBanner = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      body: Stack( // CHANGED TO STACK TO ALLOW OVERLAY
        children: [
          // MAIN CONTENT
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50), // Added space for banner
                  FadeInSlide(delay: 0, child: const BackButton()),
                  const SizedBox(height: 20),
                  FadeInSlide(delay: 0.1, child: Text(widget.isEmail ? "Reset via Email" : "Reset via SMS", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: kDarkBlue))),
                  const SizedBox(height: 8),
                  FadeInSlide(delay: 0.2, child: Text("Enter your registered info to receive a code.", style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[600]))),
                  const SizedBox(height: 40),
                  FadeInSlide(
                    delay: 0.3,
                    child: Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]),
                      child: TextField(
                        controller: _controller,
                        keyboardType: widget.isEmail ? TextInputType.emailAddress : TextInputType.phone,
                        decoration: InputDecoration(
                          prefixIcon: Icon(widget.isEmail ? Icons.email_outlined : Icons.phone_android_rounded, color: Colors.grey),
                          hintText: widget.isEmail ? "Email Address" : "Phone Number",
                          filled: true, fillColor: Colors.grey[50],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  FadeInSlide(
                    delay: 0.4,
                    child: BouncyBtn(
                      onTap: _isLoading ? () {} : _handleSendCode,
                      child: Container(
                        width: double.infinity, height: 58, alignment: Alignment.center,
                        decoration: BoxDecoration(color: primaryGreen, borderRadius: BorderRadius.circular(16)),
                        child: _isLoading 
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: kDarkBlue, strokeWidth: 2))
                          : Text("Send Code", style: GoogleFonts.poppins(color: kDarkBlue, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // --- CUSTOM TOP BANNER WIDGET ---
          AnimatedPositioned(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutBack,
            top: _showBanner ? 50 : -150, // Slide in from top
            left: 20, right: 20,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: _bannerColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: _bannerColor.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))]
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                      child: Icon(_bannerIcon, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_bannerTitle, style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 2),
                          Text(_bannerMsg, style: GoogleFonts.poppins(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ... Keep FadeInSlide & BouncyBtn classes ...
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