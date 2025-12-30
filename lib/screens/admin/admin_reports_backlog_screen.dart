import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/language_service.dart';
import '../../services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_create_report_screen.dart';
import '../../helpers/pdf_export_helper.dart';

// --- THEME CONSTANTS ---
const Color kPrimaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kBackground = Color(0xFFF4F6FA);
const Color kSurface = Colors.white;
const Color kErrorRed = Color(0xFFFF5252);
const double kBorderRadius = 20.0;

class ReportsBacklogScreen extends StatefulWidget {
  // Removed showBackButton parameter as requested
  const ReportsBacklogScreen({super.key});

  @override
  State<ReportsBacklogScreen> createState() => _ReportsBacklogScreenState();
}

class _ReportsBacklogScreenState extends State<ReportsBacklogScreen> {
  // --- STATE ---
  String _selectedFilter = 'All';
  String _searchQuery = '';
  String _sortOption = 'Newest';
  int _currentPage = 1;
  final int _itemsPerPage = 6;

  // Controllers & Focus for Smart Search
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchActive = false;

  // Firebase Data
  List<Map<String, dynamic>> _allReports = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Animation listener for search bar focus
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchActive = _searchFocusNode.hasFocus;
      });
    });
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final reports = await FirebaseService.getAllReports();
      setState(() {
        _allReports = reports.map((report) {
          // Map Firebase fields to card format
          final isActive = report['isActive'] ?? false;
          return {
            'id': report['id'],
            'title': report['reportTitle'] ?? 'Untitled Report',
            'type': report['category'] ?? 'N/A',
            'status': report['status'] ?? 'draft',
            'date': _formatDate(report['createdAt']),
            'downloads': 0, // Not stored in Firebase yet
            'visibility': isActive ? 'Public' : 'Team',
            'isActive': isActive,
            'isExpanded': false,
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load reports: $e';
        _isLoading = false;
      });
    }
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      if (timestamp is Timestamp) {
        final date = timestamp.toDate();
        return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      }
      return timestamp.toString();
    } catch (e) {
      return 'N/A';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // --- LOGIC ---
  List<Map<String, dynamic>> get _processedReports {
    var list = _allReports.where((r) {
      if (_selectedFilter != 'All' && r['type'] != _selectedFilter)
        return false;
      if (_searchQuery.isNotEmpty &&
          !r['title'].toString().toLowerCase().contains(_searchQuery))
        return false;
      return true;
    }).toList();

    list.sort((a, b) {
      switch (_sortOption) {
        case 'Oldest':
          return a['date'].compareTo(b['date']);
        case 'A-Z':
          return a['title'].compareTo(b['title']);
        case 'Newest':
        default:
          return b['date'].compareTo(a['date']);
      }
    });
    return list;
  }

  List<Map<String, dynamic>> get _paginatedReports {
    final list = _processedReports;
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    if (startIndex >= list.length) return [];
    final endIndex = (startIndex + _itemsPerPage).clamp(0, list.length);
    return list.sublist(startIndex, endIndex);
  }

  int get _totalPages => (_processedReports.isEmpty)
      ? 1
      : (_processedReports.length / _itemsPerPage).ceil();

  Future<void> _editReport(String reportId) async {
    try {
      // Fetch full report data from Firebase
      final reportData = await FirebaseService.getReport(reportId);

      if (reportData == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Report not found', style: GoogleFonts.poppins()),
              backgroundColor: kErrorRed,
            ),
          );
        }
        return;
      }

      // Navigate to create screen with report data
      if (mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CreateReport(existingReportData: reportData),
          ),
        );
        // Reload reports after returning from edit
        _loadReports();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to load report: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: kErrorRed,
          ),
        );
      }
    }
  }

  Future<void> _exportReport(String reportId) async {
    try {
      _showSnackBar('Generating PDF...', duration: 2);

      final reportData = await FirebaseService.getReport(reportId);

      if (reportData == null) {
        _showSnackBar('Report not found', isError: true);
        return;
      }

      await PdfExportHelper.generateAndExportPdf(reportData: reportData);

      _showSnackBar('PDF generated successfully!', isSuccess: true);
    } catch (e) {
      print('Error exporting report: $e');
      _showSnackBar('Failed to export: $e', isError: true);
    }
  }

  Future<void> _deleteReport(String id) async {
    HapticFeedback.mediumImpact();
    final index = _allReports.indexWhere((element) => element['id'] == id);
    if (index == -1) return;

    final deletedItem = _allReports[index];

    setState(() {
      _allReports.removeAt(index);
    });

    try {
      await FirebaseService.deleteReport(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Report deleted", style: GoogleFonts.poppins()),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _allReports.insert(index, deletedItem);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to delete: $e", style: GoogleFonts.poppins()),
            backgroundColor: kErrorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedFilter = 'All';
      _currentPage = 1;
    });
    FocusScope.of(context).unfocus();
  }

  void _showSnackBar(
    String message, {
    bool isError = false,
    bool isSuccess = false,
    int duration = 3,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: isError
            ? kErrorRed
            : isSuccess
            ? kPrimaryGreen
            : null,
        duration: Duration(seconds: duration),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportsToShow = _paginatedReports;

    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: kBackground,
          // GestureDetector closes keyboard when tapping background
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                // 1. IMPROVED HEADER (Fixed Layout)
                SliverAppBar(
                  backgroundColor: kBackground,
                  surfaceTintColor: Colors.transparent,
                  pinned: true,
                  floating: true,
                  // FIX: Increased height to 240 to prevent search bar being covered
                  expandedHeight: 240.0,
                  collapsedHeight: 70,
                  automaticallyImplyLeading: false, // REMOVED BACK BUTTON

                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 24.0, top: 10),
                      child: _buildSortButton(),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    background: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 60), // Status bar padding
                          Text(
                            t('reports') == 'reports'
                                ? "Reports Backlog"
                                : t('reports'),
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: kDarkBlue,
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Search bar is now safely positioned
                          _buildSmartSearchBar(t),
                        ],
                      ),
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(60),
                    child: _buildFilterChips(),
                  ),
                ),

                // 2. REPORT LIST
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  sliver: _isLoading
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildLoadingState(),
                        )
                      : _errorMessage != null
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildErrorState(),
                        )
                      : reportsToShow.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmptyState(),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final report = reportsToShow[index];
                            return _buildDismissibleReportCard(report);
                          }, childCount: reportsToShow.length),
                        ),
                ),

                // 3. PAGINATION
                if (_totalPages > 1)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 40.0, top: 10),
                      child: _buildPaginationControls(_totalPages),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- WIDGETS ---

  // Improved Smart Search Bar
  Widget _buildSmartSearchBar(Function t) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        // Active state glow effect
        border: _isSearchActive
            ? Border.all(color: kPrimaryGreen, width: 1.5)
            : Border.all(color: Colors.transparent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _isSearchActive
                ? kPrimaryGreen.withOpacity(0.15)
                : Colors.grey.withOpacity(0.06),
            blurRadius: _isSearchActive ? 12 : 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => FocusScope.of(context).unfocus(),
        onChanged: (val) {
          setState(() {
            _searchQuery = val.toLowerCase();
            _currentPage = 1;
          });
        },
        style: GoogleFonts.poppins(
          fontSize: 15,
          color: kDarkBlue,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: kPrimaryGreen,
        decoration: InputDecoration(
          // Animated search icon
          prefixIcon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              _isSearchActive
                  ? Icons.manage_search_rounded
                  : Icons.search_rounded,
              key: ValueKey(_isSearchActive),
              color: _isSearchActive ? kPrimaryGreen : Colors.grey[400],
              size: 24,
            ),
          ),
          //TO DO : FIX THIS LET STICK
          hintText: "Search reports by title...",
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          // Clean 'X' button
          suffixIcon: _searchQuery.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(kPrimaryGreen),
          ),
          const SizedBox(height: 20),
          Text(
            "Loading reports...",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: kDarkBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20),
              ],
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: kErrorRed,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Failed to load reports",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kDarkBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? "Unknown error",
            style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadReports,
            icon: const Icon(Icons.refresh),
            label: const Text("Retry"),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryGreen,
              foregroundColor: kDarkBlue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20),
              ],
            ),
            child: Icon(
              Icons.search_off_rounded,
              size: 40,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "No reports found",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kDarkBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Try adjusting your filters",
            style: GoogleFonts.poppins(color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),
          if (_selectedFilter != 'All' || _searchQuery.isNotEmpty)
            TextButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.refresh),
              label: const Text("Clear Filters"),
              style: TextButton.styleFrom(foregroundColor: kPrimaryGreen),
            ),
        ],
      ),
    );
  }

  Widget _buildSortButton() {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10),
        ],
      ),
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.filter_list_rounded, color: kDarkBlue, size: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: kSurface,
        surfaceTintColor: kSurface,
        onSelected: (val) => setState(() => _sortOption = val),
        itemBuilder: (context) => [
          _buildPopupItem('Newest'),
          _buildPopupItem('Oldest'),
          _buildPopupItem('A-Z'),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ["All", "Project", "Progress", "Event", "Visit"];
    return Container(
      height: 45,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _selectedFilter = filter;
                _currentPage = 1;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? kDarkBlue : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isSelected ? kDarkBlue : Colors.grey.shade200,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: kDarkBlue.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Text(
                filter,
                style: GoogleFonts.poppins(
                  color: isSelected ? Colors.white : Colors.grey[600],
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDismissibleReportCard(Map<String, dynamic> report) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Dismissible(
        key: Key(report['id']),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: kErrorRed,
            borderRadius: BorderRadius.circular(kBorderRadius),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                "Delete",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 10),
              Icon(Icons.delete_outline_rounded, color: Colors.white),
            ],
          ),
        ),
        confirmDismiss: (direction) async {
          return await _showDeleteDialog();
        },
        onDismissed: (direction) => _deleteReport(report['id']),
        child: _ReportCard(
          report: report,
          onExpand: () =>
              setState(() => report['isExpanded'] = !report['isExpanded']),
          onToggleActive: (val) async {
            HapticFeedback.selectionClick();
            final oldValue = report['isActive'];
            final oldVisibility = report['visibility'];
            final oldStatus = report['status'];
            setState(() {
              report['isActive'] = val;
              report['visibility'] = val ? 'Public' : 'Team';
              report['status'] = val ? 'published' : 'draft';
            });

            try {
              await FirebaseService.updateReportActiveStatus(
                reportId: report['id'],
                isActive: val,
              );
            } catch (e) {
              setState(() {
                report['isActive'] = oldValue;
                report['visibility'] = oldVisibility;
                report['status'] = oldStatus;
              });
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Failed to update status: $e',
                      style: GoogleFonts.poppins(),
                    ),
                    backgroundColor: kErrorRed,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
          onDelete: () async {
            if (await _showDeleteDialog() == true) {
              _deleteReport(report['id']);
            }
          },
          onEdit: () => _editReport(report['id']),
          onExport: () => _exportReport(report['id']),
        ),
      ),
    );
  }

  Future<bool?> _showDeleteDialog() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Delete Report?",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Are you sure? This will remove the report permanently.",
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              "Cancel",
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kErrorRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              "Delete",
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls(int totalPages) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildCirclePageBtn(
          icon: Icons.chevron_left_rounded,
          isEnabled: _currentPage > 1,
          onTap: () => setState(() => _currentPage--),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            "Page $_currentPage / $totalPages",
            style: GoogleFonts.poppins(
              color: kDarkBlue,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        _buildCirclePageBtn(
          icon: Icons.chevron_right_rounded,
          isEnabled: _currentPage < totalPages,
          onTap: () => setState(() => _currentPage++),
        ),
      ],
    );
  }

  Widget _buildCirclePageBtn({
    required IconData icon,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(30),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: isEnabled ? 1.0 : 0.3,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isEnabled ? kDarkBlue : Colors.grey[300],
              shape: BoxShape.circle,
              boxShadow: isEnabled
                  ? [
                      BoxShadow(
                        color: kDarkBlue.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(String value) {
    return PopupMenuItem(
      value: value,
      child: Text(
        value,
        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}

// ==========================================
//   IMPROVED CARD WIDGET
// ==========================================
class _ReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onExpand;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onExport;
  final Function(bool) onToggleActive;

  const _ReportCard({
    required this.report,
    required this.onExpand,
    required this.onToggleActive,
    required this.onDelete,
    required this.onEdit,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    bool isExpanded = report['isExpanded'];
    bool isActive = report['isActive'];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(
          color: isExpanded ? kPrimaryGreen : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF9EA3B0,
            ).withOpacity(isExpanded ? 0.15 : 0.08),
            blurRadius: isExpanded ? 20 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. HEADER (Always Visible)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onExpand,
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(kBorderRadius),
                bottom: Radius.circular(isExpanded ? 0 : kBorderRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Row(
                  children: [
                    // Title & Type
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
                              fontSize: 16,
                              color: kDarkBlue,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            report['type'],
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey[500],
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Toggle Switch
                    Transform.scale(
                      scale: 0.85,
                      child: Switch(
                        value: isActive,
                        onChanged: onToggleActive,
                        activeColor: kPrimaryGreen,
                        inactiveThumbColor: Colors.grey[400],
                        inactiveTrackColor: Colors.grey[200],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Expand Icon
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.grey[400],
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. EXPANDED DETAILS
          AnimatedCrossFade(
            firstChild: const SizedBox(height: 0),
            secondChild: Column(
              children: [
                Divider(
                  height: 1,
                  color: Colors.grey[100],
                  indent: 20,
                  endIndent: 20,
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Date & Visibility
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetailRow(
                            Icons.calendar_today_rounded,
                            report['date'],
                          ),
                          _buildDetailRow(
                            Icons.visibility_outlined,
                            report['visibility'],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Downloads & Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetailRow(
                            Icons.download_rounded,
                            "${report['downloads']} Downloads",
                          ),
                          _buildDetailRow(
                            Icons.info_outline_rounded,
                            "Status: ${isActive ? 'Published' : (report['status'] == 'Published' ? 'Draft' : report['status'])}",
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Actions
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.edit_outlined,
                              label: "Edit",
                              onTap: onEdit,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.ios_share_rounded,
                              label: "Export",
                              onTap: onExport,
                            ),
                          ),
                          const SizedBox(width: 10),
                          _buildDeleteButton(),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  // --- HELPER METHODS ---

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[400]),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: kDarkBlue,
        side: BorderSide(color: Colors.grey.shade300),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return InkWell(
      onTap: onDelete,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: kErrorRed.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: kErrorRed,
          size: 20,
        ),
      ),
    );
  }
}
