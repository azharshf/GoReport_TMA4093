import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import 'package:intl/intl.dart'; 
import '../admin/admin_profile_screen.dart'; 
import 'package:go_report/screens/admin/admin_program_schedule.dart';
import '../admin/admin_notification_screen.dart';
import '../common/change_language_screen.dart';
import '../../services/language_service.dart'; 

// --- COLORS ---
const Color primaryGreen = Color(0xFF67E83D); 
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kCyan = Color(0xFF00BFA5);
const Color kOrange = Color(0xFFFFA726);
const Color kYellow = Color(0xFFFFD54F);
const Color kLightBg = Color(0xFFF8F9FD); 

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _isLoading = true;

  // Master Data List
  List<Map<String, dynamic>> _reports = [
    {
      "id": "1",
      "title": "Mobile App Design",
      "type": "Project",
      "status": "Published",
      "date": "2025-02-05",
      "downloads": 89,
      "visibility": "Public",
      "isActive": true,
      "isExpanded": false,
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
    // Simulate Loading for Skeleton Effect
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  // --- ACTIONS ---

  void _onItemTapped(int index) {
    // Prevent action on the middle FAB placeholder (Index 2)
    if (index == 2) return;
    setState(() => _selectedIndex = index);
  }

  void _handleCreateOrUpdate(Map<String, dynamic> reportData) {
    setState(() {
      int index = _reports.indexWhere((r) => r['id'] == reportData['id']);
      if (index != -1) {
        _reports[index] = reportData;
        _showSnack("Report updated successfully", kDarkBlue);
      } else {
        _reports.insert(0, reportData);
        _showSnack("New report created!", primaryGreen);
      }
    });
  }

  void _showReportModal({Map<String, dynamic>? existingData}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CreateReportSheet(
        existingData: existingData,
        onSubmit: _handleCreateOrUpdate,
      ),
    );
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wrap entire Scaffold in Language ValueListenableBuilder
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        // Helper for translation
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: kLightBg,
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              SafeArea(child: _isLoading ? _buildSkeletonLoader() : _buildDashboard(t)), // 0: Home
              SafeArea(child: _buildAllReportsList(t)), // 1: List
              const SizedBox.shrink(), // 2: Placeholder for FAB
              // 3: Docs (Program Schedule) - Disable back button for Tab View
              const ProgramSchedule(enableBackButton: false), 
              // 4: Profile
              const ProfileScreen(),
            ],
          ),
          
          // --- ANIMATED FAB ---
          floatingActionButton: BouncyBtn(
            onTap: () => _showReportModal(),
            child: Container(
              height: 65, width: 65,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryGreen,
                boxShadow: [
                  BoxShadow(color: primaryGreen.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: const Icon(Icons.add, color: kDarkBlue, size: 32),
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          
          // --- BOTTOM NAVIGATION ---
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))],
            ),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: kDarkBlue,
              unselectedItemColor: Colors.grey[400],
              selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12),
              unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
              items: [
                _buildNavItem(Icons.grid_view_rounded, t('home') == 'home' ? 'Home' : t('home'), 0),
                _buildNavItem(Icons.list_alt_rounded, t('list') == 'list' ? 'List' : t('list'), 1),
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

  BottomNavigationBarItem _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        padding: const EdgeInsets.symmetric(vertical: 5),
        width: isSelected ? 40 : 24,
        decoration: BoxDecoration(
          color: isSelected ? primaryGreen.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, color: isSelected ? kDarkBlue : Colors.grey[400]),
      ),
      label: label,
    );
  }

  // ==========================
  //      DASHBOARD VIEW
  // ==========================

  Widget _buildDashboard(Function t) {
    final recentReports = _reports.take(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header with Staggered Entry
          FadeInSlide(
            delay: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('welcome') == 'welcome' ? "Welcome Back," : t('welcome'), 
                      style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold, color: kDarkBlue)),
                    Text("LettuBoost Admin", 
                      style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                  ],
                ),
                BouncyBtn(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotificationScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white, 
                      shape: BoxShape.circle, 
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]
                    ),
                    child: const Icon(Icons.notifications_none_rounded, color: kDarkBlue),
                  ),
                )
              ],
            ),
          ),
          
          const SizedBox(height: 25),

          // 2. Statistics Card
          FadeInSlide(delay: 1, child: _buildStatisticsCard(t)),
          
          const SizedBox(height: 30),

          // 3. Recent Reports Header
          FadeInSlide(
            delay: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t('recent_reports') == 'recent_reports' ? "Recent Reports" : t('recent_reports'), 
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: kDarkBlue)),
                BouncyBtn(
                  onTap: () => setState(() => _selectedIndex = 1), // Switch to List Tab
                  child: Text(t('see_all') == 'see_all' ? "See All" : t('see_all'), 
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[600])),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          // 4. List Items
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
                onExport: () => _showSnack("Downloading...", primaryGreen),
              ),
            ),
          ),
          
          const SizedBox(height: 30),

          // 5. Analytics Card
          FadeInSlide(
            delay: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('analytics_graph') == 'analytics_graph' ? "Graphs & Analytics" : t('analytics_graph'), 
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: kDarkBlue)),
                const SizedBox(height: 15),
                const _AnalyticsCard(),
              ],
            ),
          ),
          
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ==========================
  //      LIST VIEW (Tab 1)
  // ==========================
  Widget _buildAllReportsList(Function t) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              Text(t('all_reports') == 'all_reports' ? "All Reports" : t('all_reports'), 
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: kDarkBlue)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: primaryGreen.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                child: Text("${_reports.length} Total", style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            itemCount: _reports.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) => FadeInSlide(
              delay: index * 0.5,
              child: _ReportCard(
                report: _reports[index],
                onToggleActive: () => setState(() => _reports[index]['isActive'] = !_reports[index]['isActive']),
                onExpand: () => setState(() => _reports[index]['isExpanded'] = !_reports[index]['isExpanded']),
                onEdit: () => _showReportModal(existingData: _reports[index]),
                onExport: () => _showSnack("Downloading...", primaryGreen),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================
  //      STATISTICS CARD
  // ==========================
  Widget _buildStatisticsCard(Function t) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kDarkBlue,
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2C2C3E), kDarkBlue],
        ),
        boxShadow: [BoxShadow(color: kDarkBlue.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 110, height: 110,
            child: CustomPaint(
              painter: DonutChartPainter(),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_reports.length.toString(), style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text(t('total') == 'total' ? "Total" : t('total'), style: GoogleFonts.poppins(fontSize: 11, color: Colors.white54)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 25),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegendItem(primaryGreen, "Published", "32"),
                const SizedBox(height: 12),
                _buildLegendItem(kCyan, "Drafts", "10"),
                const SizedBox(height: 12),
                _buildLegendItem(kOrange, "Ongoing", "6"),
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
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 13, color: Colors.white70)),
          ],
        ),
        Text(count, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
      ],
    );
  }

  // ==========================
  //      SKELETON LOADER
  // ==========================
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

