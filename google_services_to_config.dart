// يحوّل ملف google-services.json (الذي تنزّله من Firebase)
// إلى firebase_config.json الذي يستخدمه التطبيق وقت البناء.
//
// الاستخدام: dart run tool/google_services_to_config.dart [path/to/google-services.json]
import 'dart:convert';
import 'dart:io';

const packageName = 'com.najmaldars.najm_al_dars';

void main(List<String> args) {
  final input = File(args.isNotEmpty ? args.first : 'google-services.json');
  if (!input.existsSync()) {
    stderr.writeln('✗ لم يتم العثور على ${input.path}');
    stderr.writeln('  نزّله من Firebase Console > Project settings > Your apps > Android');
    exit(1);
  }

  final json = jsonDecode(input.readAsStringSync()) as Map<String, dynamic>;
  final project = json['project_info'] as Map<String, dynamic>;
  final clients = (json['client'] as List).cast<Map<String, dynamic>>();

  final client = clients.firstWhere(
    (c) =>
        (c['client_info']?['android_client_info']?['package_name']) ==
        packageName,
    orElse: () {
      stderr.writeln('تحذير: لم أجد تطبيقًا باسم الحزمة $packageName، '
          'سأستخدم أول تطبيق في الملف.');
      return clients.first;
    },
  );

  final apiKeys = (client['api_key'] as List).cast<Map<String, dynamic>>();

  final config = {
    'FIREBASE_API_KEY': apiKeys.first['current_key'],
    'FIREBASE_APP_ID': client['client_info']['mobilesdk_app_id'],
    'FIREBASE_MESSAGING_SENDER_ID': project['project_number'],
    'FIREBASE_PROJECT_ID': project['project_id'],
    'FIREBASE_STORAGE_BUCKET': project['storage_bucket'] ?? '',
  };

  File('firebase_config.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(config),
  );
  stdout.writeln('✓ تم إنشاء firebase_config.json للمشروع ${project['project_id']}');
}
