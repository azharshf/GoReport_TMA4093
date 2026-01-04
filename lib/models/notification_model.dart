import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String
  type; // 'new_report', 'new_memo', 'new_program', 'upcoming_program'
  final String title;
  final String subtitle;
  final String content;
  final DateTime createdAt;
  final bool isRead;
  final String? relatedId; // ID of the related report/memo/program
  final String? relatedType; // 'report', 'memo', 'program'
  final Map<String, dynamic>? metadata;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.content,
    required this.createdAt,
    this.isRead = false,
    this.relatedId,
    this.relatedType,
    this.metadata,
  });

  // Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'title': title,
      'subtitle': subtitle,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
      'relatedId': relatedId,
      'relatedType': relatedType,
      'metadata': metadata,
    };
  }

  // Create from Firestore document
  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) {
    return NotificationModel(
      id: docId,
      type: map['type'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      content: map['content'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: map['isRead'] ?? false,
      relatedId: map['relatedId'],
      relatedType: map['relatedType'],
      metadata: map['metadata'] as Map<String, dynamic>?,
    );
  }

  // Copy with method for updating fields
  NotificationModel copyWith({
    String? id,
    String? type,
    String? title,
    String? subtitle,
    String? content,
    DateTime? createdAt,
    bool? isRead,
    String? relatedId,
    String? relatedType,
    Map<String, dynamic>? metadata,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      relatedId: relatedId ?? this.relatedId,
      relatedType: relatedType ?? this.relatedType,
      metadata: metadata ?? this.metadata,
    );
  }

  // Get icon based on notification type
  String getIconType() {
    switch (type) {
      case 'new_report':
        return 'report';
      case 'new_memo':
        return 'memo';
      case 'new_program':
        return 'program';
      case 'upcoming_program':
        return 'event';
      default:
        return 'notification';
    }
  }

  // Get priority based on type
  String getPriority() {
    switch (type) {
      case 'upcoming_program':
        return 'high';
      case 'new_memo':
        return 'high';
      case 'new_report':
        return 'medium';
      case 'new_program':
        return 'medium';
      default:
        return 'low';
    }
  }
}