// ==========================
//    REPORT CARD
// ==========================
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

    Color badgeBg;
    Color badgeText;
    switch (report['status']) {
      case 'Published': badgeBg = const Color(0xFFE8F5E9); badgeText = const Color(0xFF4CAF50); break;
      case 'Draft': badgeBg = const Color(0xFFFFF4E5); badgeText = const Color(0xFFFF9800); break;
      default: badgeBg = Colors.grey[100]!; badgeText = Colors.grey[600]!;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.fastOutSlowIn,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 5))],
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          // Header (Always Visible)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onExpand,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: isActive ? kDarkBlue.withOpacity(0.05) : Colors.grey[50], borderRadius: BorderRadius.circular(16)),
                      child: Icon(
                        report['type'] == 'Project' ? Icons.folder_zip_rounded : Icons.insert_drive_file_rounded,
                        color: isActive ? kDarkBlue : Colors.grey, size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(report['title'], maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16, color: kDarkBlue)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(report['type'], style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
                              const SizedBox(width: 8),
                              const CircleAvatar(radius: 2, backgroundColor: Colors.grey),
                              const SizedBox(width: 8),
                              Text(report['date'], style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isActive, onChanged: (val) => onToggleActive(),
                      activeColor: primaryGreen, activeTrackColor: primaryGreen.withOpacity(0.2),
                      inactiveThumbColor: Colors.grey[400], inactiveTrackColor: Colors.grey[200],
                    )
                  ],
                ),
              ),
            ),
          ),
          
          // Expanded Content
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: isExpanded
              ? Container(
                  decoration: BoxDecoration(color: Colors.grey[50], borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24))),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMiniStat("Downloads", report['downloads'].toString()),
                          _buildMiniStat("Visibility", report['visibility']),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
                            child: Text(report['status'], style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: badgeText)),
                          )
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: BouncyBtn(
                              onTap: onEdit,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(color: primaryGreen, borderRadius: BorderRadius.circular(12)),
                                alignment: Alignment.center,
                                child: Text("Edit", style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: BouncyBtn(
                              onTap: onExport,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                                alignment: Alignment.center,
                                child: Text("Download", style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.bold)),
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
        Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(value, style: GoogleFonts.poppins(fontSize: 14, color: kDarkBlue, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ==========================
//    ANALYTICS CARD
// ==========================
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
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: primaryGreen.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.bar_chart_rounded, color: primaryGreen),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("View Analytics", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: kDarkBlue)),
                      Text("Reports insights & trends", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  const Spacer(),
                  Icon(_isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: Colors.grey),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 1),
                        const SizedBox(height: 20),
                        Text("Reports Created Over Time", style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: kDarkBlue)),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 160,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _buildBar(0.4, kYellow, "12", "Jan"),
                              _buildBar(0.7, kCyan, "19", "Feb"),
                              _buildBar(0.5, kYellow, "15", "Mar"),
                              _buildBar(0.8, primaryGreen, "25", "Apr"),
                              _buildBar(0.6, primaryGreen, "22", "May"),
                              _buildBar(0.9, primaryGreen, "30", "Jun"),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text("Reports Downloaded by Public", style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: kDarkBlue)),
                        const SizedBox(height: 15),
                        _buildProgressRow("Project", "145", 1.0, primaryGreen),
                        _buildProgressRow("Progress", "98", 0.7, kCyan),
                        _buildProgressRow("Event", "76", 0.5, kYellow),
                        _buildProgressRow("Visit", "54", 0.35, kOrange),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double heightFactor, Color color, String day, String month) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: 0, end: heightFactor),
      builder: (context, val, child) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(width: 14, height: 100 * val, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 8),
            Text(day, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: kDarkBlue)),
            Text(month, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
          ],
        );
      },
    );
  }

  Widget _buildProgressRow(String label, String value, double progress, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: kDarkBlue)),
              Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: kDarkBlue)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 800),
              tween: Tween(begin: 0, end: progress),
              builder: (ctx, val, _) => LinearProgressIndicator(value: val, backgroundColor: Colors.grey[100], color: color, minHeight: 6),
            ),
          )
        ],
      ),
    );
  }
}

