import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math'; 
import 'package:google_fonts/google_fonts.dart';
import 'new_password_screen.dart';

const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);

class ForgotPasswordOTPScreen extends StatefulWidget {
  final String contactInfo; 
  final String correctOtp; 

  const ForgotPasswordOTPScreen({
    super.key, 
    required this.contactInfo, 
    required this.correctOtp
  });

  @override
  _ForgotPasswordOTPScreenState createState() => _ForgotPasswordOTPScreenState();
}

class _ForgotPasswordOTPScreenState extends State<ForgotPasswordOTPScreen> {
  // Logic State
  late String _currentOtp;
  
  // Resend Timer State
  int _resendSeconds = 30;
  Timer? _resendTimer;
  bool _isResending = false;

  // Lockout State (NEW)
  int _failedAttempts = 0;
  bool _isLockedOut = false;
  int _lockoutSeconds = 60;
  Timer? _lockoutTimer;
  
  // Input State
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  // Banner State
  bool _showBanner = false;
  String _bannerTitle = "";
  String _bannerMsg = "";
  Color _bannerColor = Colors.blue;
  IconData _bannerIcon = Icons.info;

  @override
  void initState() {
    super.initState();
    _currentOtp = widget.correctOtp;
    startResendTimer();
  }

  // --- TIMER 1: RESEND CODE (30s) ---
  void startResendTimer() {
    setState(() => _resendSeconds = 30);
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  // --- TIMER 2: SECURITY LOCKOUT (60s) ---
  void startLockoutTimer() {
    setState(() {
      _isLockedOut = true;
      _lockoutSeconds = 60;
    });
    
    _triggerTopBanner("System Locked", "Too many failed attempts. Please wait 1 minute.", Colors.red.shade800, Icons.lock_clock);

    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lockoutSeconds > 0) {
        setState(() => _lockoutSeconds--);
      } else {
        // Unlock when time is up
        timer.cancel();
        setState(() {
          _isLockedOut = false;
          _failedAttempts = 0; // Reset attempts
        });
        _triggerTopBanner("System Unlocked", "You can try again now.", primaryGreen, Icons.lock_open_rounded);
      }
    });
  }

  Future<void> _handleResend() async {
    if (_resendSeconds > 0 || _isLockedOut) return; // Cannot resend if locked

    setState(() => _isResending = true);
    await Future.delayed(const Duration(seconds: 2));
    String newOtp = (1000 + Random().nextInt(9000)).toString();

    if (!mounted) return;
    setState(() {
      _currentOtp = newOtp; 
      _isResending = false;
      // Note: Resending does NOT reset failed attempts security count, 
      // but you could set _failedAttempts = 0 here if you want to be nicer.
    });
    startResendTimer();

    _triggerTopBanner(
      "New Message", 
      "New code: $newOtp", 
      const Color(0xFF2C2C35),
      Icons.mark_email_unread_rounded
    );
  }

  void _verifyCode() {
    if (_isLockedOut) return; // Stop interaction if locked

    String enteredCode = _controllers.map((c) => c.text).join();

    if (enteredCode.length < 4) {
       _triggerTopBanner("Incomplete", "Please enter all 4 digits.", Colors.orange.shade700, Icons.warning_rounded);
       return;
    }

    if (enteredCode == _currentOtp) {
      // SUCCESS
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const NewPasswordScreen()));
    } else {
      // FAILED ATTEMPT
      setState(() {
        _failedAttempts++;
      });

      // 1. CLEAR INPUTS
      for (var c in _controllers) c.clear();
      _focusNodes[0].requestFocus(); // Jump to first box

      // 2. CHECK ATTEMPTS
      if (_failedAttempts >= 3) {
        startLockoutTimer(); // Trigger 1 min wait
      } else {
        int remaining = 3 - _failedAttempts;
        _triggerTopBanner(
          "Incorrect Code", 
          "Wrong code. $remaining attempts remaining.", 
          Colors.redAccent.shade400, 
          Icons.cancel_outlined
        );
      }
    }
  }

  void _triggerTopBanner(String title, String msg, Color color, IconData icon) {
    setState(() {
      _showBanner = true;
      _bannerTitle = title;
      _bannerMsg = msg;
      _bannerColor = color;
      _bannerIcon = icon;
    });
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showBanner = false);
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _lockoutTimer?.cancel();
    for (var node in _focusNodes) node.dispose();
    for (var c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool canResend = _resendSeconds == 0 && !_isLockedOut;

    return Scaffold(
      backgroundColor: kLightBg,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50), 
                  FadeInSlide(
                    delay: 0,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: kDarkBlue),
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(backgroundColor: Colors.white, padding: const EdgeInsets.all(12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  ),
                  const SizedBox(height: 30),
                  FadeInSlide(delay: 0.1, child: Text("Verify Code", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: kDarkBlue))),
                  const SizedBox(height: 8),
                  FadeInSlide(
                    delay: 0.2,
                    child: RichText(
                      text: TextSpan(
                        text: "Code sent to ",
                        style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[600]),
                        children: [
                          TextSpan(text: widget.contactInfo, style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // OTP INPUTS (Disabled if Locked Out)
                  FadeInSlide(
                    delay: 0.3,
                    child: AbsorbPointer( // Prevents tapping when locked
                      absorbing: _isLockedOut,
                      child: Opacity(
                        opacity: _isLockedOut ? 0.5 : 1.0, // Dim visuals when locked
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(4, (index) {
                            return Container(
                              width: 65, height: 65,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                                border: _isLockedOut ? Border.all(color: Colors.red.shade100) : null,
                              ),
                              child: TextField(
                                controller: _controllers[index],
                                focusNode: _focusNodes[index],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                maxLength: 1,
                                enabled: !_isLockedOut, // Disable logic
                                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: kDarkBlue),
                                decoration: const InputDecoration(counterText: "", border: InputBorder.none),
                                onChanged: (value) {
                                  if (value.isNotEmpty && index < 3) _focusNodes[index + 1].requestFocus();
                                  else if (value.isEmpty && index > 0) _focusNodes[index - 1].requestFocus();
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  
                  // RESEND TIMER OR LOCKOUT MSG
                  FadeInSlide(
                    delay: 0.4,
                    child: Center(
                      child: _isLockedOut 
                        ? Text(
                            "Try again in $_lockoutSeconds seconds",
                            style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold),
                          )
                        : _isResending 
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: primaryGreen))
                          : GestureDetector(
                              onTap: canResend ? _handleResend : null,
                              child: RichText(
                                text: TextSpan(
                                  text: canResend ? "Didn't get code? " : "Resend code in ",
                                  style: GoogleFonts.poppins(color: Colors.grey[500]),
                                  children: [
                                    TextSpan(
                                      text: canResend ? "Resend" : "00:${_resendSeconds.toString().padLeft(2, '0')}", 
                                      style: GoogleFonts.poppins(
                                        color: canResend ? primaryGreen : primaryGreen.withOpacity(0.5), 
                                        fontWeight: FontWeight.bold,
                                        decoration: canResend ? TextDecoration.underline : TextDecoration.none
                                      )
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),
                  
                  const Spacer(),

                  // VERIFY BUTTON (Grey if Locked)
                  FadeInSlide(
                    delay: 0.5,
                    child: BouncyBtn(
                      onTap: _isLockedOut ? () {} : _verifyCode,
                      child: Container(
                        width: double.infinity, height: 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _isLockedOut ? Colors.grey[400] : primaryGreen, 
                          borderRadius: BorderRadius.circular(16), 
                          boxShadow: [BoxShadow(color: (_isLockedOut ? Colors.grey : primaryGreen).withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]
                        ),
                        child: Text(
                          _isLockedOut ? "Locked" : "Verify", 
                          style: GoogleFonts.poppins(color: kDarkBlue, fontSize: 16, fontWeight: FontWeight.bold)
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // --- TOP SLIDING BANNER ---
          AnimatedPositioned(
            duration: const Duration(milliseconds: 500),
            curve: Curves.elasticOut,
            top: _showBanner ? 60 : -150, 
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