import 'package:flutter/material.dart';
import 'dart:async';
import 'success_screen.dart'; // We will create this next

// Colors
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);

class VerificationScreen extends StatefulWidget {
  // You might want to pass the email/phone here later
  final String contactInfo; 

  const VerificationScreen({super.key, this.contactInfo = "user@email.com"});

  @override
  _VerificationScreenState createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  // Timer State
  int _secondsRemaining = 30;
  Timer? _timer;
  bool _canResend = false;

  // Controllers for the 4 input boxes
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    setState(() {
      _secondsRemaining = 30;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) controller.dispose();
    for (var node in _focusNodes) node.dispose();
    super.dispose();
  }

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
              // 1. Header
              const Text(
                "Verify Code",
                style: TextStyle(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold, 
                  color: kDarkBlue
                ),
              ),
              const SizedBox(height: 10),
              
              // 2. Subtitle with dynamic email/phone
              RichText(
                text: TextSpan(
                  text: "Please enter the code we just sent to \n",
                  style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                  children: [
                    TextSpan(
                      text: widget.contactInfo,
                      style: const TextStyle(
                        color: kDarkBlue, 
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),

              // 3. OTP Input Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (index) {
                  return SizedBox(
                    width: 60,
                    height: 60,
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1, // Limit to 1 digit
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        counterText: "", // Hides the "0/1" counter
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: kLimeGreen, width: 2),
                        ),
                      ),
                      onChanged: (value) {
                        // Logic to jump to next box
                        if (value.isNotEmpty && index < 3) {
                          _focusNodes[index + 1].requestFocus();
                        } 
                        // Logic to jump back if deleting
                        else if (value.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                      },
                    ),
                  );
                }),
              ),

              const SizedBox(height: 30),

              // 4. Resend Timer
              Center(
                child: _canResend
                    ? TextButton(
                        onPressed: startTimer,
                        child: const Text(
                          "Resend Code",
                          style: TextStyle(color: kLimeGreen, fontWeight: FontWeight.bold),
                        ),
                      )
                    : RichText(
                        text: TextSpan(
                          text: "Resend code in ",
                          style: TextStyle(color: Colors.grey[600]),
                          children: [
                            TextSpan(
                              text: "00:${_secondsRemaining.toString().padLeft(2, '0')}",
                              style: const TextStyle(color: kLimeGreen, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
              ),

              const Spacer(),

              // 5. Continue Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    // Combine all controllers to get the full code
                    String code = _controllers.map((c) => c.text).join();
                    print("Verifying Code: $code");

                    // TODO: Validate code logic here
                    
                    // Navigate to Success Screen
                    Navigator.pushReplacement(
                      context, 
                      MaterialPageRoute(builder: (context) => const SuccessScreen())
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kLimeGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Continue",
                    style: TextStyle(
                      color: Colors.white, 
                      fontSize: 18, 
                      fontWeight: FontWeight.bold
                    ),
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