// ==========================
//    MODAL SHEET
// ==========================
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
      padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            Text(widget.existingData != null ? "Edit Report" : "New Report", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: kDarkBlue)),
            const SizedBox(height: 20),
            
            _buildTextField("Report Title", "e.g. Q1 Analysis", _titleController),
            
            Text("Report Type", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: kDarkBlue)),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildTypeChip("Project"), const SizedBox(width: 10),
                _buildTypeChip("Event"), const SizedBox(width: 10),
                _buildTypeChip("Progress"),
              ],
            ),
            const SizedBox(height: 20),
            _buildTextField("Date", "YYYY-MM-DD", _dateController, readOnly: true, onTap: _pickDate),
            const SizedBox(height: 20),
            BouncyBtn(
              onTap: _submit,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(color: kDarkBlue, borderRadius: BorderRadius.circular(14)),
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
        decoration: BoxDecoration(color: isSelected ? primaryGreen : Colors.grey[100], borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: GoogleFonts.poppins(color: isSelected ? kDarkBlue : Colors.grey[600], fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController ctrl, {bool readOnly = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: kDarkBlue)),
          const SizedBox(height: 8),
          TextField(
            controller: ctrl, readOnly: readOnly, onTap: onTap,
            decoration: InputDecoration(
              hintText: hint, filled: true, fillColor: Colors.grey[50],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================
//    ANIMATION HELPERS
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
  final Duration _duration = const Duration(milliseconds: 100);
  @override
  void initState() {
    _controller = AnimationController(vsync: this, duration: _duration, lowerBound: 0.0, upperBound: 0.1)..addListener(() { setState(() {}); });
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
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutQuad,
      builder: (context, value, child) {
        // Simple delay simulation using value threshold, or purely physics
        double delayedValue = (value - (delay * 0.2)).clamp(0.0, 1.0);
        // Rescale 0..1 based on remaining range
        delayedValue = (delayedValue * (1 / (1 - (delay * 0.2)))).clamp(0.0, 1.0);
        
        return Opacity(
          opacity: delayedValue,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - delayedValue)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// 3. CHART PAINTER
class DonutChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 14.0..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: center, radius: size.width / 2 - 7);
    
    paint.color = primaryGreen; canvas.drawArc(rect, -pi / 2, 2 * pi * 0.65, false, paint);
    paint.color = kCyan; canvas.drawArc(rect, -pi / 2 + (2 * pi * 0.65) + 0.15, 2 * pi * 0.20, false, paint);
    paint.color = kOrange; canvas.drawArc(rect, -pi / 2 + (2 * pi * 0.85) + 0.3, 2 * pi * 0.10, false, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}