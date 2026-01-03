import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../common/change_language_screen.dart';
import '../../services/language_service.dart';

// --- THEME CONSTANTS ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);
const Color kGreyText = Color(0xFF9E9E9E);
const Color kRedError = Color(0xFFFF5252);
const Color kAccentBlue = Color(0xFF4A6CF7);
const Color kYellowStar = Color(0xFFFFB74D);

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _selectedFilter = 'All';
  bool _isLoading = true;

  // Sample notification data with better avatar URLs and actions
  List<Map<String, dynamic>> _allNotifications = [
    {
      "id": 1,
      "type": "comment",
      "title": "Report: Monthly Board Meeting",
      "subtitle": "Admin commented on your report",
      "content": "Great work on the financial analysis section!",
      "time": "2 hours ago",
      "isUnread": true,
      "hasImage": false,
      "category": "Following",
      "avatar": "https://api.dicebear.com/7.x/avataaars/svg?seed=Admin",
      "priority": "medium",
      "action": "view_report",
    },
    {
      "id": 2,
      "type": "mention",
      "title": "Program: Campus to Career",
      "subtitle": "Azrul Naim mentioned you",
      "content": "Can you review the marketing materials?",
      "time": "8 hours ago",
      "isUnread": true,
      "hasImage": false,
      "category": "@Mentions",
      "avatar": "https://api.dicebear.com/7.x/avataaars/svg?seed=Azrul",
      "priority": "high",
      "action": "open_task",
    },
    {
      "id": 3,
      "type": "ai",
      "title": "AI Assistant completed captioning",
      "subtitle": "Your document has been processed",
      "content": "All images have been automatically captioned",
      "time": "Yesterday at 10:00 AM",
      "isUnread": false,
      "hasImage": true,
      "category": "Assign by me",
      "avatar": "https://api.dicebear.com/7.x/bottts/svg?seed=AI",
      "priority": "low",
      "action": "open_document",
    },
    {
      "id": 4,
      "type": "event",
      "title": "Event Reminder: Team Sync",
      "subtitle": "Tomorrow at 9:00 AM",
      "content": "Weekly team synchronization meeting",
      "time": "Yesterday at 07:50 AM",
      "isUnread": false,
      "hasImage": false,
      "category": "Following",
      "avatar": "https://api.dicebear.com/7.x/avataaars/svg?seed=Calendar",
      "priority": "high",
      "action": "add_to_calendar",
    },
    {
      "id": 5,
      "type": "system",
      "title": "System Update Completed",
      "subtitle": "New features available",
      "content": "Version 2.1.0 with improved reporting is now live",
      "time": "2 days ago",
      "isUnread": false,
      "hasImage": false,
      "category": "System",
      "avatar": "https://api.dicebear.com/7.x/bottts/svg?seed=System",
      "priority": "medium",
      "action": "view_changelog",
    },
    {
      "id": 6,
      "type": "success",
      "title": "Report Approved",
      "subtitle": "Your monthly report has been approved",
      "content": "Great work on the detailed analysis!",
      "time": "3 days ago",
      "isUnread": false,
      "hasImage": true,
      "category": "System",
      "avatar": "https://api.dicebear.com/7.x/avataaars/svg?seed=Manager",
      "priority": "medium",
      "action": "view_report",
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => _isLoading = false);
  }

  List<Map<String, dynamic>> get _filteredNotifications {
    if (_selectedFilter == 'All') return _allNotifications;
    return _allNotifications
        .where((n) => n['category'] == _selectedFilter)
        .toList();
  }

  int get _unreadCount {
    return _allNotifications.where((n) => n['isUnread']).length;
  }

  void _markAllAsRead() {
    setState(() {
      for (var n in _allNotifications) {
        n['isUnread'] = false;
      }
    });
    _showSuccessSnackBar("All notifications marked as read");
  }

  void _clearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Clear All Notifications",
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to clear all notifications?",
            style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel",
                style: GoogleFonts.poppins(
                    color: Colors.grey[600], fontWeight: FontWeight.w500)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _allNotifications.clear();
              });
              Navigator.pop(context);
              _showSuccessSnackBar("All notifications cleared");
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kRedError,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text("Clear All",
                style: GoogleFonts.poppins(
                    color: Colors.white, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  void _deleteItem(int id) {
    setState(() {
      _allNotifications.removeWhere((item) => item['id'] == id);
    });
    _showSuccessSnackBar("Notification deleted");
  }

  void _handleNotificationAction(Map<String, dynamic> notification) {
    // Mark as read
    setState(() {
      notification['isUnread'] = false;
    });
    
    // Handle different actions without navigating to new page
    final action = notification['action'];
    final title = notification['title'];
    
    switch (action) {
      case 'view_report':
        _showActionDialog(
          "View Report",
          "Would you like to open '$title'?",
          Icons.description_rounded,
          primaryGreen,
        );
        break;
      case 'open_task':
        _showActionDialog(
          "Open Task",
          "Opening task details for '$title'",
          Icons.task_alt_rounded,
          kAccentBlue,
        );
        break;
      case 'open_document':
        _showActionDialog(
          "Open Document",
          "Opening the processed document",
          Icons.document_scanner_rounded,
          Colors.purple,
        );
        break;
      case 'add_to_calendar':
        _showActionDialog(
          "Add to Calendar",
          "Adding event '$title' to your calendar",
          Icons.calendar_today_rounded,
          Colors.orange,
        );
        break;
      case 'view_changelog':
        _showActionDialog(
          "View Changelog",
          "Showing version 2.1.0 changelog",
          Icons.update_rounded,
          kAccentBlue,
        );
        break;
      default:
        _showSuccessSnackBar("Notification opened: $title");
    }
  }

  void _showActionDialog(String title, String message, IconData icon, Color color) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kDarkBlue,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showSuccessSnackBar("Action completed successfully!");
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Confirm",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)),
        backgroundColor: primaryGreen,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifications = _filteredNotifications;
    final isEmpty = notifications.isEmpty;

    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        String t(String key) =>
            AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: kLightBg,
          body: SafeArea(
            child: Column(
              children: [
                // --- CUSTOM APP BAR ---
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.arrow_back_ios_new,
                              size: 16, color: kDarkBlue),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('notifications') == 'notifications'
                                  ? "Notifications"
                                  : t('notifications'),
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: kDarkBlue,
                              ),
                            ),
                            if (_unreadCount > 0)
                              Text(
                                "$_unreadCount unread",
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Action Buttons
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              onPressed: _markAllAsRead,
                              icon: Icon(Icons.done_all_rounded,
                                  size: 18, color: primaryGreen),
                              tooltip: "Mark all as read",
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              onPressed: _clearAll,
                              icon: Icon(Icons.delete_sweep_rounded,
                                  size: 18, color: kRedError),
                              tooltip: "Clear all",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // --- FILTER TABS ---
                Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          _buildFilterTab("All", _allNotifications.length),
                          _buildFilterTab("Following", 2),
                          _buildFilterTab("Assign by me", 1),
                          _buildFilterTab("@Mentions", 1),
                          _buildFilterTab("System", 2),
                        ],
                      ),
                    ),
                  ),
                ),

                // --- CONTENT LIST ---
                Expanded(
                  child: _isLoading
                      ? _buildShimmerList()
                      : isEmpty
                          ? _buildEmptyState()
                          : RefreshIndicator(
                              onRefresh: _loadData,
                              color: primaryGreen,
                              backgroundColor: Colors.white,
                              displacement: 40,
                              child: ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.all(20),
                                itemCount: notifications.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = notifications[index];
                                  return Dismissible(
                                    key: Key(item['id'].toString()),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding:
                                          const EdgeInsets.only(right: 24),
                                      decoration: BoxDecoration(
                                        color: kRedError.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                          Icons.delete_forever_rounded,
                                          color: kRedError,
                                          size: 24),
                                    ),
                                    onDismissed: (direction) =>
                                        _deleteItem(item['id']),
                                    child: InkWell(
                                      onTap: () => _handleNotificationAction(item),
                                      borderRadius: BorderRadius.circular(16),
                                      child: _NotificationItem(
                                        data: item,
                                        delay: index * 0.08,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterTab(String label, int count) {
    final bool isActive = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? primaryGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? primaryGreen : Colors.grey[300]!,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? kDarkBlue : Colors.grey[600],
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive ? kDarkBlue.withOpacity(0.1) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isActive ? kDarkBlue : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return FadeInSlide(
      delay: 0,
      child: Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 30,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(Icons.notifications_none_rounded,
                      size: 70, color: Colors.grey[300]),
                ),
                const SizedBox(height: 30),
                Text(
                  "No New Notifications",
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kDarkBlue,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    "You're all caught up! Check back later for updates, mentions, and system alerts.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: kGreyText,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => setState(() => _selectedFilter = 'All'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kDarkBlue,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    "View All Categories",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      itemCount: 6,
      padding: const EdgeInsets.all(20),
      itemBuilder: (_, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 120,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: 80,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- NOTIFICATION ITEM CARD ---
class _NotificationItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final double delay;

  const _NotificationItem({required this.data, required this.delay});

  @override
  Widget build(BuildContext context) {
    bool isUnread = data['isUnread'];
    bool hasImage = data['hasImage'];
    String priority = data['priority'] ?? 'medium';

    // Determine styling based on type
    IconData typeIcon;
    Color typeColor;
    Color badgeColor;
    String avatarUrl = data['avatar'];

    switch (data['type']) {
      case 'comment':
        typeIcon = Icons.chat_bubble_outline_rounded;
        typeColor = Colors.blue;
        badgeColor = Colors.blue[100]!;
        break;
      case 'mention':
        typeIcon = Icons.alternate_email_rounded;
        typeColor = Colors.orange;
        badgeColor = Colors.orange[100]!;
        break;
      case 'ai':
        typeIcon = Icons.auto_awesome_rounded;
        typeColor = Colors.purple;
        badgeColor = Colors.purple[100]!;
        break;
      case 'event':
        typeIcon = Icons.event_rounded;
        typeColor = primaryGreen;
        badgeColor = primaryGreen.withOpacity(0.2);
        break;
      case 'system':
        typeIcon = Icons.settings_suggest_rounded;
        typeColor = kAccentBlue;
        badgeColor = kAccentBlue.withOpacity(0.2);
        break;
      case 'success':
        typeIcon = Icons.check_circle_outline_rounded;
        typeColor = Colors.green;
        badgeColor = Colors.green[100]!;
        break;
      default:
        typeIcon = Icons.notifications_none_rounded;
        typeColor = kDarkBlue;
        badgeColor = Colors.grey[200]!;
    }

    // Priority indicator
    Color priorityColor;
    IconData priorityIcon;
    switch (priority) {
      case 'high':
        priorityColor = Colors.red[100]!;
        priorityIcon = Icons.priority_high_rounded;
        break;
      case 'medium':
        priorityColor = Colors.yellow[100]!;
        priorityIcon = Icons.remove_rounded;
        break;
      default:
        priorityColor = Colors.green[100]!;
        priorityIcon = Icons.arrow_downward_rounded;
    }

    return FadeInSlide(
      delay: delay,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: isUnread
                ? primaryGreen.withOpacity(0.3)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar/Icon Container with better SVG handling
            Stack(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: avatarUrl.contains('svg')
                        ? Image.network(
                            avatarUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: badgeColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(typeIcon, size: 16, color: typeColor),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Icon(typeIcon, size: 24, color: typeColor),
                              );
                            },
                          )
                        : Image.network(
                            avatarUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                  strokeWidth: 2,
                                  color: typeColor,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: badgeColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(typeIcon, size: 24, color: typeColor),
                                ),
                              );
                            },
                          ),
                  ),
                ),
                if (isUnread)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: primaryGreen.withOpacity(0.3),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 16),

            // Content Area
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          data['title'],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: isUnread
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: kDarkBlue,
                            height: 1.3,
                          ),
                        ),
                      ),
                      if (priority != 'low')
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: priorityColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(priorityIcon,
                                  size: 12, color: Colors.red[800]),
                              const SizedBox(width: 4),
                              Text(
                                priority.toUpperCase(),
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  // Subtitle
                  if (data['subtitle'].isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      data['subtitle'],
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],

                  // Content
                  if (data['content'].isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      data['content'],
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.grey[600],
                        height: 1.4,
                      ),
                    ),
                  ],

                  // Image Attachment
                  if (hasImage)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey[100],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            "https://picsum.photos/400/200",
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                  color: primaryGreen,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                  // Time and Actions Row
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          data['time'],
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        // Action button based on notification type
                        if (data['type'] == 'event')
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: primaryGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_today_rounded,
                                    size: 12, color: primaryGreen),
                                const SizedBox(width: 6),
                                Text(
                                  "Add to Calendar",
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: primaryGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- ANIMATION HELPER ---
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
        double delayedValue = (value - (delay * 0.2)).clamp(0.0, 1.0);
        delayedValue =
            (delayedValue * (1 / (1 - (delay * 0.2)))).clamp(0.0, 1.0);
        return Opacity(
          opacity: delayedValue,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - delayedValue)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}