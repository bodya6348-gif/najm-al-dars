/// قواعد التحقق من المدخلات. كل دالة تُرجع رسالة الخطأ أو null إن كانت القيمة صحيحة.
class Validators {
  Validators._();

  static const int usernameMin = 3;
  static const int usernameMax = 20;
  static const int passwordMin = 6;
  static const int passwordMax = 64;
  static const int nameMin = 3;
  static const int nameMax = 60;

  static final RegExp _usernamePattern = RegExp(r'^[a-z][a-z0-9_]*$');

  /// يوحّد اسم المستخدم: إزالة المسافات وتحويله لأحرف صغيرة.
  static String normalizeUsername(String input) => input.trim().toLowerCase();

  /// يزيل المسافات الزائدة من الاسم الكامل.
  static String normalizeName(String input) =>
      input.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String? fullName(String? value) {
    final v = normalizeName(value ?? '');
    if (v.isEmpty) return 'الرجاء إدخال الاسم الكامل';
    if (v.length < nameMin) return 'الاسم قصير جدًا';
    if (v.length > nameMax) return 'الاسم طويل جدًا (الحد $nameMax حرفًا)';
    return null;
  }

  static String? username(String? value) {
    final v = normalizeUsername(value ?? '');
    if (v.isEmpty) return 'الرجاء إدخال اسم المستخدم';
    if (v.length < usernameMin) {
      return 'اسم المستخدم يجب ألا يقل عن $usernameMin أحرف';
    }
    if (v.length > usernameMax) {
      return 'اسم المستخدم يجب ألا يزيد عن $usernameMax حرفًا';
    }
    if (!_usernamePattern.hasMatch(v)) {
      return 'استخدم أحرفًا إنجليزية وأرقامًا و _ فقط، ويبدأ بحرف';
    }
    return null;
  }

  /// للتسجيل وتغيير كلمة المرور (يتحقق من الطول).
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'الرجاء إدخال كلمة المرور';
    if (v.trim().isEmpty) return 'كلمة المرور لا يمكن أن تكون مسافات فقط';
    if (v.length < passwordMin) {
      return 'كلمة المرور يجب ألا تقل عن $passwordMin أحرف';
    }
    if (v.length > passwordMax) return 'كلمة المرور طويلة جدًا';
    return null;
  }

  /// لتسجيل الدخول (يكفي ألا تكون فارغة).
  static String? loginPassword(String? value) {
    if ((value ?? '').isEmpty) return 'الرجاء إدخال كلمة المرور';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'الرجاء تأكيد كلمة المرور';
    if (value != original) return 'كلمتا المرور غير متطابقتين';
    return null;
  }

  static String? requiredText(String? value, String fieldName,
      {int max = 10000}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'الرجاء إدخال $fieldName';
    if (v.length > max) return '$fieldName طويل جدًا (الحد $max حرف)';
    return null;
  }
}
