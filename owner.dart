import 'package:cloud_firestore/cloud_firestore.dart';

/// بيانات المسؤول المخزنة في `admins/{uid}`.
/// وجود هذا المستند هو ما يمنح صلاحيات الإدارة (تتحقق منه قواعد الحماية).
class Owner {
  const Owner({
    required this.uid,
    required this.fullName,
    required this.username,
    this.createdAt,
    this.createdBy,
  });

  final String uid;
  final String fullName;
  final String username;
  final DateTime? createdAt;
  final String? createdBy;

  factory Owner.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Owner(
      uid: doc.id,
      fullName: (data['fullName'] as String?) ?? '',
      username: (data['username'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      createdBy: data['createdBy'] as String?,
    );
  }
}
