import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'public_saved_reports_screen.dart';
import 'public_profile_screen.dart';
import 'public_preview_report.dart';

// --- COLORS ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kBlue = Color(0xFF2962FF);
const Color kLightBg = Color(0xFFF8F9FD);

class PublicHomeScreen extends StatefulWidget {
  const PublicHomeScreen({super.key});

  @override
  _PublicHomeScreenState createState() => _PublicHomeScreenState();
}

class _PublicHomeScreenState extends State<PublicHomeScreen> {
  int _selectedIndex = 0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Sample reports data
  final List<Map<String, dynamic>> _allReports = [
    {
      "id": "1",
      "title": " App Design",
      "type": "Project",
      "status": "Published",
      "created": "04-28-2025",
      "lastModified": "05-04-2025",
      "downloads": 45,
      "visibility": "Public",
      "author": "Raynold",
      "pages": 8,
      "views": "2.4k",
      "description": "User research findings from usability testing sessions.",
      "isSaved": true,
      "isExpanded": false,
    },
    {
      "id": "2",
      "title": "UI/UX Research Report",
      "type": "Progress",
      "status": "Progress",
      "created": "04-28-2025",
      "lastModified": "05-04-2025",
      "downloads": 45,
      "visibility": "Public",
      "author": "Raynold",
      "description": "User research findings from usability testing sessions.",
      "isSaved": false,
      "isExpanded": false,
    },
    {
      "id": "3",
      "title": "Monthly Board Meeting",
      "type": "Event",
      "status": "Draft",
      "created": "04-20-2025",
      "lastModified": "04-25-2025",
      "downloads": 12,
      "visibility": "Public",
      "author": "Anas",
      "isSaved": false,
      "isExpanded": false,
    },
    {
      "id": "4",
      "title": "Q1 Financial Report",
      "type": "Visit",
      "status": "Published",
      "created": "03-15-2025",
      "lastModified": "03-20-2025",
      "downloads": 89,
      "visibility": "Public",
      "author": "Azhar",
      "isSaved": false,
      "isExpanded": false,
    },
    {
      "id": "5",
      "title": "Market Analysis 2025",
      "type": "Progress",
      "status": "Ongoing",
      "created": "05-01-2025",
      "lastModified": "05-10-2025",
      "downloads": 67,
      "visibility": "Public",
      "author": "Anas",
      "isSaved": true,
      "isExpanded": false,
    },
    {
      "id": "6",
      "title": "Product Launch Strategy",
      "type": "Project",
      "status": "Draft",
      "created": "04-10-2025",
      "lastModified": "04-15-2025",
      "downloads": 23,
      "visibility": "Public",
      "author": "Naim",
      "isSaved": false,
      "isExpanded": false,
    },
  ];

