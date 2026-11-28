import 'package:cloud_firestore/cloud_firestore.dart';

/// قسم الدروس (المادة / الصف) المخزن في `categories/{id}`.
class LessonCategory {
  const LessonCategory({
    required this.id,
    required this.name,
    this.createdAt,
  });

  final String id;
  final String name;
  final DateTime? createdAt;

  factory LessonCategory.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return LessonCategory(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
