import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/language_service.dart'; // Keep if using localization
import 'faq_detail_screen.dart';
import 'contact_support_screen.dart';
import 'ai_chat_screen.dart';

const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightGrey = Color(0xFFF8F9FA);
const Color kBorderGrey = Color(0xFFE0E0E0);

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  _HelpCenterScreenState createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  // FAQ Data
  final List<String> _allFAQs = [
    "Get started",
    "How to Create Report",
    "How to Create Task",
    "Troubleshooting Sync Issues",
    "Change Password",
    "Export to PDF",
    "Invite Team Members",
    "Delete Account",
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: kDarkBlue),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Help Center",
          style: GoogleFonts.poppins(
            color: kDarkBlue, 
            fontWeight: FontWeight.w700, 
            fontSize: 20
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Search Bar
            TextField(
              onChanged: (value) => _runFilter(value),
              style: GoogleFonts.poppins(fontSize: 14, color: kDarkBlue),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.black54),
                hintText: "Search the Knowledge Base...",
                hintStyle: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
                filled: true,
                fillColor: kLightGrey, // User-friendly light background
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kLimeGreen, width: 1.5)),
              ),
            ),

            const SizedBox(height: 30),

            // 2. Content Area
            if (_foundFAQs.isNotEmpty)
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _foundFAQs.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) => _buildFAQItem(_foundFAQs[index]),
              )
            else
              _buildNoResultView(),

            // 3. Footer Section (Conditional)
            if (_foundFAQs.isNotEmpty || _currentSearchTerm.isEmpty) ...[
              const SizedBox(height: 30),
              const Divider(color: kBorderGrey, thickness: 1),
              const SizedBox(height: 30),

              // Contact Support
              Text("Get more questions?",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: kDarkBlue)),
              const SizedBox(height: 8),
              Text(
                "You may also send a message to our customer support for further questions or information.",
                style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 20),
              
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  onPressed: () {
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const ContactSupportScreen()));
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: kLimeGreen, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    splashFactory: InkRipple.splashFactory, // Nice touch effect
                  ),
                  child: Text("Get in touch with us",
                      style: GoogleFonts.poppins(
                          color: kDarkBlue, // Using dark blue for better readability
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                ),
              ),

              const SizedBox(height: 30),

              // AI Support
              Text("AI Support Assistant",
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: kDarkBlue)),
              const SizedBox(height: 8),
              Text(
                "We are here to assist you better via online chat.",
                style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const AiChatScreen()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kLimeGreen,
                    foregroundColor: Colors.black, // Ripple color
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_bubble, color: Colors.black, size: 20),
                      const SizedBox(width: 10),
                      Text("Ask AI Helper",
                          style: GoogleFonts.poppins(
                              color: Colors.black, 
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ]
          ],
        ),
      ),
    );
  }

  // --- Components ---

  // User-Friendly List Item with Touch Feedback
  Widget _buildFAQItem(String title) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => FaqDetailScreen(title: title))
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: kDarkBlue
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_right, color: Colors.grey, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  // User-Friendly No Result View
  Widget _buildNoResultView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Image.asset(
              'assets/no_result.png', 
              height: 120,
              errorBuilder: (context, error, stackTrace) => 
                const Icon(Icons.search_off, size: 80, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: GoogleFonts.poppins(fontSize: 16, color: kDarkBlue),
                children: [
                  const TextSpan(
                    text: "No result for ", 
                    style: TextStyle(fontWeight: FontWeight.bold)
                  ),
                  TextSpan(
                    text: '"$_currentSearchTerm"',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold, 
                      color: Colors.black
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Try to enter another keyword that related",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}