import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'reports';

  static Future<String> saveReport({
    required String projectTitle,
    required String? category,
    required String summary,
    required List<String> objectives,
    required List<Map<String, dynamic>> activities,
    required String status, // 'draft', 'ongoing', or 'published'
  }) async {
    try {
      final reportData = {
        'projectTitle': projectTitle,
        'category': category ?? 'N/A',
        'summary': summary,
        'objectives': objectives,
        'activities': activities,
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection(_collection).add(reportData);
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save report: $e');
    }
  }

  static Future<void> updateReport({
    required String reportId,
    required String projectTitle,
    required String? category,
    required String summary,
    required List<String> objectives,
    required List<Map<String, dynamic>> activities,
    required String status,
  }) async {
    try {
      final reportData = {
        'projectTitle': projectTitle,
        'category': category ?? 'N/A',
        'summary': summary,
        'objectives': objectives,
        'activities': activities,
        'status': status,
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
}
