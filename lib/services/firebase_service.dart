import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'reports';

  static Future<String> saveReport({
    required String reportTitle,
    required String? category,
    required String summary,
    required List<String> objectives,
    required List<Map<String, dynamic>> activities,
    required String status, // 'draft', 'ongoing', or 'published'
    List<Map<String, dynamic>>?
    images, // List of {imageData: base64, caption: string}
    String? reportAuthor, // Admin full name who created the report
  }) async {
    try {
      final reportData = {
        'reportTitle': reportTitle,
        'category': category ?? 'N/A',
        'summary': summary,
        'objectives': objectives,
        'activities': activities,
        'status': status,
        'images': images ?? [],
        'reportAuthor': reportAuthor ?? 'Unknown',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection(_collection).add(reportData);

      // Create notification for new report
      try {
        await NotificationService.notifyNewReport(
          reportId: docRef.id,
          reportTitle: reportTitle,
          author: reportAuthor ?? 'Admin',
          category: category ?? 'General Report',
        );
      } catch (e) {
        print('Failed to create notification: $e');
      }

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save report: $e');
    }
  }

  static Future<void> updateReport({
    required String reportId,
    required String reportTitle,
    required String? category,
    required String summary,
    required List<String> objectives,
    required List<Map<String, dynamic>> activities,
    required String status,
    List<Map<String, dynamic>>?
    images, // List of {imageData: base64, caption: string}
    String? reportAuthor, // Admin full name who created the report
  }) async {
    try {
      final reportData = {
        'reportTitle': reportTitle,
        'category': category ?? 'N/A',
        'summary': summary,
        'objectives': objectives,
        'activities': activities,
        'status': status,
        'images': images ?? [],
        'reportAuthor': reportAuthor ?? 'Unknown',
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection(_collection).doc(reportId).update(reportData);
    } catch (e) {
      throw Exception('Failed to update report: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getAllReports() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('updatedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch reports: $e');
    }
  }

  static Future<Map<String, dynamic>?> getReport(String reportId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(reportId).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch report: $e');
    }
  }

  static Future<void> deleteReport(String reportId) async {
    try {
      await _firestore.collection(_collection).doc(reportId).delete();
    } catch (e) {
      throw Exception('Failed to delete report: $e');
    }
  }

  static Future<void> updateReportActiveStatus({
    required String reportId,
    required bool isActive,
  }) async {
    try {
      await _firestore.collection(_collection).doc(reportId).update({
        'isActive': isActive,
        'status': isActive ? 'published' : 'draft',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update report status: $e');
    }
  }
}
