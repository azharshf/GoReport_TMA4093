import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart'; 
import '../../verification_screen.dart'; // Ensure this exists or point to OTP screen
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- THEME ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isTermsAccepted = false;
  bool _hasMinLength = false;
  bool _hasNumber = false;
  bool _hasSpecialChar = false;

  void _checkPassword(String password) {
    setState(() {
      _hasMinLength = password.length >= 8;
      _hasNumber = password.contains(RegExp(r'[0-9]'));
      _hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
  }

Future<void> _handleSignUp() async {
  try {
    print("DEBUG: Starting Sign Up Process..."); // Tells us if the button works

    UserCredential userCredential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    print("DEBUG: Auth Success! UID: ${userCredential.user!.uid}");

    await FirebaseFirestore.instance
        .collection('users')
        .doc(userCredential.user!.uid)
        .set({
      'uid': userCredential.user!.uid,
      'fullName': _userController.text.trim(),
      'email': _emailController.text.trim(),
      'role': 'public',
      'createdAt': DateTime.now(),
    });

    print("DEBUG: Firestore Success!");

      if (mounted) {
    // We use pushAndRemoveUntil so they can't go "back" to the signup form
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false, 
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Registration successful! Please log in.")),
    );
  }
  } on FirebaseAuthException catch (e) {
    print("DEBUG AUTH ERROR: ${e.code} - ${e.message}"); // SPECIFIC ERROR CODE
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Auth Error: ${e.code}")),
      );
    }
  } catch (e) {
    print("DEBUG GENERAL ERROR: $e"); // ANY OTHER ERROR
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("General Error: $e")),
      );
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      body: SafeArea(
        child: SingleChildScrollView(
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
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                  ),
                ),
              ),
              const SizedBox(height: 30),

              FadeInSlide(
                delay: 0.1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Create Account", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: kDarkBlue)),
                    const SizedBox(height: 8),
                    Text("Sign up to start managing your reports.", style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[600])),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              FadeInSlide(
                delay: 0.2,
                child: Column(
                  children: [
                    _buildTextField(controller: _userController, hint: "Full Name", icon: Icons.person_outline_rounded),
                    const SizedBox(height: 16),
                    _buildTextField(controller: _emailController, hint: "Email Address", icon: Icons.email_outlined),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _passwordController, 
                      hint: "Password", 
                      icon: Icons.lock_outline_rounded,
                      isPassword: true,
                      onChanged: _checkPassword
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              FadeInSlide(
                delay: 0.25,
                child: Column(
                  children: [
                    _buildRuleRow("Minimum 8 characters", _hasMinLength),
                    _buildRuleRow("At least 1 number (0-9)", _hasNumber),
                    _buildRuleRow("At least 1 special character", _hasSpecialChar),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              FadeInSlide(
                delay: 0.3,
                child: Row(
                  children: [
                    SizedBox(
                      width: 24, height: 24,
                      child: Checkbox(
                        activeColor: primaryGreen,
                        checkColor: kDarkBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        value: _isTermsAccepted,
                        onChanged: (val) => setState(() => _isTermsAccepted = val ?? false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: "I agree to the ",
                          style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13),
                          children: [
                            TextSpan(text: "Terms of Service", style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.bold)),
                            const TextSpan(text: " and "),
                            TextSpan(text: "Privacy Policy", style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              FadeInSlide(
                delay: 0.4,
                child: BouncyBtn(
                  onTap: _isTermsAccepted ? _handleSignUp : () {},
                  child: Opacity(
                    opacity: _isTermsAccepted ? 1.0 : 0.5,
                    child: Container(
                      width: double.infinity,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: primaryGreen.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]
                      ),
                      child: Text("Sign Up", style: GoogleFonts.poppins(color: kDarkBlue, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
              FadeInSlide(
                delay: 0.5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Have an account? ", style: GoogleFonts.poppins(color: Colors.grey[600])),
                    GestureDetector(
                      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())), // path, will add firebase for sign in first
                      child: Text("Sign In", style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),// small issues is  how can we know this is admin or public
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword && !_isPasswordVisible,
        onChanged: onChanged,
        style: GoogleFonts.poppins(color: kDarkBlue),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey[400]),
          suffixIcon: isPassword ? IconButton(
            icon: Icon(_isPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: Colors.grey[400]),
            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
          ) : null,
          hintText: hint,
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildRuleRow(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(isMet ? Icons.check_circle_rounded : Icons.circle_outlined, color: isMet ? primaryGreen : Colors.grey[300], size: 18),
          const SizedBox(width: 10),
          Text(text, style: GoogleFonts.poppins(color: isMet ? kDarkBlue : Colors.grey[500], fontSize: 13)),
        ],
      ),
    );
  }
}

// ... Include FadeInSlide and BouncyBtn classes here or import them ...
// (Assuming shared logic for brevity, see login_screen for implementation)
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