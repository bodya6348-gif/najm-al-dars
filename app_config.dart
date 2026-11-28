import 'package:firebase_core/firebase_core.dart';

/// إعدادات Firebase تُمرَّر وقت البناء عبر `--dart-define-from-file`
/// ولا تُكتب داخل الكود المصدري، حتى لا تُرفع إلى GitHub.
///
/// مثال: flutter run --dart-define-from-file=firebase_config.json
class AppConfig {
  AppConfig._();

  static const String appName = 'نجم الدرس';

  static const String _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String _senderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String _storageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  /// النطاق الداخلي الذي يُحوَّل إليه اسم المستخدم ليعمل مع Firebase Auth.
  /// مهم: يجب أن يطابق القيمة الموجودة في ملف firestore.rules.
  static const String authEmailDomain = 'users.najm-aldars.app';

  static bool get isFirebaseConfigured =>
      _apiKey.isNotEmpty &&
      _appId.isNotEmpty &&
      _senderId.isNotEmpty &&
      _projectId.isNotEmpty;

  static FirebaseOptions get firebaseOptions => FirebaseOptions(
        apiKey: _apiKey,
        appId: _appId,
        messagingSenderId: _senderId,
        projectId: _projectId,
        storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
      );
}
