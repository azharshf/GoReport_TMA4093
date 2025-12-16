import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For HapticFeedback
import 'package:google_fonts/google_fonts.dart';
import '../common/change_language_screen.dart'; 
import '../../services/language_service.dart'; 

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

  // Mock Data
  final List<Map<String, dynamic>> _allReports = [
    { "id": "1", "title": "Mobile App Design", "type": "Project", "status": "Published", "date": "2024-02-15", "downloads": 89, "visibility": "Public", "isActive": true, "isExpanded": false },
    { "id": "2", "title": "UI/UX Research Report", "type": "Progress", "status": "Draft", "date": "2024-02-10", "downloads": 0, "visibility": "Private", "isActive": false, "isExpanded": false },
    { "id": "3", "title": "Monthly Board Meeting", "type": "Event", "status": "Published", "date": "2024-02-05", "downloads": 12, "visibility": "Team", "isActive": true, "isExpanded": false },
    { "id": "4", "title": "App UX Planning", "type": "Project", "status": "Draft", "date": "2024-01-28", "downloads": 5, "visibility": "Private", "isActive": false, "isExpanded": false },
    { "id": "5", "title": "Q4 Progress Review", "type": "Progress", "status": "Published", "date": "2024-01-20", "downloads": 45, "visibility": "Public", "isActive": true, "isExpanded": false },
    { "id": "6", "title": "Site Visit Safety Check", "type": "Visit", "status": "Published", "date": "2024-01-15", "downloads": 32, "visibility": "Public", "isActive": true, "isExpanded": false },
    { "id": "7", "title": "Client Feedback Loop", "type": "Progress", "status": "Draft", "date": "2024-01-10", "downloads": 0, "visibility": "Team", "isActive": false, "isExpanded": false },
    { "id": "8", "title": "Annual Budget", "type": "Project", "status": "Published", "date": "2024-01-05", "downloads": 120, "visibility": "Team", "isActive": true, "isExpanded": false },
  ];

  @override
  void initState() {
    super.initState();
    // Animation listener for search bar focus
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchActive = _searchFocusNode.hasFocus;
      });
    });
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
      if (_selectedFilter != 'All' && r['type'] != _selectedFilter) return false;
      if (_searchQuery.isNotEmpty && !r['title'].toString().toLowerCase().contains(_searchQuery)) return false;
      return true;
    }).toList();

    list.sort((a, b) {
      switch (_sortOption) {
        case 'Oldest': return a['date'].compareTo(b['date']);
        case 'A-Z': return a['title'].compareTo(b['title']);
        case 'Newest': default: return b['date'].compareTo(a['date']);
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

  int get _totalPages => (_processedReports.isEmpty) ? 1 : (_processedReports.length / _itemsPerPage).ceil();

  void _deleteReport(String id) {
    HapticFeedback.mediumImpact();
    final index = _allReports.indexWhere((element) => element['id'] == id);
    if (index == -1) return;
    
    final deletedItem = _allReports[index];

    setState(() {
      _allReports.removeAt(index);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Report deleted", style: GoogleFonts.poppins()), 
        action: SnackBarAction(
          label: "Undo", 
          textColor: kPrimaryGreen,
          onPressed: () => setState(() => _allReports.insert(index, deletedItem))
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
                     )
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
                            t('reports') == 'reports' ? "Reports Backlog" : t('reports'),
                            style: GoogleFonts.poppins(
                              fontSize: 28, 
                              fontWeight: FontWeight.bold, 
                              color: kDarkBlue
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
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  sliver: reportsToShow.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmptyState(),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final report = reportsToShow[index];
                              return _buildDismissibleReportCard(report);
                            },
                            childCount: reportsToShow.length,
                          ),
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
      }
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
            color: _isSearchActive ? kPrimaryGreen.withOpacity(0.15) : Colors.grey.withOpacity(0.06),
            blurRadius: _isSearchActive ? 12 : 15,
            offset: const Offset(0, 5),
          )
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
        style: GoogleFonts.poppins(fontSize: 15, color: kDarkBlue, fontWeight: FontWeight.w500),
        cursorColor: kPrimaryGreen,
        decoration: InputDecoration(
          // Animated search icon
          prefixIcon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              _isSearchActive ? Icons.manage_search_rounded : Icons.search_rounded,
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
                  child: const Icon(Icons.close_rounded, size: 16, color: Colors.grey),
                ),
              )
            : null
        ),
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
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20)]),
            child: Icon(Icons.search_off_rounded, size: 40, color: Colors.grey[400]),
          ),
          const SizedBox(height: 16),
          Text("No reports found", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: kDarkBlue)),
          const SizedBox(height: 8),
          Text("Try adjusting your filters", style: GoogleFonts.poppins(color: Colors.grey[500])),
          const SizedBox(height: 20),
          if (_selectedFilter != 'All' || _searchQuery.isNotEmpty)
            TextButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.refresh),
              label: const Text("Clear Filters"),
              style: TextButton.styleFrom(foregroundColor: kPrimaryGreen),
            )
        ],
      ),
    );
  }

  Widget _buildSortButton() {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]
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
        separatorBuilder: (_,__) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() { _selectedFilter = filter; _currentPage = 1; });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? kDarkBlue : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: isSelected ? kDarkBlue : Colors.grey.shade200),
                boxShadow: isSelected 
                  ? [BoxShadow(color: kDarkBlue.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))] 
                  : [],
              ),
              child: Text(
                filter,
                style: GoogleFonts.poppins(
                  color: isSelected ? Colors.white : Colors.grey[600],
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13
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
              Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
          onExpand: () => setState(() => report['isExpanded'] = !report['isExpanded']),
          onToggleActive: (val) {
             HapticFeedback.selectionClick();
             setState(() => report['isActive'] = val);
          },
          onDelete: () async {
            if (await _showDeleteDialog() == true) {
              _deleteReport(report['id']);
            }
          },
        ),
      ),
    );
  }

  Future<bool?> _showDeleteDialog() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Delete Report?", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("Are you sure? This will remove the report permanently.", style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false), 
            child: Text("Cancel", style: GoogleFonts.poppins(color: Colors.grey[600]))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kErrorRed, 
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
            ),
            onPressed: () => Navigator.of(ctx).pop(true), 
            child: Text("Delete", style: GoogleFonts.poppins(fontWeight: FontWeight.w600))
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
            style: GoogleFonts.poppins(color: kDarkBlue, fontWeight: FontWeight.w600, fontSize: 14),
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

  Widget _buildCirclePageBtn({required IconData icon, required bool isEnabled, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(30),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: isEnabled ? 1.0 : 0.3,
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: isEnabled ? kDarkBlue : Colors.grey[300],
              shape: BoxShape.circle,
              boxShadow: isEnabled ? [BoxShadow(color: kDarkBlue.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 2))] : null,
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
      child: Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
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
  final Function(bool) onToggleActive;

  const _ReportCard({
    required this.report,
    required this.onExpand,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    bool isExpanded = report['isExpanded'];
    bool isActive = report['isActive'];

    // Status Styling
    Color statusBg, statusText;
    switch(report['status']) {
      case 'Published': 
        statusBg = const Color(0xFFE8F5E9); 
        statusText = const Color(0xFF2E7D32); 
        break;
      case 'Draft': 
        statusBg = const Color(0xFFFFF8E1); 
        statusText = const Color(0xFFF57F17); 
        break;
      default: 
        statusBg = Colors.grey[100]!; 
        statusText = Colors.grey[600]!;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(
          color: isExpanded ? kPrimaryGreen : Colors.transparent, 
          width: 1.5
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9EA3B0).withOpacity(isExpanded ? 0.15 : 0.08),
            blurRadius: isExpanded ? 20 : 10,
            offset: const Offset(0, 4),
          )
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
                bottom: Radius.circular(isExpanded ? 0 : kBorderRadius)
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // Icon Box
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: kBackground,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(_getIconForType(report['type']), color: kDarkBlue, size: 24),
                    ),
                    const SizedBox(width: 16),
                    // Title & Meta
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report['title'],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15, color: kDarkBlue),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(6)),
                                child: Text(
                                  report['status'].toUpperCase(), 
                                  style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: statusText)
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(report['type'], style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[400])),
                            ],
                          )
                        ],
                      ),
                    ),
                    // Expand Icon
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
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
                Divider(height: 1, color: Colors.grey[100], indent: 20, endIndent: 20),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Date & Visibility
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetailRow(Icons.calendar_today_rounded, report['date']),
                          _buildDetailRow(Icons.visibility_outlined, report['visibility']),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Downloads & Active Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetailRow(Icons.download_rounded, "${report['downloads']} Downloads"),
                          Row(
                            children: [
                              Text(isActive ? "Active" : "Inactive", style: GoogleFonts.poppins(fontSize: 12, color: isActive ? kPrimaryGreen : Colors.grey)),
                              const SizedBox(width: 8),
                              SizedBox(
                                height: 24,
                                child: Switch(
                                  value: isActive,
                                  onChanged: onToggleActive,
                                  activeColor: kPrimaryGreen,
                                  inactiveThumbColor: Colors.grey[400],
                                  inactiveTrackColor: Colors.grey[200],
                                ),
                              )
                            ],
                          )
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Actions
                      Row(
                        children: [
                          Expanded(child: _buildActionButton(icon: Icons.edit_outlined, label: "Edit", onTap: (){})),
                          const SizedBox(width: 10),
                          Expanded(child: _buildActionButton(icon: Icons.ios_share_rounded, label: "Export", onTap: (){})),
                          const SizedBox(width: 10),
                          _buildDeleteButton(),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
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
        Text(text, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: kDarkBlue,
        side: BorderSide(color: Colors.grey.shade300),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)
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
        child: const Icon(Icons.delete_outline_rounded, color: kErrorRed, size: 20),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch(type) {
      case 'Project': return Icons.folder_open_rounded;
      case 'Event': return Icons.event_available_rounded;
      case 'Visit': return Icons.place_outlined;
      case 'Progress': return Icons.pie_chart_outline_rounded;
      default: return Icons.article_outlined;
    }
  }
}