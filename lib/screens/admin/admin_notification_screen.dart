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

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _selectedFilter = 'All';
  bool _isLoading = true;

  // Made mutable (removed 'final') to allow deletion and updates
  List<Map<String, dynamic>> _allNotifications = [
    {
      "id": 1,
      "type": "comment",
      "title": "Report: Monthly Board Meeting",
      "subtitle": "(Admin) commented",
      "content": "Dear @arifwajdi uploaded the meeting photos.",
      "time": "2 hours ago",
      "isUnread": true,
      "hasImage": false,
      "category": "Following" 
    },
    {
      "id": 2,
      "type": "mention",
      "title": "Program: Campus to Career",
      "subtitle": "Azrul Naim mentioned you in the task description",
      "content": "",
      "time": "8 hours ago",
      "isUnread": true, // Changed to true for demo
      "hasImage": false,
      "category": "@Mentions"
    },
    {
      "id": 3,
      "type": "ai",
      "title": "AI Assistant completed captioning",
      "subtitle": "",
      "content": "",
      "time": "Yesterday at 10:00 AM",
      "isUnread": false,
      "hasImage": true, 
      "category": "Assign by me"
    },
    {
      "id": 4,
      "type": "event",
      "title": "Event Reminder: Tomorrow at 9:00 AM",
      "subtitle": "",
      "content": "",
      "time": "Yesterday at 07:50 AM",
      "isUnread": false,
      "hasImage": false,
      "category": "Following"
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Simulate API Call
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (mounted) setState(() => _isLoading = false);
  }

  // --- LOGIC METHODS ---

  List<Map<String, dynamic>> get _filteredNotifications {
    if (_selectedFilter == 'All') return _allNotifications;
    return _allNotifications.where((n) => n['category'] == _selectedFilter).toList();
  }

  void _markAllAsRead() {
    setState(() {
      for (var n in _allNotifications) {
        n['isUnread'] = false;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("All notifications marked as read"), duration: Duration(seconds: 1)),
    );
  }

  void _clearAll() {
    setState(() {
      _allNotifications.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("All notifications cleared"), duration: Duration(seconds: 1)),
    );
  }

  void _deleteItem(int id) {
    setState(() {
      _allNotifications.removeWhere((item) => item['id'] == id);
    });
  }

  void _markItemAsRead(int index) {
    if (_filteredNotifications[index]['isUnread']) {
      setState(() {
        // Find the actual index in the master list based on ID to ensure sync
        int id = _filteredNotifications[index]['id'];
        int masterIndex = _allNotifications.indexWhere((n) => n['id'] == id);
        if (masterIndex != -1) {
          _allNotifications[masterIndex]['isUnread'] = false;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = _filteredNotifications;
    final isEmpty = notifications.isEmpty;

    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: kLightBg,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: kDarkBlue),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              t('notifications') == 'notifications' ? "Notifications" : t('notifications'),
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.bold, color: kDarkBlue),
            ),
            actions: [
              IconButton(
                onPressed: _markAllAsRead,
                icon: const Icon(Icons.done_all_rounded, color: primaryGreen),
                tooltip: "Mark all as read",
              ),
              IconButton(
                onPressed: _clearAll,
                icon: Icon(Icons.delete_outline_rounded, color: Colors.grey[400]),
                tooltip: "Clear all",
              )
            ],
          ),
          body: Column(
            children: [
              // 1. FILTER TABS
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _buildFilterTab("All"),
                      _buildFilterTab("Following"), 
                      _buildFilterTab("Assign by me"),
                      _buildFilterTab("@Mentions"),
                    ],
                  ),
                ),
              ),
              
              // 2. CONTENT LIST
              Expanded(
                child: _isLoading
                    ? _buildShimmerList()
                    : isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: _loadData,
                            color: primaryGreen,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(24),
                              itemCount: notifications.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 16),
                              itemBuilder: (context, index) {
                                final item = notifications[index];
                                return Dismissible(
                                  key: Key(item['id'].toString()),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    decoration: BoxDecoration(
                                      color: kRedError.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(Icons.delete_sweep_rounded, color: kRedError),
                                  ),
                                  onDismissed: (direction) {
                                    _deleteItem(item['id']);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Notification deleted")),
                                    );
                                  },
                                  child: InkWell(
                                    onTap: () {
                                      _markItemAsRead(index);
                                      // Add navigation logic here if needed
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: _NotificationItem(
                                      data: item,
                                      delay: index * 0.1, 
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        );
      }
    );
  }

  // --- WIDGETS ---

  Widget _buildFilterTab(String label) {
    final bool isActive = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? primaryGreen : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? kDarkBlue : Colors.grey[600],
          ),
        ),
      ),
    );
  }
  
  // ... Keep _buildEmptyState, _buildShimmerList, _NotificationItem, FadeInSlide as is ...
  Widget _buildEmptyState() {
    return FadeInSlide(
      delay: 0,
      child: Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(), // Ensures pull-to-refresh works on empty state
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.mail_outline_rounded, size: 60, color: Colors.blue[200]),
              ),
              const SizedBox(height: 30),
              Text(
                "No New Notifications",
                style: GoogleFonts.poppins(
                    fontSize: 20, fontWeight: FontWeight.bold, color: kDarkBlue),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "You're all caught up! Check back later for updates.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 14, color: kGreyText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.all(24),
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 40, height: 40, color: Colors.white),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  children: [
                    Container(width: double.infinity, height: 14, color: Colors.white),
                    const SizedBox(height: 6),
                    Container(width: 150, height: 10, color: Colors.white),
                  ],
                ),
              )
            ],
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

    // Determine icon based on type
    IconData typeIcon;
    Color typeColor;
    switch (data['type']) {
      case 'comment':
        typeIcon = Icons.chat_bubble_outline_rounded;
        typeColor = Colors.blue;
        break;
      case 'mention':
        typeIcon = Icons.alternate_email_rounded;
        typeColor = Colors.orange;
        break;
      case 'ai':
        typeIcon = Icons.auto_awesome_rounded;
        typeColor = Colors.purple;
        break;
      case 'event':
        typeIcon = Icons.event_rounded;
        typeColor = primaryGreen;
        break;
      default:
        typeIcon = Icons.notifications_none_rounded;
        typeColor = kDarkBlue;
    }

    return FadeInSlide(
      delay: delay,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnread ? Colors.white : const Color(0xFFF9FAFB), // Visual distinction for read items
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
          border: isUnread ? Border.all(color: primaryGreen.withOpacity(0.5)) : Border.all(color: Colors.transparent),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Indicator
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(typeIcon, size: 20, color: typeColor),
            ),
            
            const SizedBox(width: 15),

            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          data['title'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                            color: kDarkBlue,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(color: primaryGreen, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  if (data['subtitle'].isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      data['subtitle'],
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                  if (data['content'].isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      data['content'],
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                  
                  // Image Attachment
                  if (hasImage)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: const DecorationImage(
                            image: NetworkImage("https://picsum.photos/400/200"), // Placeholder network image
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),
                  Text(
                    data['time'],
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[400],
                      fontWeight: FontWeight.w500,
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
        delayedValue = (delayedValue * (1 / (1 - (delay * 0.2)))).clamp(0.0, 1.0);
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