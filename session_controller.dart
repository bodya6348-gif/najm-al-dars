import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/owner.dart';
import '../models/student.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';

enum SessionStatus { initializing, signedOut, student, owner, error }

/// يدير جلسة المستخدم الحالية ويحدد هل هو طالب أم مسؤول.
/// يدعم تسجيل الدخول التلقائي لأن Firebase يحفظ الجلسة على الجهاز.
class SessionController extends ChangeNotifier {
  SessionController({required AuthService auth, required DataService data})
      : _auth = auth,
        _data = data {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
    _restore();
  }

  final AuthService _auth;
  final DataService _data;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<dynamic>? _profileSub;

  SessionStatus _status = SessionStatus.initializing;
  Student? _student;
  Owner? _owner;
  String? _errorMessage;
  bool _busy = false;

  SessionStatus get status => _status;
  Student? get student => _student;
  Owner? get owner => _owner;
  String? get errorMessage => _errorMessage;

  /// الدخول التلقائي عند فتح التطبيق.
  Future<void> _restore() async {
    final User? user = await _auth.authStateChanges().first;
    if (user == null) {
      _setSignedOut();
      return;
    }
    await _resolveRole(user.uid);
  }

  Future<void> retry() async {
    _status = SessionStatus.initializing;
    _errorMessage = null;
    notifyListeners();
    await _restore();
  }

  Future<void> _resolveRole(String uid) async {
    try {
      final owner = await _data.getOwner(uid);
      if (owner != null) {
        _attachOwner(owner);
        return;
      }
      final student = await _data.getStudent(uid);
      if (student != null) {
        _attachStudent(student);
        unawaited(_data.touchStudentLogin(uid).catchError((_) {}));
        return;
      }
      // حساب دخول بلا بيانات (مثلًا سُحبت صلاحية المسؤول): نخرجه.
      await signOut();
    } catch (e) {
      _status = SessionStatus.error;
      _errorMessage = AppException.from(e).message;
      notifyListeners();
    }
  }

  void _onAuthChanged(User? user) {
    // إذا انتهت الجلسة من خارج التطبيق (مثلًا حُذف الحساب) نعود للبداية.
    if (user == null &&
        !_busy &&
        (_status == SessionStatus.student || _status == SessionStatus.owner)) {
      _setSignedOut();
    }
  }

  // ───────────────────────── عمليات الطالب ─────────────────────────

  Future<void> registerStudent({
    required String fullName,
    required String username,
    required String password,
  }) async {
    final uid = await _auth.registerStudent(
      fullName: fullName,
      username: username,
      password: password,
    );
    final Student? student;
    try {
      student = await _data.getStudent(uid);
    } catch (_) {
      // الحساب أُنشئ لكن تعذّر تحميل بياناته: نخرج ونطلب الدخول لاحقًا.
      await _auth.signOut();
      throw const AppException(
          'تم إنشاء الحساب لكن تعذّر تحميل بياناته. سجّل الدخول بعد التأكد من اتصالك');
    }
    if (student == null) {
      await signOut();
      throw const AppException('تعذّر إنشاء بيانات الحساب، حاول مرة أخرى');
    }
    _attachStudent(student);
  }

  Future<void> signInStudent({
    required String username,
    required String password,
  }) async {
    _busy = true;
    try {
      final uid = await _auth.signIn(username: username, password: password);
      final student = await _fetchOrSignOut(() => _data.getStudent(uid));
      if (student == null) {
        final isOwner = await _isOwnerSafe(uid);
        await _auth.signOut();
        throw AppException(isOwner
            ? 'هذا حساب مسؤول، استخدم شاشة دخول المسؤول'
            : 'لا توجد بيانات طالب لهذا الحساب');
      }
      _attachStudent(student);
      unawaited(_data.touchStudentLogin(uid).catchError((_) {}));
    } finally {
      _busy = false;
    }
  }

  // ───────────────────────── عمليات المسؤول ─────────────────────────

  Future<void> signInOwner({
    required String username,
    required String password,
  }) async {
    _busy = true;
    try {
      final uid = await _auth.signIn(username: username, password: password);
      final owner = await _fetchOrSignOut(() => _data.getOwner(uid));
      if (owner == null) {
        await _auth.signOut();
        throw const AppException('هذا الحساب لا يملك صلاحيات المسؤول');
      }
      _attachOwner(owner);
    } finally {
      _busy = false;
    }
  }

  /// إذا فشل تحميل البيانات بعد الدخول (مثلًا انقطع الاتصال) نخرج من Firebase
  /// حتى لا يبقى المستخدم مسجلًا في الخلفية بينما الواجهة تظهره خارجًا.
  Future<T> _fetchOrSignOut<T>(Future<T> Function() fetch) async {
    try {
      return await fetch();
    } catch (e) {
      await _auth.signOut();
      rethrow;
    }
  }

  Future<bool> _isOwnerSafe(String uid) async {
    try {
      return await _data.getOwner(uid) != null;
    } catch (_) {
      return false;
    }
  }

  // ───────────────────────── مشترك ─────────────────────────

  Future<void> signOut() async {
    _busy = true;
    await _profileSub?.cancel();
    _profileSub = null;
    try {
      await _auth.signOut();
    } finally {
      _busy = false;
      _setSignedOut();
    }
  }

  void _attachStudent(Student student) {
    _profileSub?.cancel();
    _student = student;
    _owner = null;
    _status = SessionStatus.student;
    _errorMessage = null;
    notifyListeners();
    _profileSub = _data.studentStream(student.uid).listen(
      (updated) {
        if (updated == null) {
          signOut();
          return;
        }
        _student = updated;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  void _attachOwner(Owner owner) {
    _profileSub?.cancel();
    _owner = owner;
    _student = null;
    _status = SessionStatus.owner;
    _errorMessage = null;
    notifyListeners();
    _profileSub = _data.ownerStream(owner.uid).listen(
      (updated) {
        if (updated == null) {
          // سُحبت الصلاحية من مسؤول آخر.
          signOut();
          return;
        }
        _owner = updated;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  void _setSignedOut() {
    _student = null;
    _owner = null;
    _status = SessionStatus.signedOut;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