  List<Map<String, dynamic>> get _filteredReports {
    // Only filter by search query, show all reports
    if (_searchQuery.isEmpty) {
      return _allReports;
    }
    return _allReports.where((report) {
      return report['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  // Calculate statistics
  int get _totalReports => _allReports.length;
  int get _publishedReports => _allReports.where((r) => r['status'] == 'Published').length;
  int get _ongoingReports => _allReports.where((r) => r['status'] == 'Ongoing' || r['status'] == 'Progress').length;
  int get _draftReports => _allReports.where((r) => r['status'] == 'Draft').length;

  void _toggleSaveReport(String reportId) {
    setState(() {
      int index = _allReports.indexWhere((r) => r['id'] == reportId);
      if (index != -1) {
        _allReports[index]['isSaved'] = !_allReports[index]['isSaved'];
      }
    });
  }

  void _toggleExpandReport(String reportId) {
    setState(() {
      int index = _allReports.indexWhere((r) => r['id'] == reportId);
      if (index != -1) {
        _allReports[index]['isExpanded'] = !_allReports[index]['isExpanded'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeView();
      case 1:
        return PublicSavedReportsScreen();
      case 2:
        return PublicProfileScreen();
      default:
        return _buildHomeView();
    }
  }

  Widget _buildHomeView() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(),
            const SizedBox(height: 20),
            _buildSearchBar(),
            const SizedBox(height: 24),
            _buildStatistics(),
            const SizedBox(height: 24),
            _buildAvailableReportsHeader(),
            const SizedBox(height: 16),
            _buildReportsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome Back',
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: kDarkBlue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Hi, LettuBoost',
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search reports by title or type...',
          hintStyle: GoogleFonts.poppins(
            color: Colors.grey[400],
            fontSize: 14,
          ),
          prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Report Statistics',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: kDarkBlue,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.8,
          children: [
            _buildStatCard('Total Reports', _totalReports, Colors.blue[50]!, Icons.description, Colors.blue),
            _buildStatCard('Published', _publishedReports, Colors.green[50]!, Icons.check_circle, Colors.green),
            _buildStatCard('Ongoing', _ongoingReports, Colors.yellow[50]!, Icons.access_time, Colors.orange),
            _buildStatCard('Draft', _draftReports, Colors.orange[50]!, Icons.drafts, Colors.deepOrange),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, int count, Color bgColor, IconData icon, Color? iconColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          //mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: iconColor, size: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                ),
                // Text(
                //   count.toString(),
                //   style: GoogleFonts.poppins(
                //     fontSize: 24,
                //     fontWeight: FontWeight.bold,
                //     color: kDarkBlue,
                //   ),
                // ),
              ],
            ),
          ],
        ),

    );
  }

  Widget _buildAvailableReportsHeader() {
    return Text(
      'Available Reports',
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: kDarkBlue,
      ),
    );
  }

  Widget _buildReportsList() {
    if (_filteredReports.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredReports.length,
      itemBuilder: (context, index) {
        final report = _filteredReports[index];
        return _buildReportCard(report);
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No reports found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Clear Search',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    final isExpanded = report['isExpanded'] ?? false;
    final isSaved = report['isSaved'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Text(
              report['title'],
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: kDarkBlue,
              ),
            ),
            subtitle: Text(
              report['type'],
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? primaryGreen : Colors.grey[400],
                  ),
                  onPressed: () => _toggleSaveReport(report['id']),
                ),
                IconButton(
                  icon: Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                  onPressed: () => _toggleExpandReport(report['id']),
                ),
              ],
            ),
          ),
          if (isExpanded) _buildExpandedContent(report),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(Map<String, dynamic> report) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('Status', report['status'], _getStatusColor(report['status'])),
          if (report['created'] != null)
            _buildDetailRow('Created', report['created'], null),
          if (report['lastModified'] != null)
            _buildDetailRow('Last Modified', report['lastModified'], null),
          _buildDetailRow('Downloads', report['downloads'].toString(), null),
          _buildDetailRow('Visibility', report['visibility'], Colors.green),
          _buildDetailRow('Author', report['author'], null),
          if (report['description'] != null) ...[
            const SizedBox(height: 12),
            Text(
              report['description'],
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //     builder: (context) => PublicPreviewReportScreen(report: report),
                //   ),
                // );
              },
              icon: const Icon(Icons.visibility),
              label: Text(
                'Preview',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: kDarkBlue,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color? valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            _getIconForLabel(label),
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? kDarkBlue,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForLabel(String label) {
    switch (label) {
      case 'Status':
        return Icons.info_outline;
      case 'Created':
        return Icons.calendar_today;
      case 'Last Modified':
        return Icons.update;
      case 'Downloads':
        return Icons.download;
      case 'Visibility':
        return Icons.visibility;
      case 'Author':
        return Icons.person;
      default:
        return Icons.info_outline;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Published':
        return Colors.green;
      case 'Progress':
      case 'Ongoing':
        return kBlue;
      case 'Draft':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey[400],
        selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}