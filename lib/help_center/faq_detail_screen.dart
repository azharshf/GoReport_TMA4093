import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/language_service.dart';

const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLimeGreen = Color(0xFFC0E945);
const Color kLightGrey = Color(0xFFF8F9FA);

class FaqDetailScreen extends StatefulWidget {
  final String title;
  const FaqDetailScreen({super.key, required this.title});

  @override
  State<FaqDetailScreen> createState() => _FaqDetailScreenState();
}

class _FaqDetailScreenState extends State<FaqDetailScreen> {
  bool _hasVoted = false;

  void _handleVote(BuildContext context, bool isHelpful) {
    setState(() => _hasVoted = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isHelpful ? "Thanks for feedback!" : "We'll improve this.", style: GoogleFonts.poppins(color: kDarkBlue)),
        backgroundColor: kLimeGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: kDarkBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Visual Header ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kLightGrey,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(color: kLimeGreen, shape: BoxShape.circle),
                          child: const Icon(Icons.article_outlined, color: kDarkBlue),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            widget.title,
                            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: kDarkBlue),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- Content ---
                  Text(
                    "Overview",
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: kDarkBlue),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Here is the detailed explanation for '${widget.title}'. \n\nLorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.",
                    style: GoogleFonts.poppins(fontSize: 15, height: 1.6, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 20),
                  
                  // --- Bullet Points Example ---
                  _buildBulletPoint("Ensure your internet is stable."),
                  _buildBulletPoint("Check for app updates in store."),
                  _buildBulletPoint("Restart the application."),
                ],
              ),
            ),
          ),

          // --- Bottom Feedback ---
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   if (!_hasVoted) ...[
                      Text("Was this helpful?", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: kDarkBlue)),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          _buildVoteButton(Icons.thumb_up_alt_outlined, "Yes", true),
                          const SizedBox(width: 15),
                          _buildVoteButton(Icons.thumb_down_alt_outlined, "No", false),
                        ],
                      ),
                   ] else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle, color: kLimeGreen),
                          const SizedBox(width: 8),
                          Text("Feedback recorded", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: kDarkBlue))
                        ],
                      )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: CircleAvatar(radius: 3, backgroundColor: kLimeGreen),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: GoogleFonts.poppins(color: Colors.grey[700], fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildVoteButton(IconData icon, String label, bool isYes) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: () => _handleVote(context, isYes),
        icon: Icon(icon, size: 18, color: kDarkBlue),
        label: Text(label, style: GoogleFonts.poppins(color: kDarkBlue)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          side: BorderSide(color: Colors.grey.shade300),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}