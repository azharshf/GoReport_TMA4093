import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math'; // For PI calculations in charts
import 'package:shimmer/shimmer.dart'; // For loading skeleton effect
import 'package:google_fonts/google_fonts.dart'; // For custom typography
import 'package:intl/intl.dart'; // For date formatting

// --- SCREENS IMPORTS ---
// Ensure these files exist in your project structure
import 'admin_profile_screen.dart';
import 'admin_program_schedule.dart';
import 'admin_notification_screen.dart';
import 'admin_reports_backlog_screen.dart';
import 'admin_create_report_screen.dart';

// --- LOCALIZATION IMPORTS ---
import '../common/change_language_screen.dart';
import '../../services/language_service.dart';

// --- CONSTANTS & THEME ---
// Defining a consistent color palette for the Admin Dashboard
const Color kPrimaryGreen = Color(0xFF67E83D); // Vibrant Green for Primary Actions
const Color kDarkBlue = Color(0xFF1E1E2C);     // Deep Blue for Text/Headers
const Color kCyan = Color(0xFF00BFA5);         // Accent for Secondary Status
const Color kOrange = Color(0xFFFFA726);       // Accent for Alerts/Warnings
const Color kYellow = Color(0xFFFFD54F);       // Accent for Highlights
const Color kLightBg = Color(0xFFF8F9FD);      // Light Grey-Blue for Background

