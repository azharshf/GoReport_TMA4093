import 'package:flutter/material.dart';
import 'forgot_password_input_screen.dart';

// Constants
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);

class ForgotPasswordSelectionScreen extends StatelessWidget {
  const ForgotPasswordSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Forgot Password",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kDarkBlue),
              ),
              const SizedBox(height: 10),
              const Text(
                "Select verification method and we will send verification code",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),

              // Email Option
              _buildSelectionCard(
                context,
                icon: Icons.email_outlined,
                title: "Email",
                subtitle: "*******@mail.com",
                isEmail: true,
              ),

              const SizedBox(height: 20),

              // Phone Option
              _buildSelectionCard(
                context,
                icon: Icons.phone_android_outlined,
                title: "Phone Number",
                subtitle: "**** **** 2345",
                isEmail: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isEmail,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ForgotPasswordInputScreen(isEmail: isEmail),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 30, color: kDarkBlue),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kDarkBlue),
                ),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}