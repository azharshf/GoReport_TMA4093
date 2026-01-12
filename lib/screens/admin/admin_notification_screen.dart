import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../../services/language_service.dart';
import '../../services/notification_service.dart';
import '../../services/firebase_service.dart';
import '../../models/notification_model.dart';
import 'admin_create_report_screen.dart';
import 'admin_program_schedule.dart';

// --- THEME CONSTANTS ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLightBg = Color(0xFFF8F9FD);
const Color kGreyText = Color(0xFF9E9E9E);
const Color kRedError = Color(0xFFFF5252);
const Color kAccentBlue = Color(0xFF4A6CF7);

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _selectedFilter = 'All';
  List<NotificationModel> _allNotifications = [];

  @override
  void initState() {
    super.initState();
    // Check for upcoming programs when screen loads
    _checkUpcomingProgramsOnLoad();
  }

  Future<void> _checkUpcomingProgramsOnLoad() async {
    try {
      await NotificationService.checkUpcomingPrograms();
    } catch (e) {
      print('Error checking upcoming programs: $e');
    }
  }

  List<NotificationModel> get _filteredNotifications {
    if (_selectedFilter == 'All') return _allNotifications;
    return _allNotifications
        .where((n) => _getCategory(n.type) == _selectedFilter)
        .toList();
  }

  String _getCategory(String type) {
    switch (type) {
      case 'new_report':
        return 'Reports';
      case 'new_memo':
        return 'Messages';
      default:
        return 'Programs';
    }
  }

  int get _unreadCount {
    return _allNotifications.where((n) => !n.isRead).length;
  }

  int _getCategoryCount(String category) {
    if (category == 'All') return _allNotifications.length;
    return _allNotifications
        .where((n) => _getCategory(n.type) == category)
        .length;
  }

  void _markAllAsRead() async {
    try {
      await NotificationService.markAllAsRead();
      _showSuccessSnackBar("All notifications marked as read");
    } catch (e) {
      _showErrorSnackBar("Failed to mark all as read");
    }
  }

  void _clearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Clear All Notifications",
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Are you sure you want to clear all notifications?",
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await NotificationService.deleteAllNotifications();
                Navigator.pop(context);
                _showSuccessSnackBar("All notifications cleared");
              } catch (e) {
                Navigator.pop(context);
                _showErrorSnackBar("Failed to clear notifications");
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kRedError,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              "Clear All",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteItem(String id) async {
    try {
      await NotificationService.deleteNotification(id);
      _showSuccessSnackBar("Notification deleted");
    } catch (e) {
      _showErrorSnackBar("Failed to delete notification");
    }
  }

  void _handleNotificationAction(NotificationModel notification) async {
    // Mark as read
    if (!notification.isRead) {
      await NotificationService.markAsRead(notification.id);
    }

    // Navigate based on notification type
    if (!mounted) return;

    try {
      switch (notification.type) {
        case 'new_report':
          await _navigateToReport(notification);
          break;
        case 'new_memo':
          await _navigateToMemo(notification);
          break;
        case 'new_program':
        case 'upcoming_program':
          await _navigateToProgram(notification);
          break;
        default:
          // No navigation for unknown types
          break;
      }
    } catch (e) {
      _showErrorSnackBar('Failed to open: $e');
    }
  }

  Future<void> _navigateToReport(NotificationModel notification) async {
    if (notification.relatedId == null) return;

    try {
      // Fetch full report data
      final reportData = await FirebaseService.getReport(
        notification.relatedId!,
      );
      if (reportData != null && mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CreateReport(existingReportData: reportData),
          ),
        );
      } else {
        _showErrorSnackBar('Report not found');
      }
    } catch (e) {
      _showErrorSnackBar('Failed to load report');
    }
  }

  Future<void> _navigateToMemo(NotificationModel notification) async {
    // Get reportId from metadata
    final reportId = notification.metadata?['reportId'] as String?;
    if (reportId == null || reportId.isEmpty) {
      _showErrorSnackBar('Report information not available');
      return;
    }

    try {
      // Fetch full report data
      final reportData = await FirebaseService.getReport(reportId);
      if (reportData != null && mounted) {
        // Navigate to report edit screen with auto-open memo
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CreateReport(
              existingReportData: reportData,
              autoOpenMemo: true,
            ),
          ),
        );
      } else {
        _showErrorSnackBar('Report not found');
      }
    } catch (e) {
      _showErrorSnackBar('Failed to load report');
    }
  }

  Future<void> _navigateToProgram(NotificationModel notification) async {
    if (mounted) {
      // Navigate to program schedule screen with auto-open edit sheet
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProgramSchedule(
            enableBackButton: true,
            autoOpenProgramId: notification.relatedId,
          ),
        ),
      );
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
        ),
        backgroundColor: primaryGreen,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
        ),
        backgroundColor: kRedError,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return StreamBuilder<List<NotificationModel>>(
          stream: NotificationService.getNotificationsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                backgroundColor: kLightBg,
                body: SafeArea(
                  child: Column(
                    children: [
                      _buildAppBar(t, 0),
                      Expanded(child: _buildShimmerList()),
                    ],
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return Scaffold(
                backgroundColor: kLightBg,
                body: SafeArea(
                  child: Center(child: Text('Error: ${snapshot.error}')),
                ),
              );
            }

            _allNotifications = snapshot.data ?? [];
            final notifications = _filteredNotifications;
            final isEmpty = notifications.isEmpty;

            return Scaffold(
              backgroundColor: kLightBg,
              body: SafeArea(
                child: Column(
                  children: [
                    _buildAppBar(t, _unreadCount),

                    // --- FILTER TABS ---
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            _buildFilterTab("All", _getCategoryCount("All")),
                            _buildFilterTab(
                              "Reports",
                              _getCategoryCount("Reports"),
                            ),
                            _buildFilterTab(
                              "Messages",
                              _getCategoryCount("Messages"),
                            ),
                            _buildFilterTab(
                              "Programs",
                              _getCategoryCount("Programs"),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // --- CONTENT LIST ---
                    Expanded(
                      child: isEmpty
                          ? _buildEmptyState()
                          : RefreshIndicator(
                              onRefresh: () async {
                                // Refresh by checking for upcoming programs
                                await _checkUpcomingProgramsOnLoad();
                              },
                              color: primaryGreen,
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
                                    key: Key(item.id),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(right: 24),
                                      decoration: BoxDecoration(
                                        color: kRedError.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                        Icons.delete_forever_rounded,
                                        color: kRedError,
                                        size: 24,
                                      ),
                                    ),
                                    onDismissed: (direction) =>
                                        _deleteItem(item.id),
                                    child: InkWell(
                                      onTap: () =>
                                          _handleNotificationAction(item),
                                      borderRadius: BorderRadius.circular(16),
                                      child: _NotificationItem(
                                        notification: item,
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
      },
    );
  }

  Widget _buildAppBar(String Function(String) t, int unreadCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
              child: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: kDarkBlue,
              ),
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
                if (unreadCount > 0)
                  Text(
                    "$unreadCount unread",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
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
                  icon: const Icon(
                    Icons.done_all_rounded,
                    size: 18,
                    color: primaryGreen,
                  ),
                  tooltip: "Mark all as read",
                  padding: EdgeInsets.zero,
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
                  icon: const Icon(
                    Icons.delete_sweep_rounded,
                    size: 18,
                    color: kRedError,
                  ),
                  tooltip: "Clear all",
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String label, int count) {
    final isActive = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : kGreyText,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.white
                      : primaryGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  count.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isActive ? primaryGreen : kGreyText,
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
    return Center(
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
                  color: primaryGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_off_rounded,
                  size: 80,
                  color: primaryGreen.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                "No Notifications",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kDarkBlue,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "You're all caught up! No new notifications at the moment.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: kGreyText,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }
}

// --- NOTIFICATION ITEM CARD ---
class _NotificationItem extends StatelessWidget {
  final NotificationModel notification;
  final double delay;

  const _NotificationItem({required this.notification, required this.delay});

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    IconData typeIcon;
    Color typeColor;
    Color badgeColor;

    switch (notification.getIconType()) {
      case 'report':
        typeIcon = Icons.description_rounded;
        typeColor = primaryGreen;
        badgeColor = primaryGreen.withOpacity(0.2);
        break;
      case 'memo':
        typeIcon = Icons.chat_bubble_rounded;
        typeColor = kAccentBlue;
        badgeColor = kAccentBlue.withOpacity(0.2);
        break;
      case 'program':
        typeIcon = Icons.event_rounded;
        typeColor = Colors.orange;
        badgeColor = Colors.orange.withOpacity(0.2);
        break;
      case 'event':
        typeIcon = Icons.notifications_active_rounded;
        typeColor = Colors.orange;
        badgeColor = Colors.orange.withOpacity(0.2);
        break;
      default:
        typeIcon = Icons.notifications_none_rounded;
        typeColor = kDarkBlue;
        badgeColor = Colors.grey[200]!;
    }

    return Container(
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
          color: isUnread ? primaryGreen.withOpacity(0.3) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(typeIcon, size: 24, color: typeColor),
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
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: kDarkBlue,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  notification.subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (notification.content.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    notification.content,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Text(
                    _formatTime(notification.createdAt),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