/// The Main Dashboard Screen for the Admin User.
/// Handles navigation between sub-screens (Home, List, Docs, Profile).
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  _AdminHomeScreenState createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen>
    with SingleTickerProviderStateMixin {
  
  // -- State Variables --
  int _selectedIndex = 0; // Tracks the currently active bottom nav tab
  bool _isLoading = true; // Controls the initial skeleton loading state

  // -- Mock Data --
  // A local list representing the database of recent reports.
  // In a real app, this would be fetched from a backend service.
  final List<Map<String, dynamic>> _dashboardReports = [
    {
      "id": "1",
      "title": "Mobile App Design",
      "type": "Project",
      "status": "Published",
      "date": "2025-02-05",
      "downloads": 89,
      "visibility": "Public",
      "isActive": true,
      "isExpanded": false, // Controls card expansion
    },
    {
      "id": "2",
      "title": "UI/UX Research",
      "type": "Progress",
      "status": "Draft",
      "date": "2025-02-01",
      "downloads": 0,
      "visibility": "Private",
      "isActive": false,
      "isExpanded": false,
    },
    {
      "id": "3",
      "title": "Monthly Board",
      "type": "Event",
      "status": "Ongoing",
      "date": "2025-01-28",
      "downloads": 12,
      "visibility": "Team",
      "isActive": true,
      "isExpanded": false,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Simulate a network delay for the skeleton loader to appear
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  // --- NAVIGATION & ACTIONS ---

  /// Handles switching tabs via BottomNavigationBar.
  void _onItemTapped(int index) {
    // Index 2 is the floating action button placeholder, so we ignore clicks there.
    if (index == 2) return;
    setState(() => _selectedIndex = index);
  }

  /// Updates the local list when a report is created or edited.
  void _handleCreateOrUpdate(Map<String, dynamic> reportData) {
    setState(() {
      int index = _dashboardReports.indexWhere((r) => r['id'] == reportData['id']);
      if (index != -1) {
        // Update existing report
        _dashboardReports[index] = reportData;
        _showSnack("Report updated successfully", kDarkBlue);
      } else {
        // Create new report (Insert at top)
        _dashboardReports.insert(0, reportData);
        _showSnack("New report created!", kPrimaryGreen);
      }
    });
  }

  /// Opens the modal bottom sheet for quick creating/editing.
  void _showReportModal({Map<String, dynamic>? existingData}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows sheet to go full height if needed
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CreateReportSheet(
        existingData: existingData,
        onSubmit: _handleCreateOrUpdate,
      ),
    );
  }

  /// Helper to show a stylized Snackbar notification.
  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message, 
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.white),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ==========================
  //      MAIN BUILD
  // ==========================
  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder listens for language changes globally
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        // Localization helper
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: kLightBg,
          
          // --- BODY CONTENT SWITCHER ---
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              // Tab 0: Dashboard Home
              SafeArea(
                child: _isLoading 
                    ? _buildSkeletonLoader() 
                    : _buildDashboard(t),
              ), 
              
              // Tab 1: All Reports List
              const ReportsBacklogScreen(), 
              
              // Tab 2: Placeholder (Hidden behind FAB)
              const SizedBox.shrink(), 
              
              // Tab 3: Documentation
              const ProgramSchedule(enableBackButton: false), 
              
              // Tab 4: Profile & Settings
              const ProfileScreen(),
            ],
          ),
          
          // --- FLOATING ACTION BUTTON (FAB) ---
          floatingActionButton: BouncyBtn(
            onTap: () {
              // Navigates to the full screen Create Report page
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateReport()),
              );
            },
            child: Container(
              height: 60, width: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kPrimaryGreen,
                boxShadow: [
                  BoxShadow(
                    color: kPrimaryGreen.withOpacity(0.4), 
                    blurRadius: 15, 
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          
          // --- BOTTOM NAVIGATION BAR ---
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1), 
                  blurRadius: 20, 
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedItemColor: kDarkBlue,
              unselectedItemColor: Colors.grey[400],
              selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 11),
              unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
              items: [
                _buildNavItem(Icons.grid_view_rounded, t('home') == 'home' ? 'Home' : t('home'), 0),
                _buildNavItem(Icons.list_alt_rounded, t('list') == 'list' ? 'List' : t('list'), 1),
                // Invisible middle item for spacing around FAB
                const BottomNavigationBarItem(icon: SizedBox(height: 24), label: ""),
                _buildNavItem(Icons.folder_open_rounded, t('docs') == 'docs' ? 'Docs' : t('docs'), 3),
                _buildNavItem(Icons.person_outline_rounded, t('profile') == 'profile' ? 'Profile' : t('profile'), 4),
              ],
            ),
          ),
        );
      }
    );
  }

  /// Builds a single bottom nav item with animation support.
  BottomNavigationBarItem _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? kPrimaryGreen.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon, 
          color: isSelected ? kDarkBlue : Colors.grey[400],
          size: 24,
        ),
      ),
      label: label,
    );
  }

  // ==========================
  //      DASHBOARD VIEW
  // ==========================

  Widget _buildDashboard(Function t) {
    // Display only the 3 most recent reports on the dashboard
    final recentReports = _dashboardReports.take(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header with Notification Icon
          FadeInSlide(
            delay: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('welcome') == 'welcome' ? "Welcome Back," : t('welcome'), 
                      style: GoogleFonts.poppins(
                        fontSize: 24, 
                        fontWeight: FontWeight.bold, 
                        color: kDarkBlue,
                      ),
                    ),
                    Text(
                      "LettuBoost Admin", 
                      style: GoogleFonts.poppins(
                        fontSize: 15, 
                        color: Colors.grey[600], 
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                BouncyBtn(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotificationScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white, 
                      shape: BoxShape.circle, 
                      border: Border.all(color: Colors.grey[200]!),
                      boxShadow: [
                        BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10),
                      ],
                    ),
                    child: const Icon(Icons.notifications_none_rounded, color: kDarkBlue, size: 26),
                  ),
                )
              ],
            ),
          ),
          
          const SizedBox(height: 25),

          // 2. Statistics Overview Card
          FadeInSlide(delay: 1, child: _buildStatisticsCard(t)),
          
          const SizedBox(height: 30),

          // 3. Recent Reports Section Header
          FadeInSlide(
            delay: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('recent_reports') == 'recent_reports' ? "Recent Reports" : t('recent_reports'), 
                  style: GoogleFonts.poppins(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold, 
                    color: kDarkBlue,
                  ),
                ),
                BouncyBtn(
                  // Switch tab to "List" (Index 1)
                  onTap: () => setState(() => _selectedIndex = 1), 
                  child: Text(
                    t('see_all') == 'see_all' ? "See All" : t('see_all'), 
                    style: GoogleFonts.poppins(
                      fontSize: 14, 
                      fontWeight: FontWeight.w600, 
                      color: kPrimaryGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          // 4. List of Report Cards
          ListView.builder(
            itemCount: recentReports.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) => FadeInSlide(
              delay: 3 + (index * 0.5), // Stagger items
              child: _ReportCard(
                report: recentReports[index],
                onToggleActive: () => setState(() => recentReports[index]['isActive'] = !recentReports[index]['isActive']),
                onExpand: () => setState(() => recentReports[index]['isExpanded'] = !recentReports[index]['isExpanded']),
                onEdit: () => _showReportModal(existingData: recentReports[index]),
                onExport: () => _showSnack("Downloading report...", kPrimaryGreen),
              ),
            ),
          ),
          
          const SizedBox(height: 30),

          // 5. Analytics & Graphs Section
          FadeInSlide(
            delay: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('analytics_graph') == 'analytics_graph' ? "Insights & Trends" : t('analytics_graph'), 
                  style: GoogleFonts.poppins(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold, 
                    color: kDarkBlue,
                  ),
                ),
                const SizedBox(height: 15),
                const _AnalyticsCard(),
              ],
            ),
          ),
          
          const SizedBox(height: 80), // Bottom padding for FAB
        ],
      ),
    );
  }

  // ==========================
  //      STATISTICS WIDGET
  // ==========================
  Widget _buildStatisticsCard(Function t) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kDarkBlue,
        borderRadius: BorderRadius.circular(24),
        // Subtle gradient for depth
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2C2C3E), kDarkBlue],
        ),
        boxShadow: [
          BoxShadow(
            color: kDarkBlue.withOpacity(0.3), 
            blurRadius: 20, 
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          // Donut Chart
          SizedBox(
            width: 100, height: 100,
            child: CustomPaint(
              painter: DonutChartPainter(),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "128", 
                      style: GoogleFonts.poppins(
                        fontSize: 24, 
                        fontWeight: FontWeight.bold, 
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      t('total') == 'total' ? "Total" : t('total'), 
                      style: GoogleFonts.poppins(
                        fontSize: 10, 
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 30),
          
          // Legend / Stats List
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegendItem(kPrimaryGreen, "Published", "89"),
                const SizedBox(height: 10),
                _buildLegendItem(kCyan, "Drafts", "25"),
                const SizedBox(height: 10),
                _buildLegendItem(kOrange, "Ongoing", "14"),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, String count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 8, height: 8, 
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Text(
              label, 
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500, 
                fontSize: 13, 
                color: Colors.white70,
              ),
            ),
          ],
        ),
        Text(
          count, 
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold, 
            fontSize: 14, 
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  // ==========================
  //      SKELETON LOADER
  // ==========================
  /// A shimmering placeholder effect for when data is loading.
  Widget _buildSkeletonLoader() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
               Container(width: 150, height: 30, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
               const CircleAvatar(backgroundColor: Colors.white, radius: 20),
            ]),
            const SizedBox(height: 30),
            Container(width: double.infinity, height: 160, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30))),
            const SizedBox(height: 30),
            ...List.generate(3, (index) => Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Container(width: double.infinity, height: 100, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24))),
            )),
          ],
        ),
      ),
    );
  }
}

