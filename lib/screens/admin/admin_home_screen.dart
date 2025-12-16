import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart'; // Import
import 'dart:math';
import '../admin/admin_profile_screen.dart'; 
import 'package:go_report/screens/admin/admin_program_schedule.dart';

// Colors
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kCyan = Color(0xFF00BFA5);
const Color kOrange = Color(0xFFFFA726);
const Color kGreyBg = Color(0xFFF9FAFB);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _isLoading = true;

  final List<Map<String, dynamic>> _reports = [
    {
      "title": "Mobile App Design",
      "type": "Project",
      "status": "Published",
      "date": "05-02-2025",
      "downloads": 89,
      "visibility": "Public",
      "isActive": true,
      "isExpanded": false,
    },
    {
      "title": "UI/UX Research Report",
      "type": "Progress",
      "status": "Draft",
      "date": "01-02-2025",
      "downloads": 0,
      "visibility": "Private",
      "isActive": false,
      "isExpanded": false,
    },
    {
      "title": "Monthly Board Meeting",
      "type": "Event",
      "status": "Ongoing",
      "date": "28-01-2025",
      "downloads": 12,
      "visibility": "Team",
      "isActive": true,
      "isExpanded": false,
    },
  ];

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          SafeArea(
            child: _isLoading ? _buildSkeletonLoader() : _buildDashboard(),
          ),
          const Center(child: Text("List View Coming Soon")),
          const SizedBox.shrink(),
          const ProgramSchedule(),
          const ProfileScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: kLimeGreen,
        shape: const CircleBorder(),
        elevation: 8,
        child: const Icon(Icons.add, color: Colors.black, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: kLimeGreen.withOpacity(0.8), // Darker green for visibility
        selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(),
        unselectedItemColor: Colors.grey[400],
        showSelectedLabels: false,
        showUnselectedLabels: false,
        elevation: 15,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), 
            activeIcon: Icon(Icons.home, color: Colors.black),
            label: "Home"
          ),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: "List"),
          BottomNavigationBarItem(icon: SizedBox.shrink(), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.description_outlined), label: "Docs"),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), 
            activeIcon: Icon(Icons.person, color: Colors.black),
            label: "Profile"
          ),
        ],
      ),
    );
  }

  // ==========================
  //      SKELETON LOADER
  // ==========================
  Widget _buildSkeletonLoader() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 180, height: 28, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 8),
            Container(width: 120, height: 16, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(24)),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(width: 140, height: 24, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
                Container(width: 60, height: 24, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
              ],
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 15),
                width: double.infinity,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            "Welcome Back,",
            style: GoogleFonts.poppins(
                fontSize: 26, fontWeight: FontWeight.bold, color: kDarkBlue),
          ),
          Text(
            "LettuBoost Admin",
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 25),

          // Stats Card
          _buildStatisticsCard(),

          const SizedBox(height: 30),

          // Recent Reports Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recent Reports",
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.bold, color: kDarkBlue),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: kLimeGreen.withOpacity(0.8), // Darker green text
                ),
                child: Text("See All", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.black)),
              ),
            ],
          ),

          // List of Reports
          ListView.builder(
            itemCount: _reports.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return _buildReportItem(index);
            },
          ),

          const SizedBox(height: 30),

          // Analytics Card
          Text(
            "Analytics",
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.bold, color: kDarkBlue),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10)),
                ]),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: kLimeGreen.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.bar_chart, color: Colors.black87),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Monthly Insights",
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold, color: kDarkBlue)),
                    Text("Trends up by 12%",
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.green)),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey)
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kDarkBlue, // Changed to Dark theme for contrast
        borderRadius: BorderRadius.circular(24),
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
          SizedBox(
            width: 110,
            height: 110,
            child: CustomPaint(
              painter: DonutChartPainter(),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("48",
                        style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text("Total",
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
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
                _buildLegendItem(kLimeGreen, "Published", "32", true),
                const SizedBox(height: 12),
                _buildLegendItem(kCyan, "Drafts", "10", true),
                const SizedBox(height: 12),
                _buildLegendItem(kOrange, "Ongoing", "6", true),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, String count, bool isDarkBg) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 10, height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Text(label,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500, 
                    fontSize: 13, 
                    color: isDarkBg ? Colors.white70 : kDarkBlue)),
          ],
        ),
        Text(count,
             style: GoogleFonts.poppins(
                 fontWeight: FontWeight.bold, 
                 fontSize: 14, 
                 color: isDarkBg ? Colors.white : kDarkBlue)),
      ],
    );
  }

  Widget _buildReportItem(int index) {
    final report = _reports[index];
    bool isExpanded = report['isExpanded'];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5)),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey[50],
                    borderRadius: BorderRadius.circular(12)
                  ),
                  child: Icon(
                    report['type'] == 'Project' ? Icons.folder_zip_outlined : Icons.description_outlined,
                    color: kDarkBlue,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(report['title'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, fontSize: 15, color: kDarkBlue)),
                      const SizedBox(height: 4),
                      Text(report['type'],
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                // Toggle Switch Custom
                GestureDetector(
                  onTap: () {
                    setState(() {
                      report['isActive'] = !report['isActive'];
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 26,
                    decoration: BoxDecoration(
                      color: report['isActive'] ? kLimeGreen : Colors.grey[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: AnimatedAlign(
                      alignment: report['isActive'] ? Alignment.centerRight : Alignment.centerLeft,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      report['isExpanded'] = !report['isExpanded'];
                    });
                  },
                )
              ],
            ),
          ),

          if (isExpanded) ...[
            Divider(height: 1, color: Colors.grey[100]),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildDetailRow("Status", report['status'], isTag: true),
                  _buildDetailRow("Date", report['date']),
                  _buildDetailRow("Downloads", report['downloads'].toString()),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: Text("Export", style: GoogleFonts.poppins()),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kDarkBlue,
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 12)
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.edit, size: 18),
                          label: Text("Edit", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kLimeGreen,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 12)
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            )
          ]
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isTag = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
          isTag
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: kLimeGreen.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(value,
                      style: GoogleFonts.poppins(
                          fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                )
              : Text(value,
                  style: GoogleFonts.poppins(
                      fontSize: 13, fontWeight: FontWeight.w600, color: kDarkBlue)),
        ],
      ),
    );
  }
}

class DonutChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = 14.0; // Slightly thicker
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    paint.color = kLimeGreen;
    canvas.drawArc(rect, -pi / 2, 2 * pi * 0.66, false, paint);

    paint.color = kCyan;
    canvas.drawArc(rect, -pi / 2 + (2 * pi * 0.66) + 0.1, 2 * pi * 0.20, false, paint); // Added small gap

    paint.color = kOrange;
    canvas.drawArc(rect, -pi / 2 + (2 * pi * 0.86) + 0.2, 2 * pi * 0.12, false, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}