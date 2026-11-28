import 'package:cloud_firestore/cloud_firestore.dart';

/// بيانات الطالب المخزنة في `users/{uid}`.
class Student {
  const Student({
    required this.uid,
    required this.fullName,
    required this.username,
    required this.completedLessons,
    this.createdAt,
    this.lastLoginAt,
  });

  final String uid;
  final String fullName;
  final String username;
  final List<String> completedLessons;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  bool hasCompleted(String lessonId) => completedLessons.contains(lessonId);

  factory Student.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Student(
      uid: doc.id,
      fullName: (data['fullName'] as String?) ?? '',
      username: (data['username'] as String?) ?? '',
      completedLessons: List<String>.from(
        (data['completedLessons'] as List<dynamic>?) ?? const <dynamic>[],
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
    );
  }
}