// ==============================================================================
//    SUB-WIDGETS
// ==============================================================================

// --- REPORT CARD ---
/// A card displaying report details with an expandable section for actions.
class _ReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onToggleActive;
  final VoidCallback onExpand;
  final VoidCallback onEdit;
  final VoidCallback onExport;

  const _ReportCard({
    required this.report,
    required this.onToggleActive,
    required this.onExpand,
    required this.onEdit,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    bool isExpanded = report['isExpanded'];
    bool isActive = report['isActive'];

    // Determine badge colors based on status
    Color badgeBg;
    Color badgeText;
    switch (report['status']) {
      case 'Published': 
        badgeBg = const Color(0xFFE8F5E9); 
        badgeText = const Color(0xFF4CAF50); 
        break;
      case 'Draft': 
        badgeBg = const Color(0xFFFFF4E5); 
        badgeText = const Color(0xFFFF9800); 
        break;
      default: 
        badgeBg = Colors.grey[100]!; 
        badgeText = Colors.grey[600]!;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.fastOutSlowIn,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08), 
            blurRadius: 15, 
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          // -- Card Header (Always Visible) --
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onExpand,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // Icon Box
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isActive ? kDarkBlue.withOpacity(0.05) : Colors.grey[50], 
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        report['type'] == 'Project' ? Icons.folder_zip_rounded : Icons.insert_drive_file_rounded,
                        color: isActive ? kDarkBlue : Colors.grey, 
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Title and Meta
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report['title'], 
                            maxLines: 1, 
                            overflow: TextOverflow.ellipsis, 
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, 
                              fontSize: 15, 
                              color: kDarkBlue,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(report['type'], style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: CircleAvatar(radius: 2, backgroundColor: Colors.grey[300]),
                              ),
                              Text(report['date'], style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Toggle Switch
                    Switch(
                      value: isActive, onChanged: (val) => onToggleActive(),
                      activeColor: kPrimaryGreen, 
                      activeTrackColor: kPrimaryGreen.withOpacity(0.2),
                      inactiveThumbColor: Colors.grey[400], 
                      inactiveTrackColor: Colors.grey[200],
                    )
                  ],
                ),
              ),
            ),
          ),
          
          // -- Expanded Detail Section --
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: isExpanded
              ? Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAFA), 
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
                    border: Border(top: BorderSide(color: Colors.grey[100]!)),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Stats Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMiniStat("Downloads", report['downloads'].toString()),
                          _buildMiniStat("Visibility", report['visibility']),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              report['status'], 
                              style: GoogleFonts.poppins(
                                fontSize: 11, 
                                fontWeight: FontWeight.bold, 
                                color: badgeText,
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: BouncyBtn(
                              onTap: onEdit,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: kPrimaryGreen, 
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [BoxShadow(color: kPrimaryGreen.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                                ),
                                alignment: Alignment.center,
                                child: Text("Edit", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: BouncyBtn(
                              onTap: onExport,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white, 
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text("Download", style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.bold, fontSize: 13)),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(value, style: GoogleFonts.poppins(fontSize: 13, color: kDarkBlue, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// --- ANALYTICS CARD ---
/// A widget displaying expandable charts and progress bars.
class _AnalyticsCard extends StatefulWidget {
  const _AnalyticsCard();
  @override
  State<_AnalyticsCard> createState() => _AnalyticsCardState();
}

class _AnalyticsCardState extends State<_AnalyticsCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08), 
            blurRadius: 15, 
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: kPrimaryGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.bar_chart_rounded, color: kPrimaryGreen, size: 24),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("View Analytics", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15, color: kDarkBlue)),
                      Text("Reports insights & trends", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const Spacer(),
                  Icon(_isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: Colors.grey),
                ],
              ),
            ),
          ),
          
          // Expanded Content
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 1, color: Color(0xFFF0F0F0)),
                        const SizedBox(height: 24),
                        
                        // Bar Chart Title
                        Text("Reports Created", style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: kDarkBlue)),
                        const SizedBox(height: 20),
                        
                        // Bar Chart
                        SizedBox(
                          height: 140,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _buildBar(0.4, kYellow, "Jan"),
                              _buildBar(0.7, kCyan, "Feb"),
                              _buildBar(0.5, kYellow, "Mar"),
                              _buildBar(0.8, kPrimaryGreen, "Apr"),
                              _buildBar(0.6, kPrimaryGreen, "May"),
                              _buildBar(0.9, kPrimaryGreen, "Jun"),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Progress Bars Title
                        Text("Downloads by Category", style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: kDarkBlue)),
                        const SizedBox(height: 16),
                        
                        _buildProgressRow("Projects", "145", 1.0, kPrimaryGreen),
                        _buildProgressRow("Progress", "98", 0.7, kCyan),
                        _buildProgressRow("Events", "76", 0.5, kYellow),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double heightFactor, Color color, String month) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: 0, end: heightFactor),
      builder: (context, val, child) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 12, 
              height: 100 * val, 
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
            ),
            const SizedBox(height: 8),
            Text(month, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
          ],
        );
      },
    );
  }

  Widget _buildProgressRow(String label, String value, double progress, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[700])),
              Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: kDarkBlue)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 800),
              tween: Tween(begin: 0, end: progress),
              builder: (ctx, val, _) => LinearProgressIndicator(
                value: val, 
                backgroundColor: Colors.grey[100], 
                color: color, 
                minHeight: 6,
              ),
            ),
          )
        ],
      ),
    );
  }
}

