import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Internal App Imports
import 'signup_screen.dart'; 
import 'forgot_password_selection_screen.dart'; 
import '../admin/admin_home_screen.dart'; 
import 'package:go_report/screens/public/public_home_screen.dart';

// ==========================================
//   THEME CONSTANTS
// ==========================================
/// Primary branding color (Neon Green)
const Color primaryGreen = Color(0xFF67E83D); 
/// Dark background/text color
const Color kDarkBlue = Color(0xFF1E1E2C);
/// Light background color for screens
const Color kLightBg = Color(0xFFF8F9FD);
/// Standard grey text color
const Color kGreyText = Color(0xFF9E9E9E);

/// Screen responsible for authenticating existing users.
/// 
/// Features:
/// - Email/Password authentication via Firebase.
/// - Role-based navigation (Admin vs. Public).
/// - Form validation and loading states.
/// - Custom animations for UI elements.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // -- Controllers & Keys --
  /// Global key to validate the form state (email format, empty fields).
  final _formKey = GlobalKey<FormState>(); 
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // -- State Variables --
  bool _isPasswordVisible = false;
  /// Toggles the loading spinner on the button to prevent double-taps.
  bool _isLoading = false; 

  @override
  void dispose() {
    // Dispose controllers to prevent memory leaks
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Handles the core login logic.
  /// 
  /// 1. Validates form input.
  /// 2. Authenticates with Firebase Auth.
  /// 3. Fetches user Role from Firestore.
  /// 4. Navigates to the appropriate Home Screen.
  Future<void> _handleLogin() async {
    // Step 1: Validate Input locally first
    if (!_formKey.currentState!.validate()) return;

    // Step 2: Set Loading State (Disables button, shows spinner)
    setState(() => _isLoading = true);

    try {
      // Step 3: Log in to Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Check mounted before using context across async gaps
      if (!mounted) return;

      // Step 4: Look up the role in Firestore 'users' collection
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        throw "User data not found in database.";
      }

      // Extract role (defaults to public if null, though shouldn't happen)
      String role = userDoc.get('role');

      // Step 5: Navigate based on the role found
      if (mounted) {
        if (role == 'admin') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
            (route) => false, // Remove back stack
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const PublicHomeScreen()),
            (route) => false, // Remove back stack
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase errors for better UX
      String message = "Authentication failed";
      if (e.code == 'user-not-found') message = "No user found for that email.";
      else if (e.code == 'wrong-password') message = "Wrong password provided.";
      else if (e.code == 'invalid-email') message = "The email address is badly formatted.";
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      // Handle generic errors (network issues, parsing errors)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("An error occurred: $e")),
        );
      }
    } finally {
      // Step 6: Stop Loading State regardless of success/failure
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg, 
      // Wrapped in GestureDetector to dismiss keyboard when tapping outside inputs
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Form(
              key: _formKey, // Connects the GlobalKey to the Form
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  
                  // -- Section 1: Header Text --
                  FadeInSlide(
                    delay: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome Back!",
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: kDarkBlue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Sign in to manage your reports and schedule.",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 35),

                  // -- Section 2: Google Sign In (Placeholder) --
                  FadeInSlide(
                    delay: 0.1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                        ]
                      ),
                      child: OutlinedButton(
                        // Disable button while loading
                        onPressed: _isLoading ? null : () {
                          // TODO: Implement Google Sign In logic
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                          backgroundColor: Colors.white,
                          foregroundColor: kDarkBlue,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.g_mobiledata, size: 28, color: kDarkBlue), 
                            const SizedBox(width: 10),
                            Text(
                              "Sign in with Google",
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: kDarkBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // -- Section 3: OR Divider --
                  FadeInSlide(
                    delay: 0.15,
                    child: Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            "OR", 
                            style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.w600)
                          ),
                        ),
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // -- Section 4: Input Fields --
                  FadeInSlide(
                    delay: 0.2,
                    child: Column(
                      children: [
                        // Email Field
                        _buildAdminTextField(
                          controller: _emailController,
                          hint: "Email address",
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!value.contains('@')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          }
                        ),
                        const SizedBox(height: 20),

                        // Password Field
                        _buildAdminTextField(
                          controller: _passwordController,
                          hint: "Password",
                          icon: Icons.lock_outline_rounded,
                          isPassword: true,
                          isPasswordVisible: _isPasswordVisible,
                          onVisibilityToggle: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          }
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // -- Section 5: Forgot Password --
                  FadeInSlide(
                    delay: 0.25,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isLoading ? null : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ForgotPasswordSelectionScreen()),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey[600],
                        ),
                        child: Text(
                          "Forgot Password?",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: kDarkBlue.withOpacity(0.7)
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // -- Section 6: Main Action Button --
                  FadeInSlide(
                    delay: 0.3,
                    child: BouncyBtn(
                      onTap: _isLoading ? () {} : _handleLogin,
                      child: Container(
                        width: double.infinity,
                        height: 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: primaryGreen,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: primaryGreen.withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 6)
                            )
                          ]
                        ),
                        // Shows Spinner if loading, otherwise Text
                        child: _isLoading 
                          ? const SizedBox(
                              height: 24, 
                              width: 24, 
                              child: CircularProgressIndicator(color: kDarkBlue, strokeWidth: 2.5)
                            )
                          : Text(
                              "Sign In",
                              style: GoogleFonts.poppins(
                                color: kDarkBlue,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // -- Section 7: Bottom Navigation Link --
                  FadeInSlide(
                    delay: 0.4,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: _isLoading ? null : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const SignupScreen()),
                            );
                          },
                          child: Text(
                            "Sign Up",
                            style: GoogleFonts.poppins(
                              color: kDarkBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Helper widget to build consistent TextFields with validation support.
  /// 
  /// Uses [TextFormField] internally to allow integration with the [Form] key.
  Widget _buildAdminTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isPasswordVisible = false,
    VoidCallback? onVisibilityToggle,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && !isPasswordVisible,
        keyboardType: keyboardType,
        validator: validator,
        style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey[400], size: 22),
          suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                  color: Colors.grey[400],
                  size: 22,
                ),
                onPressed: onVisibilityToggle,
              )
            : null,
          hintText: hint,
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
          filled: true,
          fillColor: Colors.grey[50], 
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none, 
          ),
          // Specific borders for error states to maintain UI consistency
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
             borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }
}

// ==========================================
//   ANIMATION HELPERS 
// ==========================================

/// A button that scales down slightly when pressed to give physical feedback.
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
  @override 
  void dispose() { _controller.dispose(); super.dispose(); }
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

/// A wrapper widget that animates its child from bottom-up with a fade-in effect.
/// 
/// [delay] determines the staggered entrance timing.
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
        // Calculate delayed value for staggered effect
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