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

  // Controllers & Focus
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _isSearchActive = false;
  bool _showScrollToTop = false; // State for FAB visibility

  // Real-time subscription for reports updates
  var _reportsSubscription;

  // Firebase Data
  List<Map<String, dynamic>> _allReports = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() => _isSearchActive = _searchFocusNode.hasFocus);
    });

    // Listener for Scroll-to-Top button
    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_showScrollToTop) {
        setState(() => _showScrollToTop = true);
      } else if (_scrollController.offset <= 300 && _showScrollToTop) {
        setState(() => _showScrollToTop = false);
      }
    });
    _setupReportsListener();
  }

  void _setupReportsListener() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    _reportsSubscription = FirebaseFirestore.instance
        .collection('reports')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .listen(
          (QuerySnapshot snapshot) {
            final mapped = snapshot.docs.map((doc) {
              final report = doc.data() as Map<String, dynamic>;
              final isActive = report['isActive'] ?? false;
              String status = report['status'] ?? 'Draft';
              if (isActive) status = 'Published';

              return {
                'id': doc.id,
                'title': report['reportTitle'] ?? 'Untitled Report',
                'type': report['category'] ?? 'General',
                'status': status,
                'date': _formatDate(report['createdAt']),
                'downloads': report['downloads'] ?? 0,
                'visibility': isActive ? 'Public' : 'Team',
                'isActive': isActive,
                'isExpanded': false,
                // Keep raw data for editing
                'raw_description': report['description'],
                'raw_author': report['authorName'],
              };
            }).toList();

            if (mounted) {
              setState(() {
                _allReports = mapped;
                _isLoading = false;
              });
            }
          },
          onError: (e) {
            if (mounted) {
              setState(() {
                _errorMessage = 'Failed to load reports: $e';
                _isLoading = false;
              });
            }
          },
        );
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final reports = await FirebaseService.getAllReports();
      if (mounted) {
        setState(() {
          _allReports = reports.map((report) {
            final isActive = report['isActive'] ?? false;
            // Ensure status string matches active state if ambiguous
            String status = report['status'] ?? 'Draft';
            if (isActive) status = 'Published';

            return {
              'id': report['id'],
              'title': report['reportTitle'] ?? 'Untitled Report',
              'type': report['category'] ?? 'General',
              'status': status,
              'date': _formatDate(report['createdAt']),
              'downloads': 0,
              'visibility': isActive ? 'Public' : 'Team',
              'isActive': isActive,
              'isExpanded': false,
              // Keep raw data for editing
              'raw_description': report['description'],
              'raw_author': report['authorName'],
            };
          }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load reports: $e';
          _isLoading = false;
        });
      }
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
    _reportsSubscription?.cancel();
    super.dispose();
  }

  // --- LOGIC ---
  List<Map<String, dynamic>> get _processedReports {
    var list = _allReports.where((r) {
      // 1. IMPROVED FILTER: Use contains instead of strict equality
      if (_selectedFilter != 'All') {
        if (!r['type'].toString().contains(_selectedFilter)) return false;
      }

      // 2. IMPROVED SEARCH: Search Title AND Type
      if (_searchQuery.isNotEmpty) {
        final title = r['title'].toString().toLowerCase();
        final type = r['type'].toString().toLowerCase();
        if (!title.contains(_searchQuery) && !type.contains(_searchQuery)) {
          return false;
        }
      }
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

  // --- ACTIONS ---

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _navigateToCreate() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const CreateReport()));
    _loadReports();
  }

  Future<void> _editReport(Map<String, dynamic> report) async {
    try {
      // Fetch full report data from Firebase including images and captions
      final fullReportData = await FirebaseService.getReport(report['id']);

      if (fullReportData != null) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                CreateReport(existingReportData: fullReportData),
          ),
        );
        _loadReports();
      } else {
        _showSnackBar('Failed to load report data', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error loading report editor: $e', isError: true);
    }
  }

  Future<void> _exportReport(String reportId) async {
    try {
      _showSnackBar('Generating PDF...', duration: 2);
      final reportData = await FirebaseService.getReport(reportId);
      if (reportData == null) return;
      await PdfExportHelper.generateAndExportPdf(reportData: reportData);
      _showSnackBar('PDF generated successfully!', isSuccess: true);
    } catch (e) {
      _showSnackBar('Failed to export', isError: true);
    }
  }

  Future<void> _deleteReport(String id) async {
    HapticFeedback.mediumImpact();
    final index = _allReports.indexWhere((element) => element['id'] == id);
    if (index == -1) return;

    final deletedItem = _allReports[index];
    setState(() => _allReports.removeAt(index));

    try {
      await FirebaseService.deleteReport(id);
      _showSnackBar("Report deleted");
    } catch (e) {
      setState(() => _allReports.insert(index, deletedItem));
      _showSnackBar("Failed to delete", isError: true);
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
            : kDarkBlue,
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
          // Scroll-To-Top Button
          floatingActionButton: _showScrollToTop
              ? FloatingActionButton(
                  onPressed: _scrollToTop,
                  backgroundColor: kPrimaryGreen,
                  mini: true,
                  child: const Icon(
                    Icons.arrow_upward_rounded,
                    color: kDarkBlue,
                  ),
                )
              : null,
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            // Pull-to-Refresh Wrapper
            child: RefreshIndicator(
              onRefresh: _loadReports,
              color: kPrimaryGreen,
              backgroundColor: Colors.white,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  // 1. APP BAR
                  SliverAppBar(
                    backgroundColor: kBackground,
                    surfaceTintColor: Colors.transparent,
                    pinned: true,
                    floating: true,
                    expandedHeight: 240.0,
                    collapsedHeight: 70,
                    automaticallyImplyLeading: false,
                    flexibleSpace: FlexibleSpaceBar(
                      collapseMode: CollapseMode.parallax,
                      background: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 45),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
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
                                _buildSortButton(),
                              ],
                            ),
                            const SizedBox(height: 15),
                            _buildSmartSearchBar(),
                          ],
                        ),
                      ),
                    ),
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(60),
                      child: _buildFilterChips(),
                    ),
                  ),

                  // 2. CONTENT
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
                        padding: const EdgeInsets.only(
                          bottom: 80.0,
                          top: 10,
                        ), // Extra padding for FAB
                        child: _buildPaginationControls(_totalPages),
                      ),
                    ),

                  // Spacer for bottom scrolling
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- WIDGETS ---

  Widget _buildSmartSearchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
        onChanged: (val) => setState(() {
          _searchQuery = val.toLowerCase();
          _currentPage = 1;
        }),
        style: GoogleFonts.poppins(
          fontSize: 15,
          color: kDarkBlue,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: kPrimaryGreen,
        decoration: InputDecoration(
          prefixIcon: Icon(
            _isSearchActive
                ? Icons.manage_search_rounded
                : Icons.search_rounded,
            color: _isSearchActive ? kPrimaryGreen : Colors.grey[400],
          ),
          hintText: "Search title or category...",
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          suffixIcon: _searchQuery.isNotEmpty
              ? GestureDetector(
                  onTap: () => setState(() {
                    _searchController.clear();
                    _searchQuery = '';
                  }),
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
              padding: const EdgeInsets.symmetric(horizontal: 22),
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

  Widget _buildEmptyState() {
    bool isFiltered = _selectedFilter != 'All' || _searchQuery.isNotEmpty;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            isFiltered ? "No matching reports" : "No reports yet",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: kDarkBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isFiltered
                ? "Try adjusting your filters"
                : "Create your first report now",
            style: GoogleFonts.poppins(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          if (isFiltered)
            TextButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text("Clear Filters"),
              style: TextButton.styleFrom(foregroundColor: kPrimaryGreen),
            )
          else
            ElevatedButton.icon(
              onPressed: _navigateToCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text("Create Report"),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryGreen,
                foregroundColor: kDarkBlue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() =>
      const Center(child: CircularProgressIndicator(color: kPrimaryGreen));

  Widget _buildErrorState() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline_rounded, color: kErrorRed, size: 40),
        const SizedBox(height: 10),
        Text(
          "Failed to load data",
          style: GoogleFonts.poppins(
            color: kDarkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(onPressed: _loadReports, child: const Text("Retry")),
      ],
    ),
  );

  Widget _buildSortButton() {
    return PopupMenuButton<String>(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: const Icon(
          Icons.filter_list_rounded,
          color: kDarkBlue,
          size: 22,
        ),
      ),
      onSelected: (val) => setState(() => _sortOption = val),
      itemBuilder: (context) => [
        PopupMenuItem(value: 'Newest', child: Text("Newest")),
        PopupMenuItem(value: 'Oldest', child: Text("Oldest")),
        PopupMenuItem(value: 'A-Z', child: Text("A-Z")),
      ],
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
        confirmDismiss: (_) => _showDeleteDialog(),
        onDismissed: (_) => _deleteReport(report['id']),
        child: _ReportCard(
          report: report,
          onExpand: () =>
              setState(() => report['isExpanded'] = !report['isExpanded']),
          onToggleActive: (val) async {
            // --- UPDATED PUBLISH LOGIC ---
            String newStatusLabel;
            String feedbackMessage;
            Map<String, dynamic> updateData = {};

            if (val) {
              // Publishing: save current status and set to Published
              final currentStatus = report['status'] ?? 'Draft';
              newStatusLabel = 'Published';
              feedbackMessage = "Published to Public";
              updateData = {
                'isActive': true,
                'status': 'Published',
                'originalStatus': currentStatus, // Store original status
              };
            } else {
              // Unpublishing: restore from originalStatus field
              try {
                final doc = await FirebaseFirestore.instance
                    .collection('reports')
                    .doc(report['id'])
                    .get();
                final data = doc.data();
                // Restore from originalStatus field, fallback to Draft
                newStatusLabel = data?['originalStatus'] ?? 'Draft';
                feedbackMessage = "Reverted to $newStatusLabel";
                updateData = {'isActive': false, 'status': newStatusLabel};
              } catch (e) {
                newStatusLabel = 'Draft';
                feedbackMessage = "Reverted to Draft";
                updateData = {'isActive': false, 'status': 'Draft'};
              }
            }

            // Store old values for rollback
            final oldIsActive = report['isActive'];
            final oldStatus = report['status'];
            final oldVisibility = report['visibility'];

            // 1. Optimistic UI Update
            setState(() {
              report['isActive'] = val;
              report['status'] = newStatusLabel;
              report['visibility'] = val ? 'Public' : 'Team';
            });

            try {
              // 2. Update Firestore (Sync isActive AND status string)
              await FirebaseFirestore.instance
                  .collection('reports')
                  .doc(report['id'])
                  .update(updateData);

              // 3. Feedback
              _showSnackBar(feedbackMessage, isSuccess: val);
            } catch (e) {
              // Revert on failure
              setState(() {
                report['isActive'] = oldIsActive;
                report['status'] = oldStatus;
                report['visibility'] = oldVisibility;
              });
              _showSnackBar("Update failed", isError: true);
            }
          },
          onDelete: () async {
            if (await _showDeleteDialog() == true) _deleteReport(report['id']);
          },
          onEdit: () => _editReport(report),
          onExport: () => _exportReport(report['id']),
        ),
      ),
    );
  }

  Future<bool?> _showDeleteDialog() => showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        "Delete Report?",
        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
      ),
      content: Text(
        "This cannot be undone.",
        style: GoogleFonts.poppins(fontSize: 14),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kErrorRed),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text("Delete", style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );

  Widget _buildPaginationControls(int totalPages) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(
            Icons.chevron_left_rounded,
            color: _currentPage > 1 ? kDarkBlue : Colors.grey,
          ),
          onPressed: _currentPage > 1
              ? () => setState(() => _currentPage--)
              : null,
        ),
        Text(
          "Page $_currentPage / $totalPages",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: Icon(
            Icons.chevron_right_rounded,
            color: _currentPage < totalPages ? kDarkBlue : Colors.grey,
          ),
          onPressed: _currentPage < totalPages
              ? () => setState(() => _currentPage++)
              : null,
        ),
      ],
    );
  }
}