// --- MODAL BOTTOM SHEET ---
/// A simple form for creating/editing reports quickly from the dashboard.
class _CreateReportSheet extends StatefulWidget {
  final Map<String, dynamic>? existingData;
  final Function(Map<String, dynamic>) onSubmit;

  const _CreateReportSheet({this.existingData, required this.onSubmit});

  @override
  State<_CreateReportSheet> createState() => _CreateReportSheetState();
}

class _CreateReportSheetState extends State<_CreateReportSheet> {
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  String _selectedType = 'Project';

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      _titleController.text = widget.existingData!['title'];
      _dateController.text = widget.existingData!['date'];
      _selectedType = widget.existingData!['type'];
    } else {
      _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 24, right: 24, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: const BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 24),
            
            Text(widget.existingData != null ? "Edit Report" : "New Report", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: kDarkBlue)),
            const SizedBox(height: 24),
            
            _buildTextField("Report Title", "e.g. Q1 Analysis", _titleController),
            
            Text("Report Type", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: kDarkBlue)),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildTypeChip("Project"), const SizedBox(width: 10),
                _buildTypeChip("Event"), const SizedBox(width: 10),
                _buildTypeChip("Progress"),
              ],
            ),
            const SizedBox(height: 24),
            
            _buildTextField("Date", "YYYY-MM-DD", _dateController, readOnly: true, onTap: _pickDate),
            const SizedBox(height: 30),
            
            BouncyBtn(
              onTap: _submit,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(color: kDarkBlue, borderRadius: BorderRadius.circular(12)),
                alignment: Alignment.center,
                child: Text("Save Report", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (_titleController.text.isEmpty) return;
    widget.onSubmit({
      "id": widget.existingData?['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      "title": _titleController.text,
      "type": _selectedType,
      "status": widget.existingData?['status'] ?? "Draft",
      "date": _dateController.text,
      "downloads": widget.existingData?['downloads'] ?? 0,
      "visibility": "Private",
      "isActive": true,
      "isExpanded": false,
    });
    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030),
      builder: (context, child) => Theme(data: ThemeData.light().copyWith(colorScheme: const ColorScheme.light(primary: kDarkBlue)), child: child!),
    );
    if (picked != null) setState(() => _dateController.text = DateFormat('yyyy-MM-dd').format(picked));
  }

  Widget _buildTypeChip(String label) {
    bool isSelected = _selectedType == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? kPrimaryGreen : Colors.transparent, 
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[300]!),
        ),
        child: Text(label, style: GoogleFonts.poppins(color: isSelected ? Colors.white : Colors.grey[600], fontWeight: FontWeight.w600, fontSize: 13)),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController ctrl, {bool readOnly = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: kDarkBlue)),
          const SizedBox(height: 8),
          TextField(
            controller: ctrl, readOnly: readOnly, onTap: onTap,
            style: GoogleFonts.poppins(fontSize: 14, color: kDarkBlue),
            decoration: InputDecoration(
              hintText: hint, 
              hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
              filled: true, fillColor: const Color(0xFFF7F8FA),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================
//    ANIMATION UTILS
// ==========================

// 1. BOUNCY BUTTON (Scale Effect)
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
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 100), lowerBound: 0.0, upperBound: 0.1)..addListener(() { setState(() {}); });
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
      child: Transform.scale(
        scale: 1 - _controller.value,
        child: widget.child,
      ),
    );
  }
}

