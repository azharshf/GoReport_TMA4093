import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_report/types/report.dart';

void main() {
  group('SavedReport.fromMap', () {
    test('should handle missing createdAt and updatedAt', () {
      final report = SavedReport.fromMap({
        'category': 'Education',
        'reportTitle': 'Test Report',
        'status': 'Completed',
        'summary': 'Test summary',
      });

      expect(report.createdAt, isA<DateTime>());
      expect(report.updatedAt, isA<DateTime>());
    });

    test('should correctly read complete timestamps', () {
      final createdAt = Timestamp.fromDate(
        DateTime(2026, 1, 1),
      );
      final updatedAt = Timestamp.fromDate(
        DateTime(2026, 2, 1),
      );

      final report = SavedReport.fromMap({
        'category': 'Education',
        'createdAt': createdAt,
        'reportTitle': 'Test Report',
        'status': 'Completed',
        'summary': 'Test summary',
        'updatedAt': updatedAt,
      });

      expect(report.createdAt, DateTime(2026, 1, 1));
      expect(report.updatedAt, DateTime(2026, 2, 1));
    });
  });
}
