import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saved Reports',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
      ),
      home: const SavedReportsPage(),
      routes: {
        '/public_saved_report_project': (context) => const PlaceholderScreen(title: 'Project Reports'),
        '/public_saved_report_progress': (context) => const PlaceholderScreen(title: 'Progress Reports'),
        '/public_saved_report_event': (context) => const PlaceholderScreen(title: 'Event Reports'),
        '/public_saved_report_visit': (context) => const PlaceholderScreen(title: 'Visit Reports'),
        '/public_preview_report': (context) => const PlaceholderScreen(title: 'Preview Report'),
      },
    );
  }
}

// Placeholder screen for routes (you'll replace these with actual screens)
class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            Text(
              '$title Screen',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('This screen will be implemented later'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

// Report Model
class Report {
  final int id;
  final String title;
  final String type;
  final String status;
  final String created;
  final String lastModified;
  final int downloads;
  final String visibility;
  final String author;
  final String description;
  bool bookmarked;
  bool expanded;

  Report({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.created,
    required this.lastModified,
    required this.downloads,
    required this.visibility,
    required this.author,
    required this.description,
    this.bookmarked = false,
    this.expanded = false,
  });
}

// Main Page
class SavedReportsPage extends StatefulWidget {
  const SavedReportsPage({Key? key}) : super(key: key);

  @override
  State<SavedReportsPage> createState() => _SavedReportsPageState();
}

class _SavedReportsPageState extends State<SavedReportsPage> {
  final TextEditingController _searchController = TextEditingController();
  int _currentIndex = 1; // Saved tab is active
  List<Report> reports = [
    Report(
      id: 1,
      title: 'UI/UX Research Report',
      type: 'Progress',
      status: 'Progress',
      created: '04-20-2025',
      lastModified: '05-02-2025',
      downloads: 67,
      visibility: 'Public',
      author: 'Azrul Naim',
      description: 'Market analysis and competitive landscape.',
    ),
    Report(
      id: 2,
      title: 'Market Analysis 2025',
      type: 'Progress',
      status: 'Progress',
      created: '04-20-2025',
      lastModified: '05-02-2025',
      downloads: 67,
      visibility: 'Public',
      author: 'Azrul Naim',
      description: 'Market analysis and competitive landscape.',
    ),
    Report(
      id: 3,
      title: 'Mobile App Design',
      type: 'Project',
      status: 'Published',
      created: '05-02-2025',
      lastModified: '05-06-2025',
      downloads: 90,
      visibility: 'Public',
      author: 'Raynold K',
      description: 'Comprehensive design documentation for the new mobile application.',
    ),
    Report(
      id: 4,
      title: 'Monthly Board Meeting',
      type: 'Event',
      status: 'Completed',
      created: '04-15-2025',
      lastModified: '04-16-2025',
      downloads: 23,
      visibility: 'Public',
      author: 'Sarah Chen',
      description: 'Minutes and action items from monthly board meeting.',
    ),
    Report(
      id: 5,
      title: 'Q1 Financial Report',
      type: 'Visit',
      status: 'Final',
      created: '03-30-2025',
      lastModified: '04-01-2025',
      downloads: 156,
      visibility: 'Public',
      author: 'Michael Ross',
      description: 'Quarterly financial analysis and projections.',
    ),
  ];

  List<Report> get filteredReports {
    if (_searchController.text.isEmpty) {
      return reports;
    }
    return reports.where((report) {
      final query = _searchController.text.toLowerCase();
      return report.title.toLowerCase().contains(query) ||
          report.type.toLowerCase().contains(query) ||
          report.description.toLowerCase().contains(query);
    }).toList();
  }

  void toggleBookmark(int id) {
    setState(() {
      final index = reports.indexWhere((r) => r.id == id);
      if (index != -1) {
        reports[index].bookmarked = !reports[index].bookmarked;
        // Sort: bookmarked items first
        reports.sort((a, b) {
          if (a.bookmarked == b.bookmarked) return 0;
          return a.bookmarked ? -1 : 1;
        });
      }
    });
  }

  void toggleExpand(int id) {
    setState(() {
      final index = reports.indexWhere((r) => r.id == id);
      if (index != -1) {
        reports[index].expanded = !reports[index].expanded;
      }
    });
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Progress':
        return Colors.blue.shade50;
      case 'Published':
        return Colors.green.shade50;
      case 'Completed':
        return Colors.purple.shade50;
      case 'Final':
        return Colors.grey.shade100;
      default:
        return Colors.grey.shade50;
    }
  }

  Color getStatusTextColor(String status) {
    switch (status) {
      case 'Progress':
        return Colors.blue.shade700;
      case 'Published':
        return Colors.green.shade700;
      case 'Completed':
        return Colors.purple.shade700;
      case 'Final':
        return Colors.grey.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  void handleFilterClick(String filter) {
    String routeName;
    switch (filter) {
      case 'Project':
        routeName = '/public_saved_report_project';
        break;
      case 'Progress':
        routeName = '/public_saved_report_progress';
        break;
      case 'Event':
        routeName = '/public_saved_report_event';
        break;
      case 'Visit':
        routeName = '/public_saved_report_visit';
        break;
      default:
        return;
    }

    Navigator.pushNamed(context, routeName);
  }

  void handlePreview(int reportId) {
    Navigator.pushNamed(
      context,
      '/public_preview_report',
      arguments: reportId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredReports;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Saved Reports',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: Colors.grey.shade200,
            height: 1,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search reports by title or type...',
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Filter Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'All Saved',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${filtered.length} results',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Filter Chips
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildFilterChip('All', true),
                    _buildFilterChip('Project', false),
                    _buildFilterChip('Progress', false),
                    _buildFilterChip('Event', false),
                    _buildFilterChip('Visit', false),
                  ],
                ),
                const SizedBox(height: 24),

                // Reports List
                ...filtered.map((report) => _buildReportCard(report)).toList(),

                // No Results
                if (filtered.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.search,
                              size: 40,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'No reports found',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try adjusting your search or filter',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (_searchController.text.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Clear Filters',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey.shade400,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.bookmark_outline),
                Positioned(
                  right: -8,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: const Text(
                      '15',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            activeIcon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.bookmark),
                Positioned(
                  right: -8,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: const Text(
                      '15',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            label: 'Saved',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        if (!isActive) {
          handleFilterClick(label);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? Colors.blue : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey.shade700,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildReportCard(Report report) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        report.type,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        report.bookmarked
                            ? Icons.bookmark
                            : Icons.bookmark_outline,
                        color: report.bookmarked
                            ? Colors.green
                            : Colors.grey.shade400,
                      ),
                      onPressed: () => toggleBookmark(report.id),
                    ),
                    IconButton(
                      icon: Icon(
                        report.expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: () => toggleExpand(report.id),
                    ),
                  ],
                ),
              ],
            ),

            // Expanded Details
            if (report.expanded) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(top: 16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade100),
                  ),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      'Status',
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: getStatusColor(report.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          report.status,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: getStatusTextColor(report.status),
                          ),
                        ),
                      ),
                    ),
                    _buildDetailRow('Created', report.created),
                    _buildDetailRow('Last Modified', report.lastModified),
                    _buildDetailRow('Downloads', report.downloads.toString()),
                    _buildDetailRow(
                      'Visibility',
                      Text(
                        report.visibility,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: report.visibility == 'Public'
                              ? Colors.green.shade700
                              : Colors.orange.shade700,
                        ),
                      ),
                    ),
                    _buildDetailRow('Author', report.author),
                    const SizedBox(height: 8),
                    Text(
                      report.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Preview Button
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => handlePreview(report.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFBEF264),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.remove_red_eye_outlined),
                    SizedBox(width: 8),
                    Text(
                      'Preview',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          value is Widget
              ? value
              : Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
            ),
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