// ==========================================
//   ENHANCED CARD WIDGET
// ==========================================
class _ReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onExpand, onDelete, onEdit, onExport;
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

    // Logic for Status Display
    // Ensure "Published" is Green and "Draft" is Grey/Orange
    String statusText = report['status'];
    Color statusColor;
    if (statusText.toLowerCase() == 'published') {
      statusColor = kPrimaryGreen;
    } else if (statusText.toLowerCase() == 'ongoing') {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.grey;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(
          color: isExpanded ? kPrimaryGreen : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isExpanded ? 0.15 : 0.08),
            blurRadius: isExpanded ? 20 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. HEADER
          InkWell(
            onTap: onExpand,
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(kBorderRadius),
              bottom: Radius.circular(isExpanded ? 0 : kBorderRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            statusText.toUpperCase(),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: statusColor == kPrimaryGreen
                                  ? Colors.green[700]
                                  : (statusColor == Colors.orange
                                        ? Colors.orange[800]
                                        : Colors.grey[600]),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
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
                        Text(
                          report['type'],
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: isActive,
                    onChanged: onToggleActive,
                    activeColor: kPrimaryGreen,
                  ),
                ],
              ),
            ),
          ),

          // 2. EXPANDED CONTENT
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
                      _buildInfoRow(
                        Icons.calendar_today_rounded,
                        "Date: ${report['date']}",
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        Icons.visibility_outlined,
                        "Visibility: ${isActive ? 'Public' : 'Team Only'}",
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              Icons.edit_outlined,
                              "Edit",
                              onEdit,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildActionButton(
                              Icons.ios_share_rounded,
                              "Export",
                              onExport,
                            ),
                          ),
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

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[400]),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: kDarkBlue,
        side: BorderSide(color: Colors.grey.shade300),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
