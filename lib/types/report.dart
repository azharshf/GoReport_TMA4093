import 'package:cloud_firestore/cloud_firestore.dart';

class SavedReport {
  final String category;
  final DateTime createdAt;
  final String reportTitle;
  final String status;
  final String summary;
  final DateTime updatedAt;
  bool isExpanded;
  bool isSaved;
  final String id;
  final String author;
  final int downloads;
  final String visibility;
  final int pages;
  bool isFeatured;
  final String? aiSummary;
  final List<String> objectives;
  final List<Map<String, dynamic>> activities;
  final List<Map<String, dynamic>> images;

  SavedReport({
    required this.category,
    required this.createdAt,
    required this.reportTitle,
    required this.status,
    required this.summary,
    required this.updatedAt,
    this.isExpanded = false,
    this.isSaved = false,
    required this.id,
    required this.author,
    required this.downloads,
    required this.visibility,
    required this.pages,
    this.isFeatured = false,
    this.aiSummary,
    this.objectives = const [],
    this.activities = const [],
    this.images = const [],
  });

  factory SavedReport.fromMap(Map<String, dynamic> data, {String? docId}) {
    return SavedReport(
      category: data['category'] ?? '',
      // SIMULATED CR-01: read createdAt null-safely
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reportTitle: data['reportTitle'] ?? '',
      status: data['status'] ?? '',
      summary: data['summary'] ?? '',
      // SIMULATED CR-01: read createdAt null-safely
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isExpanded: data['isExpanded'] ?? false,
      isSaved: data['isSaved'] ?? false,
      id: docId ?? data['id'] ?? '',
      author: data['reportAuthor'] ?? data['author'] ?? 'Unknown',
      downloads: data['downloads'] ?? 0,
      visibility: data['visibility'] ?? 'Public',
      pages: data['pages'] ?? 0,
      isFeatured: data['isFeatured'] ?? false,
      aiSummary: data['aiSummary'],
      objectives: List<String>.from(data['objectives'] ?? []),
      activities: List<Map<String, dynamic>>.from(data['activities'] ?? []),
      images: List<Map<String, dynamic>>.from(data['images'] ?? []),
    );
  }
}
