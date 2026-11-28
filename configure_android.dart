// يضبط ملفات Android بعد إنشائها بأمر `flutter create`.
// آمن للتشغيل أكثر من مرة.
//
// الاستخدام: dart run tool/configure_android.dart
import 'dart:io';

const appLabel = 'نجم الدرس';
const minSdk = 24; // مطلوب من Firebase (BoM 5.x)

void main() {
  _patchManifest();
  _patchGradle();
  stdout.writeln('✓ تم ضبط ملفات Android');
}

void _patchManifest() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  if (!file.existsSync()) {
    _fail('لم يتم العثور على ${file.path}. شغّل أولًا: '
        'flutter create . --platforms=android --org com.najmaldars --project-name najm_al_dars');
  }
  var xml = file.readAsStringSync();

  xml = xml.replaceAll(
    RegExp(r'android:label="[^"]*"'),
    'android:label="$appLabel"',
  );

  if (!xml.contains('android.permission.INTERNET')) {
    xml = xml.replaceFirst(
      '<application',
      '<uses-permission android:name="android.permission.INTERNET" />\n    <application',
    );
  }

  file.writeAsStringSync(xml);
}

void _patchGradle() {
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');

  if (kts.existsSync()) {
    var s = kts.readAsStringSync();
    s = s.replaceAll(
      RegExp(r'minSdk\s*=\s*flutter\.minSdkVersion'),
      'minSdk = maxOf($minSdk, flutter.minSdkVersion)',
    );
    kts.writeAsStringSync(s);
    if (!s.contains('minSdk = maxOf($minSdk')) {
      stderr.writeln('تحذير: لم أجد سطر minSdk في ${kts.path}، '
          'تأكد يدويًا أن minSdk لا يقل عن $minSdk');
    }
  } else if (groovy.existsSync()) {
    var s = groovy.readAsStringSync();
    s = s.replaceAll(
      RegExp(r'minSdkVersion\s+flutter\.minSdkVersion'),
      'minSdkVersion Math.max($minSdk, flutter.minSdkVersion)',
    );
    s = s.replaceAll(
      RegExp(r'minSdk\s*=\s*flutter\.minSdkVersion'),
      'minSdk = Math.max($minSdk, flutter.minSdkVersion)',
    );
    groovy.writeAsStringSync(s);
  } else {
    _fail('لم يتم العثور على ملف build.gradle الخاص بالتطبيق');
  }
}

Never _fail(String message) {
  stderr.writeln('✗ $message');
  exit(1);
}
