import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart' as timeago;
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

  // --- ACTIONS ---

  Future<void> _deleteItem(String docId) async {
    await FirebaseFirestore.instance.collection('notifications').doc(docId).delete();
  }

  Future<void> _markItemAsRead(String docId, bool isUnread) async {
    if (isUnread) {
      await FirebaseFirestore.instance.collection('notifications').doc(docId).update({'isUnread': false});
    }
  }

  Future<void> _markAllAsRead() async {
    final query = await FirebaseFirestore.instance.collection('notifications').where('isUnread', isEqualTo: true).get();
    final batch = FirebaseFirestore.instance.batch();
    for (var doc in query.docs) {
      batch.update(doc.reference, {'isUnread': false});
    }
    await batch.commit();
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("All marked as read")));
  }

  Future<void> _clearAll() async {
    final query = await FirebaseFirestore.instance.collection('notifications').get();
    final batch = FirebaseFirestore.instance.batch();
    for (var doc in query.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("All notifications cleared")));
  }

  @override
  Widget build(BuildContext context) {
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
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: kDarkBlue),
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
              
              // 2. REAL-TIME LIST (StreamBuilder)
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('notifications')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const Center(child: Text("Something went wrong"));
                    if (snapshot.connectionState == ConnectionState.waiting) return _buildShimmerList();

                    final docs = snapshot.data?.docs ?? [];
                    
                    // Client-side filtering because of dynamic tabs
                    final filteredDocs = docs.where((doc) {
                      if (_selectedFilter == 'All') return true;
                      final data = doc.data() as Map<String, dynamic>;
                      return data['category'] == _selectedFilter;
                    }).toList();

                    if (filteredDocs.isEmpty) return _buildEmptyState();

                    return ListView.separated(
                      padding: const EdgeInsets.all(24),
                      itemCount: filteredDocs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final doc = filteredDocs[index];
                        final data = doc.data() as Map<String, dynamic>;
                        
                        return Dismissible(
                          key: Key(doc.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(color: kRedError.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                            child: const Icon(Icons.delete_sweep_rounded, color: kRedError),
                          ),
                          onDismissed: (_) => _deleteItem(doc.id),
                          child: InkWell(
                            onTap: () => _markItemAsRead(doc.id, data['isUnread'] ?? false),
                            borderRadius: BorderRadius.circular(16),
                            child: _NotificationItem(
                              data: data,
                              timeStr: _formatTime(data['createdAt']),
                              delay: index * 0.05, 
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return "Just now";
    if (timestamp is Timestamp) {
      return timeago.format(timestamp.toDate());
    }
    return "Unknown";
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
  
  Widget _buildEmptyState() {
    return FadeInSlide(
      delay: 0,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 150, height: 150,
              decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
              child: Icon(Icons.notifications_off_outlined, size: 60, color: Colors.blue[200]),
            ),
            const SizedBox(height: 30),
            Text("No Notifications", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: kDarkBlue)),
          ],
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
            children: [
              Container(width: 40, height: 40, color: Colors.white),
              const SizedBox(width: 15),
              Expanded(child: Column(children: [Container(height: 10, color: Colors.white), SizedBox(height: 5), Container(height: 10, color: Colors.white)])),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final String timeStr;
  final double delay;

  const _NotificationItem({required this.data, required this.timeStr, required this.delay});

  @override
  Widget build(BuildContext context) {
    bool isUnread = data['isUnread'] ?? false;
    bool hasImage = data['hasImage'] ?? false;
    String type = data['type'] ?? 'default';

    IconData typeIcon;
    Color typeColor;
    
    // Icon Logic including new 'report' type
    switch (type) {
      case 'comment': typeIcon = Icons.chat_bubble_outline_rounded; typeColor = Colors.blue; break;
      case 'mention': typeIcon = Icons.alternate_email_rounded; typeColor = Colors.orange; break;
      case 'report': typeIcon = Icons.article_rounded; typeColor = Color(0xFF67E83D); break;
      case 'event': typeIcon = Icons.event_rounded; typeColor = Colors.purple; break;
      default: typeIcon = Icons.notifications_none_rounded; typeColor = kDarkBlue;
    }

    return FadeInSlide(
      delay: delay,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnread ? Colors.white : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
          border: isUnread ? Border.all(color: primaryGreen.withOpacity(0.5)) : Border.all(color: Colors.transparent),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: typeColor.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(typeIcon, size: 20, color: typeColor),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          data['title'] ?? 'New Notification',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: isUnread ? FontWeight.bold : FontWeight.w600, color: kDarkBlue),
                        ),
                      ),
                      if (isUnread)
                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: primaryGreen, shape: BoxShape.circle)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  if (data['subtitle'] != null)
                    Text(data['subtitle'], style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700])),
                  if (data['content'] != null)
                    Text(data['content'], style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
                  
                  if (hasImage)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey[200],
                        ),
                        child: Center(child: Icon(Icons.image, color: Colors.grey[400])),
                      ),
                    ),

                  const SizedBox(height: 8),
                  Text(
                    timeStr,
                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[400], fontWeight: FontWeight.w500),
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
        return Opacity(
          opacity: value,
          child: Transform.translate(offset: Offset(0, 20 * (1 - value)), child: child),
        );
      },
      child: child,
    );
  }
}