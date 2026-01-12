import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'notification_service.dart';

class MemoService {
  // Use instanceFor with explicit URL to ensure correct region
  static final DatabaseReference _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
        'https://goreport-efa13-default-rtdb.asia-southeast1.firebasedatabase.app',
  ).ref();

  // Get reference to memos for a specific report
  static DatabaseReference getReportMemosRef(String reportId) {
    final ref = _database.child('memos').child(reportId);
    // Keep this data synced locally for offline support and faster loading on mobile
    ref.keepSynced(true);
    return ref;
  }

  // Send a new memo message
  static Future<void> sendMemo({
    required String reportId,
    required String userName,
    required String userRole,
    required String message,
  }) async {
    try {
      final memoRef = getReportMemosRef(reportId).push();
      await memoRef.set({
        'userName': userName,
        'userRole': userRole,
        'message': message,
        'timestamp': ServerValue.timestamp,
      });

      // Create notification for all admins about the new memo
      try {
        await NotificationService.notifyNewMemo(
          memoId: memoRef.key ?? reportId,
          reportId: reportId,
          sender: userName,
          message: message,
        );
      } catch (notifError) {
        // Don't fail the memo send if notification fails
        print('Warning: Failed to create notification for memo: $notifError');
      }
    } catch (e) {
      throw Exception('Failed to send memo: $e');
    }
  }

  // Get all memos for a report as a stream (real-time updates)
  static Stream<List<Map<String, dynamic>>> getMemosStream(
    String reportId,
  ) async* {
    print('Starting memo stream for report: $reportId');

    // First, try to get initial data with once() - this is more reliable on mobile
    try {
      print('Fetching initial memo data with once()...');
      final initialSnapshot = await getReportMemosRef(reportId).once();
      print('Initial data fetched successfully');

      // Process and yield initial data
      final initialMemos = _processSnapshot(initialSnapshot.snapshot, reportId);
      yield initialMemos;
      print('Initial memos yielded: ${initialMemos.length}');
    } catch (e) {
      print('Error fetching initial data: $e');
      yield []; // Yield empty list on error
    }

    // Then listen for real-time updates
    print('Setting up real-time listener...');
    await for (final event in getReportMemosRef(reportId).onValue) {
      print('Real-time update received');
      try {
        final memos = _processSnapshot(event.snapshot, reportId);
        yield memos;
      } catch (e) {
        print('Error processing real-time update: $e');
      }
    }
  }

  // Helper method to process snapshot data
  static List<Map<String, dynamic>> _processSnapshot(
    DataSnapshot snapshot,
    String reportId,
  ) {
    final List<Map<String, dynamic>> memos = [];

    try {
      if (snapshot.value != null) {
        print('Processing snapshot data...');

        if (snapshot.value is Map) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          print('Found ${data.length} memo entries');

          data.forEach((key, value) {
            if (value is Map) {
              // Handle timestamp safely
              final timestamp = value['timestamp'];
              int ts = 0;
              if (timestamp is int) {
                ts = timestamp;
              } else if (timestamp is double) {
                ts = timestamp.toInt();
              }

              memos.add({
                'id': key,
                'userName': value['userName'] ?? 'Unknown',
                'userRole': value['userRole'] ?? 'Member',
                'message': value['message'] ?? '',
                'timestamp': ts,
              });
            }
          });

          // Sort by timestamp (oldest first)
          memos.sort(
            (a, b) => (a['timestamp'] as int).compareTo(b['timestamp'] as int),
          );
          print('Successfully processed ${memos.length} memos');
        } else {
          print('Snapshot value is not a Map: ${snapshot.value.runtimeType}');
        }
      } else {
        print('No memos found for report: $reportId');
      }
    } catch (e) {
      print('Error processing snapshot: $e');
    }

    return memos;
  }

  // Get all memos for a report (one-time fetch)
  static Future<List<Map<String, dynamic>>> getMemos(String reportId) async {
    try {
      final snapshot = await getReportMemosRef(reportId).get();

      final List<Map<String, dynamic>> memos = [];

      if (snapshot.value != null) {
        final data = snapshot.value as Map<dynamic, dynamic>;

        data.forEach((key, value) {
          if (value is Map) {
            memos.add({
              'id': key,
              'userName': value['userName'] ?? 'Unknown',
              'userRole': value['userRole'] ?? 'Member',
              'message': value['message'] ?? '',
              'timestamp': value['timestamp'] ?? 0,
            });
          }
        });

        // Sort by timestamp (oldest first)
        memos.sort(
          (a, b) => (a['timestamp'] as int).compareTo(b['timestamp'] as int),
        );
      }

      return memos;
    } catch (e) {
      throw Exception('Failed to fetch memos: $e');
    }
  }

  // Delete a specific memo
  static Future<void> deleteMemo({
    required String reportId,
    required String memoId,
  }) async {
    try {
      await getReportMemosRef(reportId).child(memoId).remove();
    } catch (e) {
      throw Exception('Failed to delete memo: $e');
    }
  }

  // Format timestamp to readable time
  static String formatTimestamp(int timestamp) {
    if (timestamp == 0) return 'Just now';

    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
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
