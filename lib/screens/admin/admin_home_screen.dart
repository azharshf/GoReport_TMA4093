import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shimmer/shimmer.dart';
import 'dart:math';
import '../admin/admin_profile_screen.dart'; // Ensure you have created this file
import 'package:go_report/screens/admin/admin_program_schedule.dart';

// Colors based on your design
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kCyan = Color(0xFF00BFA5);
const Color kOrange = Color(0xFFFFA726);
const Color kGreyBg = Color(0xFFF3F4F6);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0; // Tracks active tab
  bool _isLoading = true;

  // Mock Data for "Recent Reports"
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
    // Simulate fetching data for 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  // Handle Bottom Nav Tap
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      
      // IndexedStack preserves the state of each page (so charts don't reload when switching tabs)
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Index 0: Dashboard (Home)
          SafeArea(
            child: _isLoading ? _buildSkeletonLoader() : _buildDashboard(),
          ),

          // Index 1: List Placeholder
          const Center(child: Text("List View Coming Soon")),

          // Index 2: Empty (Space for Floating Action Button)
          const SizedBox.shrink(),

          // Index 3: Docs Placeholder
          const ProgramSchedule(),

          // Index 4: Profile Screen (Imported from profile_screen.dart)
          const ProfileScreen(),
        ],
      ),

      // Center FAB
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: kLimeGreen,
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.black, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: kLimeGreen,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), 
            activeIcon: Icon(Icons.home),
            label: "Home"
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt), 
            label: "List"
          ),
          BottomNavigationBarItem(
            icon: SizedBox.shrink(), 
            label: ""
          ), // Invisible spacer for FAB
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined), 
            label: "Docs"
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), 
            activeIcon: Icon(Icons.person),
            label: "Profile"
          ),
        ],
      ),
    );
  }

  // ==========================
  //      DASHBOARD WIDGETS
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
            Container(width: 150, height: 24, color: Colors.white),
            const SizedBox(height: 8),
            Container(width: 100, height: 16, color: Colors.white),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(20)),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(width: 120, height: 20, color: Colors.white),
                Container(width: 50, height: 20, color: Colors.white),
              ],
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 15),
                width: double.infinity,
                height: 80,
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
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            "Welcome Back",
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: kDarkBlue),
          ),
          const SizedBox(height: 5),
          const Text(
            "Hi, LettuBoost",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 25),

          // Stats Card
          _buildStatisticsCard(),

          const SizedBox(height: 30),

          // Recent Reports Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Recent Reports",
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: kDarkBlue),
              ),
              TextButton(
                onPressed: () {},
                child: const Text("See All", style: TextStyle(color: Colors.grey)),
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

          // Analytics Placeholder
          const Text(
            "Graphs & Analytics",
            style: TextStyle(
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
                      color: Colors.grey.shade200,
                      blurRadius: 10,
                      offset: const Offset(0, 5)),
                ]),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: kLimeGreen.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.bar_chart, color: Colors.black54),
                ),
                const SizedBox(width: 15),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("View Analytics",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: kDarkBlue)),
                    Text("Reports insights & trends",
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.keyboard_arrow_down, color: Colors.grey)
              ],
            ),
          ),
          const SizedBox(height: 80), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CustomPaint(
              painter: DonutChartPainter(),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("48",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: kDarkBlue)),
                    Text("Total",
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 25),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLegendItem(kLimeGreen, "Published: 32"),
              const SizedBox(height: 10),
              _buildLegendItem(kCyan, "Draft: 10"),
              const SizedBox(height: 10),
              _buildLegendItem(kOrange, "Ongoing: 6"),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        CircleAvatar(backgroundColor: color, radius: 5),
        const SizedBox(width: 8),
        Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 13, color: kDarkBlue)),
      ],
    );
  }

  Widget _buildReportItem(int index) {
    final report = _reports[index];
    bool isExpanded = report['isExpanded'];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade100,
              blurRadius: 5,
              offset: const Offset(0, 2)),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          // Top Row
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(report['title'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: kDarkBlue)),
                      const SizedBox(height: 4),
                      Text(report['type'],
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      report['isActive'] = !report['isActive'];
                    });
                  },
                  child: Container(
                    width: 45,
                    height: 25,
                    decoration: BoxDecoration(
                      color:
                          report['isActive'] ? kLimeGreen : Colors.grey[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Stack(
                      children: [
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 200),
                          alignment: report['isActive']
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            width: 21,
                            height: 21,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      report['isExpanded'] = !report['isExpanded'];
                    });
                  },
                  child: Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                )
              ],
            ),
          ),

          // Expanded Content
          if (isExpanded) ...[
            Container(height: 1, color: Colors.grey[100]),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildDetailRow("Status:", report['status'], isTag: true),
                  _buildDetailRow("Created Date:", report['date']),
                  _buildDetailRow(
                      "Downloads:", report['downloads'].toString()),
                  _buildDetailRow("Visibility:", report['visibility'],
                      isTag: true, tagColor: kLimeGreen.withOpacity(0.3)),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kLimeGreen,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text("Edit"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[100],
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text("Download"),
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

  Widget _buildDetailRow(String label, String value,
      {bool isTag = false, Color? tagColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          isTag
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: tagColor ?? kLimeGreen.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(value,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54)),
                )
              : Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: kDarkBlue)),
        ],
      ),
    );
  }
}

// Custom Painter for Donut Chart
class DonutChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = 12.0;
    final rect =
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // 1. Published (Lime Green) - 66%
    paint.color = kLimeGreen;
    canvas.drawArc(rect, -pi / 2, 2 * pi * 0.66, false, paint);

    // 2. Draft (Cyan) - 20%
    paint.color = kCyan;
    canvas.drawArc(
        rect, -pi / 2 + (2 * pi * 0.66), 2 * pi * 0.20, false, paint);

    // 3. Ongoing (Orange) - 14%
    paint.color = kOrange;
    canvas.drawArc(
        rect, -pi / 2 + (2 * pi * 0.86), 2 * pi * 0.14, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}