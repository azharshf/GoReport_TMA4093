import 'dart:ffi';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'public_preview_report.dart';

// --- COLORS ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kBlue = Color(0xFF2962FF);
const Color kLightBg = Color(0xFFF8F9FD);

class PublicSavedReportsScreen extends StatefulWidget {
  const PublicSavedReportsScreen({super.key});

  @override
  _PublicSavedReportsScreenState createState() => _PublicSavedReportsScreenState();
}

class _PublicSavedReportsScreenState extends State<PublicSavedReportsScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final db=FirebaseFirestore.instance;
  late List<SavedReport> _allReports = [];

  //Future<List<SavedReport>> getReports() async {
  Future<void> getReports() async {
    final querySnapshot = await db.collection("reports").get();

    final result = querySnapshot.docs
        .map((doc) => SavedReport.fromMap(doc.data()))
        .toList();

    setState(() {
      _allReports = result;
    });
    //return result;
  }
  @override
  void initState() {
    super.initState();
    getReports();
  }

  List<SavedReport> get _filteredReports {
    // Filter by type and search query
    var reports = _allReports.where((report) {
      bool matchesFilter = _selectedFilter == 'All' || report.category == _selectedFilter;
      bool matchesSearch = _searchQuery.isEmpty ||
          report.projectTitle.toString().toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();

    // Sort: Bookmarked reports on top, then non-bookmarked
    reports.sort((a, b) {
      bool aSaved = a.isSaved ?? false;
      bool bSaved = b.isSaved ?? false;

      if (aSaved && !bSaved) return -1; // a comes first
      if (!aSaved && bSaved) return 1;  // b comes first
      return 0; // maintain original order
    });

    return reports;
  }

  void _toggleSaveReport(int reportId) {
    setState(() {
      int index = _allReports.indexWhere((r) => r.id == reportId);
      if (index != -1) {
        _allReports[index].isSaved = !_allReports[index].isSaved;
      }
    });

    // Show appropriate message
    int index = _allReports.indexWhere((r) => r.id == reportId);
    bool isSaved = index != -1 ? _allReports[index].isSaved : false;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isSaved ? 'Report saved' : 'Report removed from saved'),
        duration: Duration(seconds: 2),
        backgroundColor: kDarkBlue,
      ),
    );
  }

  void _toggleExpandReport(int reportId) {
    setState(() {
      int index = _allReports.indexWhere((r) => r.id == reportId);
      if (index != -1) {
        _allReports[index].isExpanded= !_allReports[index].isExpanded;
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedFilter = 'All';
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildSearchBar(),
              const SizedBox(height: 20),
              _buildFilterSection(),
              const SizedBox(height: 16),
              _buildFilterChips(),
              const SizedBox(height: 16),
              _buildReportsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Text(
      'Saved Reports',
      style: GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: kDarkBlue,
      ),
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
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close, color: Colors.grey[400]),
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                      _searchController.clear();
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'All Reports',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: kDarkBlue,
          ),
        ),
        Text(
          '${_filteredReports.length} result${_filteredReports.length != 1 ? 's' : ''}',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Project', 'Progress', 'Event', 'Visit'];
    return Wrap(
      spacing: 8,
      children: filters.map((filter) {
        final isSelected = _selectedFilter == filter;
        return FilterChip(
          label: Text(filter),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _selectedFilter = filter;
            });
          },
          backgroundColor: Colors.white,
          selectedColor: kBlue,
          labelStyle: GoogleFonts.poppins(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isSelected ? kBlue : Colors.grey[300]!,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReportsList() {
    if (_filteredReports.isEmpty) {
      return _buildEmptyState();
    }

    
    // return FutureBuilder<List<SavedReport>>(
    //   future: getReports(),
    //   builder: (context, snapshot) {
    //     if (snapshot.connectionState == ConnectionState.waiting) {
    //       return const Center(child: CircularProgressIndicator());
    //     }
    //
    //     if (snapshot.hasError) {
    //       return Center(child: Text('Error: ${snapshot.error}'));
    //     }
    //
    //     if (!snapshot.hasData || snapshot.data!.isEmpty) {
    //       return const Center(child: Text('No reports found'));
    //     }
    //
    //     final reports = snapshot.data!;
    //
    //
    //     return ListView.builder(
    //       shrinkWrap: true,
    //       physics: const NeverScrollableScrollPhysics(),
    //       itemCount: reports.length,
    //       itemBuilder: (context, index) {
    //         final report = reports[index];
    //         return _buildReportCard(report);
    //       },
    //     );
    //   },
    // );
    return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _allReports.length,
            itemBuilder: (context, index) {
              final report = _allReports[index];
              return _buildReportCard(report);
            },
          );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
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
            'Try adjusting your search or filter',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _clearFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: kBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Clear Filters',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(SavedReport report) {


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
              report.projectTitle,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: kDarkBlue,
              ),
            ),
            subtitle: Text(
              report.category,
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
                    report.isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: report.isSaved ? primaryGreen : Colors.grey[400],
                  ),
                  onPressed: () => _toggleSaveReport(report.id),
                ),
                IconButton(
                  icon: Icon(
                    report.isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                  onPressed: () => _toggleExpandReport(report.id),
                ),
              ],
            ),
          ),
          if (report.isExpanded) _buildExpandedContent(report),
        ],
     ),
     );
   }

  Widget _buildExpandedContent(SavedReport report) {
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
          _buildDetailRow('Status', report.status, _getStatusColor(report.status)),
          if (report.createdAt != null)
            _buildDetailRow('Created', report.createdAt.toString(), null),
          if (report.updatedAt != null)
            _buildDetailRow('Last Modified', report.updatedAt.toString(), null),
          // _buildDetailRow('Downloads', report['downloads'].toString(), null),
          // _buildDetailRow('Visibility', report['visibility'], Colors.green),
          // _buildDetailRow('Author', report['author'], null),
          if (report.summary != null) ...[
            const SizedBox(height: 12),
            Text(
              report.summary,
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class SavedReport {
  final String category;
  final DateTime createdAt;
  final String projectTitle;
  final String status;
  final String summary;
  final DateTime updatedAt;
  bool isExpanded;
  bool isSaved;
  final int id;

  SavedReport({
    required this.category,
    required this.createdAt,
    required this.projectTitle,
    required this.status,
    required this.summary,
    required this.updatedAt,
    this.isExpanded=false,
    this.isSaved=false,
    required this.id,
  });


  factory SavedReport.fromMap(Map<String, dynamic> data) {
    Random rng=new Random();
    return SavedReport(
      category: data['category'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      projectTitle: data['projectTitle'] ?? '',
      status: data['status'] ?? '',
      summary: data['summary'] ?? '',
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isExpanded: data['isExpanded']??false,
      isSaved: data['isSaved']??false,
      id:rng.nextInt(100)
    );
  }
}

