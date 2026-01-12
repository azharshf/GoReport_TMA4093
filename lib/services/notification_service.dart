import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/notification_model.dart';

class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection reference for notifications - admin specific
  static CollectionReference get _notificationsCollection {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found');
    }
    return _firestore
        .collection('admin_notifications')
        .doc(currentUser.uid)
        .collection('notifications');
  }

  // Create notification for current admin only
  static Future<void> createNotificationForCurrentAdmin({
    required String type,
    required String title,
    required String subtitle,
    required String content,
    String? relatedId,
    String? relatedType,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final notification = NotificationModel(
        id: '', // Will be set by Firestore
        type: type,
        title: title,
        subtitle: subtitle,
        content: content,
        createdAt: DateTime.now(),
        isRead: false,
        relatedId: relatedId,
        relatedType: relatedType,
        metadata: metadata,
      );

      await _notificationsCollection.add(notification.toMap());
      print('✓ Notification created for current admin: $title');
    } catch (e) {
      print('Error creating notification: $e');
      rethrow;
    }
  }

  // Create notification for all admins
  static Future<void> createNotificationForAllAdmins({
    required String type,
    required String title,
    required String subtitle,
    required String content,
    String? relatedId,
    String? relatedType,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Get all admin users (you may need to adjust this based on your user structure)
      final adminUsers = await _getAdminUsers();

      for (String adminId in adminUsers) {
        final notification = NotificationModel(
          id: '', // Will be set by Firestore
          type: type,
          title: title,
          subtitle: subtitle,
          content: content,
          createdAt: DateTime.now(),
          isRead: false,
          relatedId: relatedId,
          relatedType: relatedType,
          metadata: metadata,
        );

        await _firestore
            .collection('admin_notifications')
            .doc(adminId)
            .collection('notifications')
            .add(notification.toMap());
      }

      print('✓ Notification created for ${adminUsers.length} admins: $title');
    } catch (e) {
      print('Error creating notification for all admins: $e');
      rethrow;
    }
  }

  // Get all admin user IDs (adjust based on your user management system)
  static Future<List<String>> _getAdminUsers() async {
    try {
      // This assumes you have an 'users' collection with a 'role' field
      // Adjust this query based on your actual user structure
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'admin')
          .get();

      return snapshot.docs.map((doc) => doc.id).toList();
    } catch (e) {
      print('Error getting admin users: $e');
      // Fallback: return current user if we can't get all admins
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        return [currentUser.uid];
      }
      return [];
    }
  }

  // Create notification for new report
  static Future<void> notifyNewReport({
    required String reportId,
    required String reportTitle,
    required String author,
    required String category,
  }) async {
    await createNotificationForAllAdmins(
      type: 'new_report',
      title: 'New Report Created',
      subtitle: reportTitle,
      content: '$author created a new $category',
      relatedId: reportId,
      relatedType: 'report',
      metadata: {'author': author, 'category': category},
    );
  }

  // Create notification for new memo chat
  static Future<void> notifyNewMemo({
    required String memoId,
    required String reportId,
    required String sender,
    required String message,
  }) async {
    await createNotificationForAllAdmins(
      type: 'new_memo',
      title: 'New Memo Message',
      subtitle: 'Message from $sender',
      content: message.length > 100
          ? '${message.substring(0, 100)}...'
          : message,
      relatedId: memoId,
      relatedType: 'memo',
      metadata: {'sender': sender, 'reportId': reportId},
    );
  }

  // Create notification for new program schedule
  static Future<void> notifyNewProgram({
    required String programId,
    required String programName,
    required DateTime programDate,
    required String location,
  }) async {
    await createNotificationForAllAdmins(
      type: 'new_program',
      title: 'New Program Scheduled',
      subtitle: programName,
      content: 'Scheduled for ${_formatDate(programDate)} at $location',
      relatedId: programId,
      relatedType: 'program',
      metadata: {
        'programDate': Timestamp.fromDate(programDate),
        'location': location,
      },
    );
  }

  // Create notification for upcoming program (1 day before)
  static Future<void> notifyUpcomingProgram({
    required String programId,
    required String programName,
    required DateTime programDate,
    required String location,
  }) async {
    await createNotificationForAllAdmins(
      type: 'upcoming_program',
      title: 'Program Reminder',
      subtitle: programName,
      content: 'Starting tomorrow at ${_formatTime(programDate)} - $location',
      relatedId: programId,
      relatedType: 'program',
      metadata: {
        'programDate': Timestamp.fromDate(programDate),
        'location': location,
      },
    );
  }

  // Get real-time stream of notifications
  static Stream<List<NotificationModel>> getNotificationsStream() {
    return _notificationsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return NotificationModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            );
          }).toList();
        });
  }

  // Get unread count stream
  static Stream<int> getUnreadCountStream() {
    return _notificationsCollection
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Mark notification as read
  static Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationsCollection.doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  // Mark all notifications as read
  static Future<void> markAllAsRead() async {
    try {
      final unreadDocs = await _notificationsCollection
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (var doc in unreadDocs.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      print('Error marking all as read: $e');
      rethrow;
    }
  }

  // Delete notification
  static Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationsCollection.doc(notificationId).delete();
    } catch (e) {
      print('Error deleting notification: $e');
      rethrow;
    }
  }

  // Delete all notifications
  static Future<void> deleteAllNotifications() async {
    try {
      final allDocs = await _notificationsCollection.get();
      final batch = _firestore.batch();
      for (var doc in allDocs.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print('Error deleting all notifications: $e');
      rethrow;
    }
  }

  // Helper: Format date
  static String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  // Helper: Format time
  static String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final period = date.hour >= 12 ? 'PM' : 'AM';
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  // Check for upcoming programs and create notifications
  static Future<void> checkUpcomingPrograms() async {
    try {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final startOfTomorrow = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
      );
      final endOfTomorrow = startOfTomorrow.add(const Duration(days: 1));

      final upcomingPrograms = await _firestore
          .collection('programs')
          .where(
            'programDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfTomorrow),
          )
          .where('programDate', isLessThan: Timestamp.fromDate(endOfTomorrow))
          .get();

      for (var doc in upcomingPrograms.docs) {
        final data = doc.data();

        // Check if notification already sent for this program
        final existingNotification = await _notificationsCollection
            .where('type', isEqualTo: 'upcoming_program')
            .where('relatedId', isEqualTo: doc.id)
            .get();

        if (existingNotification.docs.isEmpty) {
          await notifyUpcomingProgram(
            programId: doc.id,
            programName: data['programName'] ?? 'Program',
            programDate: (data['programDate'] as Timestamp).toDate(),
            location: data['location'] ?? 'TBA',
          );
        }
      }
    } catch (e) {
      print('Error checking upcoming programs: $e');
    }
  }
}
