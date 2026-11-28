import 'package:cloud_firestore/cloud_firestore.dart';

/// الدرس المخزن في `lessons/{id}`.
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final String categoryId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Lesson.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Lesson(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      content: (data['content'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
