import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/app_exception.dart';
import '../core/utils/validators.dart';
import '../models/category.dart';
import '../models/lesson.dart';
import '../models/owner.dart';
import '../models/student.dart';

/// كل عمليات القراءة والكتابة في Cloud Firestore.
/// قواعد الحماية (firestore.rules) هي خط الدفاع الحقيقي؛ هذه الطبقة للتنظيم فقط.
class DataService {
  DataService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _admins =>
      _db.collection('admins');
  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection('categories');
  CollectionReference<Map<String, dynamic>> get _lessons =>
      _db.collection('lessons');

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  // ───────────────────────── الطلاب ─────────────────────────

  Future<Student?> getStudent(String uid) => _guard(() async {
        final doc = await _users.doc(uid).get();
        return doc.exists ? Student.fromDoc(doc) : null;
      });

  Stream<Student?> studentStream(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? Student.fromDoc(doc) : null);

  Stream<List<Student>> studentsStream() => _users
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Student.fromDoc).toList());

  Future<void> touchStudentLogin(String uid) => _guard(() =>
      _users.doc(uid).update({'lastLoginAt': FieldValue.serverTimestamp()}));

  Future<void> updateFullName(String uid, String fullName) => _guard(() =>
      _users.doc(uid).update({'fullName': Validators.normalizeName(fullName)}));

  Future<void> setLessonCompleted(
    String uid,
    String lessonId, {
    required bool completed,
  }) =>
      _guard(() => _users.doc(uid).update({
            'completedLessons': completed
                ? FieldValue.arrayUnion([lessonId])
                : FieldValue.arrayRemove([lessonId]),
          }));

  // ───────────────────────── المسؤولون ─────────────────────────

  Future<Owner?> getOwner(String uid) => _guard(() async {
        final doc = await _admins.doc(uid).get();
        return doc.exists ? Owner.fromDoc(doc) : null;
      });

  Stream<Owner?> ownerStream(String uid) => _admins
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? Owner.fromDoc(doc) : null);

  Stream<List<Owner>> ownersStream() => _admins
      .snapshots()
      .map((s) => s.docs.map(Owner.fromDoc).toList()
        ..sort((a, b) => (a.createdAt ?? DateTime(2000))
            .compareTo(b.createdAt ?? DateTime(2000))));

  /// يسحب صلاحية المسؤول (القواعد تمنع المسؤول من حذف نفسه).
  Future<void> removeOwner(String uid) =>
      _guard(() => _admins.doc(uid).delete());

  // ───────────────────────── الأقسام ─────────────────────────

  Stream<List<LessonCategory>> categoriesStream() => _categories
      .orderBy('createdAt')
      .snapshots()
      .map((s) => s.docs.map(LessonCategory.fromDoc).toList());

  Future<void> addCategory(String name) => _guard(() => _categories.add({
        'name': name.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      }));

  Future<void> renameCategory(String id, String name) =>
      _guard(() => _categories.doc(id).update({'name': name.trim()}));

  /// يمنع حذف قسم ما زال يحتوي على دروس.
  Future<void> deleteCategory(String id) => _guard(() async {
        final lessons =
            await _lessons.where('categoryId', isEqualTo: id).limit(1).get();
        if (lessons.docs.isNotEmpty) {
          throw const AppException(
              'لا يمكن حذف القسم لأنه يحتوي على دروس. احذف دروسه أو انقلها أولًا');
        }
        await _categories.doc(id).delete();
      });

  // ───────────────────────── الدروس ─────────────────────────

  Stream<List<Lesson>> lessonsStream() => _lessons
      .orderBy('createdAt')
      .snapshots()
      .map((s) => s.docs.map(Lesson.fromDoc).toList());

  Future<void> addLesson({
    required String title,
    required String content,
    required String categoryId,
  }) =>
      _guard(() => _lessons.add({
            'title': title.trim(),
            'content': content.trim(),
            'categoryId': categoryId,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }));

  Future<void> updateLesson({
    required String id,
    required String title,
    required String content,
    required String categoryId,
  }) =>
      _guard(() => _lessons.doc(id).update({
            'title': title.trim(),
            'content': content.trim(),
            'categoryId': categoryId,
            'updatedAt': FieldValue.serverTimestamp(),
          }));

  Future<void> deleteLesson(String id) =>
      _guard(() => _lessons.doc(id).delete());
}
