import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// خطأ برسالة عربية جاهزة للعرض للمستخدم.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;

  /// يحوّل أي خطأ من Firebase أو غيره إلى رسالة مفهومة.
  static AppException from(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) return AppException(_auth(error.code));
    if (error is FirebaseException) return AppException(_firestore(error.code));
    return const AppException('حدث خطأ غير متوقع، حاول مرة أخرى');
  }

  static String _auth(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'اسم المستخدم مستخدم بالفعل، اختر اسمًا آخر';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'اسم المستخدم أو كلمة المرور غير صحيحة';
      case 'weak-password':
        return 'كلمة المرور ضعيفة، استخدم 6 أحرف على الأقل';
      case 'user-disabled':
        return 'هذا الحساب موقوف';
      case 'too-many-requests':
        return 'محاولات كثيرة، انتظر قليلًا ثم حاول مجددًا';
      case 'network-request-failed':
        return 'لا يوجد اتصال بالإنترنت';
      case 'requires-recent-login':
        return 'لأمان حسابك، سجّل الدخول من جديد ثم أعد المحاولة';
      case 'operation-not-allowed':
        return 'تسجيل الدخول بكلمة المرور غير مفعّل في Firebase';
      default:
        return 'تعذّر إتمام العملية ($code)';
    }
  }

  static String _firestore(String code) {
    switch (code) {
      case 'permission-denied':
        return 'ليست لديك صلاحية لتنفيذ هذه العملية';
      case 'unavailable':
        return 'الخدمة غير متاحة حاليًا، تحقق من اتصالك بالإنترنت';
      case 'not-found':
        return 'البيانات المطلوبة غير موجودة';
      default:
        return 'تعذّر الوصول إلى البيانات ($code)';
    }
  }
}
