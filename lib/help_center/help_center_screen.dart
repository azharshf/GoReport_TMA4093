import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'faq_detail_screen.dart';
import 'contact_support_screen.dart';
import 'ai_chat_screen.dart';

// --- UNIFIED CONSTANTS ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);
const Color kWhite = Colors.white;
const Color kAccentBlue = Color(0xFF4A6CF7);

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  // Category Data
  final List<HelpCategory> _categories = [
    HelpCategory(name: "General", icon: Icons.help_outline_rounded, color: kAccentBlue),
    HelpCategory(name: "Account", icon: Icons.person_outline_rounded, color: primaryGreen),
    HelpCategory(name: "Reports", icon: Icons.description_outlined, color: Color(0xFFFF9F43)),
    HelpCategory(name: "Billing", icon: Icons.payments_outlined, color: Color(0xFF6C5CE7)),
    HelpCategory(name: "Sync", icon: Icons.cloud_sync_outlined, color: Color(0xFF00BCD4)),
    HelpCategory(name: "App", icon: Icons.phone_iphone_rounded, color: Color(0xFFE91E63)),
  ];
  
  int _selectedCategoryIndex = 0;

  // FAQ Data with Categories AND Real Answers
  final List<FAQItem> _allFAQs = [
    FAQItem(
      question: "How to Create a New Report",
      category: "Reports",
      answer: "To start a new inspection or report:\n\n1. Go to the **Dashboard** tab.\n2. Tap the floating **Green (+) Button** in the bottom right corner.\n3. Select the appropriate **Template** (e.g., Daily Site Log, Safety Inspection).\n4. Fill in the required fields. You can attach photos by tapping the camera icon.\n5. Once finished, tap **Submit** to sync immediately, or **Save Draft** to edit later.",
      icon: Icons.add_circle_outline_rounded,
    ),
    FAQItem(
      question: "How to Assign Tasks to Team",
      category: "General",
      answer: "You can assign tasks directly from a report:\n\n1. Open the specific Report.\n2. Scroll to the **Action Items** section.\n3. Tap **Add Assignee** and select a team member from the list.\n4. Set a due date and priority level.\n\nThe team member will receive a push notification immediately.",
      icon: Icons.assignment_turned_in_rounded,
    ),
    FAQItem(
      question: "Troubleshooting Sync Issues",
      category: "Sync",
      answer: "If your data isn't appearing on the web portal:\n\n1. **Check Connectivity:** Ensure you have an active internet connection (WiFi or 4G).\n2. **Force Sync:** Pull down on the home screen list to trigger a manual refresh.\n3. **Pending Uploads:** Look for the 'Cloud' icon. If it is yellow, data is queued locally. Do not uninstall the app while items are pending.",
      icon: Icons.sync_problem_rounded,
    ),
    FAQItem(
      question: "Change Account Password",
      category: "Account",
      answer: "To update your security credentials:\n\n1. Go to **Settings > Security**.\n2. Tap **Change Password**.\n3. Enter your current password, followed by your new password twice.\n\nNote: Passwords must be at least 8 characters long and include a number.",
      icon: Icons.lock_reset_rounded,
    ),
    FAQItem(
      question: "Export Reports to PDF/Excel",
      category: "Reports",
      answer: "You can export reports for external sharing:\n\n1. Open the completed report history.\n2. Tap the **Share/Export icon** (top right).\n3. Choose **Export as PDF** for a printable version or **Export as CSV** for spreadsheets.\n4. Select your destination (Email, WhatsApp, or Save to Files).",
      icon: Icons.ios_share_rounded,
    ),
    FAQItem(
      question: "Invite & Manage Team Members",
      category: "General",
      answer: "Admins can manage the team via the Settings menu:\n\n1. Navigate to **Settings > Team Management**.\n2. Tap **Invite Member**.\n3. Enter their email address and assign a role (Admin, Editor, or Viewer).\n4. An invitation link will be sent to their email.",
      icon: Icons.group_add_rounded,
    ),
    FAQItem(
      question: "How to Delete Account",
      category: "Account",
      answer: "We're sorry to see you go. To request account deletion:\n\n1. Go to **Settings > Account**.\n2. Scroll to the bottom and tap **Delete Account**.\n3. You will be asked to confirm.\n\nPlease note: This action is permanent and all your generated reports will be archived.",
      icon: Icons.delete_forever_rounded,
    ),
    FAQItem(
      question: "App Performance Issues",
      category: "App",
      answer: "If the app is running slowly or crashing:\n\n1. **Clear Cache:** Go to Settings > Storage > Clear Cache.\n2. **Update:** Ensure you have the latest version from the app store.\n3. **Reinstall:** As a last resort, uninstall and reinstall the app (make sure data is synced first).",
      icon: Icons.speed_rounded,
    ),
  ];

  List<FAQItem> _filteredFAQs = [];
  final TextEditingController _searchController = TextEditingController();
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    _filterFAQs();
  }

  void _filterFAQs() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _showSearchResults = query.isNotEmpty;
      _filteredFAQs = _allFAQs.where((faq) {
        bool matchesQuery = faq.question.toLowerCase().contains(query) ||
            faq.answer.toLowerCase().contains(query) ||
            faq.category.toLowerCase().contains(query);
        bool matchesCategory = _selectedCategoryIndex == 0 ||
            faq.category == _categories[_selectedCategoryIndex].name;
        return matchesQuery && matchesCategory;
      }).toList();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _filterFAQs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      body: SafeArea(
        child: Column(
          children: [
            // --- CUSTOM APP BAR ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 8,
                            spreadRadius: 0.5,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back_ios_new,
                          size: 16, color: kDarkBlue),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    "Help Center",
                    style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: kDarkBlue),
                  ),
                  const Spacer(),
                  // AI Chat Button
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [kAccentBlue, kAccentBlue.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: kAccentBlue.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.smart_toy_rounded,
                          color: Colors.white, size: 20),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AiChatScreen())),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- SEARCH BAR ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => _filterFAQs(),
                  decoration: InputDecoration(
                    hintText: "Search for help topics...",
                    hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                    prefixIcon: Icon(Icons.search_rounded, color: Colors.grey[500]),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_rounded,
                                color: Colors.grey[500], size: 20),
                            onPressed: _clearSearch,
                          )
                        : null,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // --- CATEGORIES ---
            SizedBox(
              height: 52,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = _selectedCategoryIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedCategoryIndex = index);
                      _filterFAQs();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [category.color, category.color.withOpacity(0.8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isSelected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: isSelected
                                ? category.color.withOpacity(0.2)
                                : Colors.grey[200]!),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: category.color.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.05),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            category.icon,
                            size: 16,
                            color: isSelected ? Colors.white : category.color,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            category.name,
                            style: GoogleFonts.poppins(
                              color: isSelected ? Colors.white : kDarkBlue,
                              fontWeight:
                                  isSelected ? FontWeight.w600 : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // --- FAQ LIST HEADER ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _showSearchResults
                        ? "Search Results (${_filteredFAQs.length})"
                        : "Popular Questions",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kDarkBlue,
                    ),
                  ),
                  if (_filteredFAQs.isNotEmpty)
                    Text(
                      "${_filteredFAQs.length} found",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // --- FAQ LIST ---
            Expanded(
              child: _filteredFAQs.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _filteredFAQs.length,
                      itemBuilder: (context, index) {
                        final faq = _filteredFAQs[index];
                        return _buildFAQCard(faq, index);
                      },
                    ),
            ),

            // --- CONTACT SUPPORT BANNER ---
            Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [kDarkBlue, kDarkBlue.withOpacity(0.9)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: kDarkBlue.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.support_agent_rounded,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("Need more help?",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            )),
                        const SizedBox(height: 4),
                        Text("Our support team is available 24/7",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
                            )),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const ContactSupportScreen())),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            foregroundColor: kDarkBlue,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.chat_outlined, size: 16),
                          label: Text("Contact Us",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQCard(FAQItem faq, int index) {
    final categoryColor = _categories
        .firstWhere((cat) => cat.name == faq.category,
            orElse: () => _categories[0])
        .color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FaqDetailScreen(
                title: faq.question,
              ),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[100]!),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(faq.icon, size: 20, color: categoryColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: categoryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              faq.category,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: categoryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        faq.question,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: kDarkBlue,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.arrow_forward_rounded,
                              size: 14, color: categoryColor),
                          const SizedBox(width: 4),
                          Text(
                            "View answer",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: categoryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 50,
                color: Colors.grey[300],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _showSearchResults ? "No results found" : "No FAQs available",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: kDarkBlue,
              ),
            ),
            const SizedBox(height: 12),
            if (_showSearchResults) ...[
              Text(
                "Try searching with different keywords",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[500],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _selectedCategoryIndex = 0;
                    _filterFAQs();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kDarkBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "Clear Search",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Supporting Data Classes
class HelpCategory {
  final String name;
  final IconData icon;
  final Color color;

  HelpCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class FAQItem {
  final String question;
  final String category;
  final String answer;
  final IconData icon;

  FAQItem({
    required this.question,
    required this.category,
    required this.answer,
    required this.icon,
  });
}