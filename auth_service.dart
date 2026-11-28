import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../config/app_config.dart';
import '../core/utils/app_exception.dart';
import '../core/utils/validators.dart';

/// كل ما يخص Firebase Authentication.
///
/// اسم المستخدم يُحوَّل داخليًا إلى بريد ثابت (username@users.najm-aldars.app)
/// لأن Firebase Auth يعمل بالبريد. بما أن Firebase يمنع تكرار البريد،
/// فهو يضمن أيضًا عدم تكرار أسماء المستخدمين.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const String _secondaryAppName = 'najm_owner_creator';

  static String emailFor(String username) =>
      '${Validators.normalizeUsername(username)}@${AppConfig.authEmailDomain}';

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// ينشئ حساب طالب جديد ومستند بياناته. يُرجع uid.
  Future<String> registerStudent({
    required String fullName,
    required String username,
    required String password,
  }) async {
    final name = Validators.normalizeName(fullName);
    final user = Validators.normalizeUsername(username);
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: emailFor(user),
        password: password,
      );
      final firebaseUser = cred.user!;
      try {
        await _db.collection('users').doc(firebaseUser.uid).set({
          'fullName': name,
          'username': user,
          'role': 'student',
          'completedLessons': <String>[],
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        // لا نترك حساب دخول بدون بيانات: نحذفه حتى يمكن إعادة المحاولة بنفس الاسم.
        try {
          await firebaseUser.delete();
        } catch (_) {
          await _auth.signOut();
        }
        rethrow;
      }
      return firebaseUser.uid;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  /// تسجيل الدخول باسم المستخدم وكلمة المرور. يُرجع uid.
  Future<String> signIn({
    required String username,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: emailFor(username),
        password: password,
      );
      return cred.user!.uid;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// تغيير كلمة المرور بعد التحقق من الكلمة الحالية.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AppException('انتهت الجلسة، سجّل الدخول من جديد');
    }
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        throw const AppException('كلمة المرور الحالية غير صحيحة');
      }
      throw AppException.from(e);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  /// ينشئ حساب مسؤول جديد (يستدعيه مسؤول حالي فقط).
  ///
  /// نستخدم نسخة ثانوية من Firebase حتى لا تنتهي جلسة المسؤول الحالي،
  /// ثم يكتب المسؤول الحالي مستند الصلاحية `admins/{uid}`
  /// (قواعد الحماية تسمح بذلك للمسؤولين فقط).
  Future<void> createOwnerAccount({
    required String fullName,
    required String username,
    required String password,
  }) async {
    final creatorUid = _auth.currentUser?.uid;
    if (creatorUid == null) {
      throw const AppException('انتهت الجلسة، سجّل الدخول من جديد');
    }
    final name = Validators.normalizeName(fullName);
    final user = Validators.normalizeUsername(username);

    final existing =
        Firebase.apps.where((app) => app.name == _secondaryAppName);
    final FirebaseApp secondaryApp = existing.isNotEmpty
        ? existing.first
        : await Firebase.initializeApp(
            name: _secondaryAppName,
            options: AppConfig.firebaseOptions,
          );
    final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

    try {
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: emailFor(user),
        password: password,
      );
      final newUser = cred.user!;
      try {
        await _db.collection('admins').doc(newUser.uid).set({
          'fullName': name,
          'username': user,
          'createdAt': FieldValue.serverTimestamp(),
          'createdBy': creatorUid,
        });
      } catch (e) {
        try {
          await newUser.delete();
        } catch (_) {}
        rethrow;
      }
    } catch (e) {
      throw AppException.from(e);
    } finally {
      await secondaryAuth.signOut();
    }
  }
}
