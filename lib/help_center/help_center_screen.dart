import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'faq_detail_screen.dart';
import 'contact_support_screen.dart';
import 'ai_chat_screen.dart';
import '../services/language_service.dart'; // Ensure this import exists

// --- UNIFIED CONSTANTS ---
const Color primaryGreen = Color(0xFF67E83D); // Matches Admin Home
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);
const Color kWhite = Colors.white;

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  // FAQ Data
  final List<String> _allFAQs = [
    "Get started with GoReport",
    "How to Create a New Report",
    "How to Assign Tasks to Team",
    "Troubleshooting Sync Issues",
    "Change Account Password",
    "Export Reports to PDF/Excel",
    "Invite & Manage Team Members",
    "How to Delete Account",
  ];

  List<String> _foundFAQs = [];
  String _currentSearchTerm = "";

  @override
  void initState() {
    super.initState();
    _foundFAQs = _allFAQs;
  }

  void _runFilter(String enteredKeyword) {
    List<String> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allFAQs;
    } else {
      results = _allFAQs
          .where((item) =>
              item.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _foundFAQs = results;
      _currentSearchTerm = enteredKeyword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      appBar: AppBar(
        backgroundColor: kLightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: kDarkBlue),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Help Center",
          style: GoogleFonts.poppins(
            color: kDarkBlue, 
            fontWeight: FontWeight.bold, 
            fontSize: 18
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. SEARCH BAR
            FadeInSlide(
              delay: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: kWhite,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                  ]
                ),
                child: TextField(
                  onChanged: (value) => _runFilter(value),
                  style: GoogleFonts.poppins(fontSize: 14, color: kDarkBlue),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    hintText: "Search knowledge base...",
                    hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 2. FAQ SECTION
            FadeInSlide(
              delay: 0.1,
              child: Text(
                "Frequently Asked", 
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[500])
              ),
            ),
            const SizedBox(height: 10),

            FadeInSlide(
              delay: 0.2,
              child: _foundFAQs.isNotEmpty
                  ? Container(
                      decoration: BoxDecoration(
                        color: kWhite,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                        ]
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _foundFAQs.length,
                        separatorBuilder: (context, index) => Divider(height: 1, thickness: 1, color: Colors.grey[50], indent: 20, endIndent: 20),
                        itemBuilder: (context, index) => _buildFAQItem(_foundFAQs[index]),
                      ),
                    )
                  : _buildNoResultView(),
            ),

            const SizedBox(height: 30),

            // 3. SUPPORT OPTIONS
            if (_foundFAQs.isNotEmpty || _currentSearchTerm.isEmpty) ...[
              FadeInSlide(
                delay: 0.3,
                child: Text(
                  "Still need help?", 
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[500])
                ),
              ),
              const SizedBox(height: 10),
              
              FadeInSlide(
                delay: 0.4,
                child: Row(
                  children: [
                    // Contact Support Card
                    Expanded(
                      child: _buildSupportCard(
                        icon: Icons.headset_mic_rounded,
                        title: "Contact\nSupport",
                        color: kDarkBlue,
                        iconColor: primaryGreen,
                        textColor: Colors.white,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ContactSupportScreen())),
                      ),
                    ),
                    const SizedBox(width: 15),
                    // AI Chat Card
                    Expanded(
                      child: _buildSupportCard(
                        icon: Icons.auto_awesome_rounded,
                        title: "Ask AI\nAssistant",
                        color: Colors.white,
                        iconColor: kDarkBlue,
                        textColor: kDarkBlue,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AiChatScreen())),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ]
          ],
        ),
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildFAQItem(String title) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => FaqDetailScreen(title: title)));
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFF5F6FA), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.article_outlined, size: 18, color: kDarkBlue),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: kDarkBlue),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[300], size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupportCard({
    required IconData icon, 
    required String title, 
    required Color color, 
    required Color iconColor, 
    required Color textColor,
    required VoidCallback onTap
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: iconColor, size: 28),
            Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: textColor, height: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultView() {
    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 15),
          Text(
            "No Results Found",
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: kDarkBlue),
          ),
          Text(
            "Try different keywords",
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// --- ANIMATION HELPER ---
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
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - delayedValue)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}