// 2. FADE IN SLIDE (Entry Animation)
class FadeInSlide extends StatelessWidget {
  final Widget child;
  final double delay;
  const FadeInSlide({super.key, required this.child, required this.delay});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutQuart, // Smoother curve
      builder: (context, value, child) {
        // Staggered delay logic
        double delayedValue = (value - (delay * 0.1)).clamp(0.0, 1.0);
        delayedValue = (delayedValue * (1 / (1 - (delay * 0.1)))).clamp(0.0, 1.0);
        
        return Opacity(
          opacity: delayedValue,
          child: Transform.translate(
            offset: Offset(0, 40 * (1 - delayedValue)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// 3. CHART PAINTER (Custom Canvas Drawing)
class DonutChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 12.0..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: center, radius: size.width / 2 - 6);
    
    // Draw segments manually based on mock data
    paint.color = kPrimaryGreen; 
    canvas.drawArc(rect, -pi / 2, 2 * pi * 0.65, false, paint);
    
    paint.color = kCyan; 
    canvas.drawArc(rect, -pi / 2 + (2 * pi * 0.65) + 0.15, 2 * pi * 0.20, false, paint);
    
    paint.color = kOrange; 
    canvas.drawArc(rect, -pi / 2 + (2 * pi * 0.85) + 0.3, 2 * pi * 0.10, false, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}