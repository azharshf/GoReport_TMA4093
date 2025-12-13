import 'package:flutter/material.dart';

const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  _HelpCenterScreenState createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  // All FAQ items
  final List<String> _allFAQs = [
    "Get Started",
    "How to Create Report",
    "How to Create Task",
    "Troubleshooting Sync Issues",
    "Change Password",
    "Export to PDF",
    "Invite Team Members",
    "Delete Account",
  ];

  // Filtered list to display
  List<String> _foundFAQs = [];
  String _currentSearchTerm = ""; // To track what user is typing

  @override
  void initState() {
    super.initState();
    _foundFAQs = _allFAQs;
  }

  // Search Logic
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
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Help Center",
          style: TextStyle(color: kDarkBlue, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            TextField(
              onChanged: (value) => _runFilter(value),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                hintText: "Search the knowledge base...",
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // DYNAMIC CONTENT: List OR No Result View
            Expanded(
              child: _foundFAQs.isNotEmpty
                  ? ListView.builder(
                      itemCount: _foundFAQs.length,
                      itemBuilder: (context, index) =>
                          _buildFAQItem(_foundFAQs[index]),
                    )
                  : _buildNoResultView(), // Shows when list is empty
            ),

            // Only show footer if we are NOT in search mode or have results
            if (_foundFAQs.isNotEmpty || _currentSearchTerm.isEmpty) ...[
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
              const Text("Get more questions?",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              const Text(
                "You may also send a message to our customer support for further questions.",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 15),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: kLimeGreen),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("Get in touch with us",
                    style: TextStyle(
                        color: kDarkBlue, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: kLimeGreen,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, color: Colors.black),
                    SizedBox(width: 10),
                    Text("Ask AI Helper",
                        style: TextStyle(
                            color: Colors.black, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  // --- WIDGETS ---

  // 1. FAQ Item
  Widget _buildFAQItem(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.black12))),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
        trailing:
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: () {},
      ),
    );
  }

  // 2. No Result View (Matches your screenshot exactly)
  Widget _buildNoResultView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image
          Image.asset(
            'assets/no_result.png', // Ensure image_247819.png is renamed to this
            height: 150,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.search_off, size: 100, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          
          // "No result for..." Text
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(
                fontSize: 18, 
                color: kDarkBlue, 
                fontFamily: 'Roboto' // Or your app font
              ),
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
          
          const SizedBox(height: 10),
          
          // Subtitle
          const Text(
            "Try to enter another keyword that related",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}