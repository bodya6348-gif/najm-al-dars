import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'services/auth_service.dart';
import 'services/data_service.dart';
import 'state/session_controller.dart';
import 'state/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await initializeDateFormatting('ar');

  final prefs = await SharedPreferences.getInstance();
  final themeController = ThemeController(prefs);

  // إذا لم تُمرَّر إعدادات Firebase وقت البناء نعرض شاشة توضح ذلك بدل الانهيار.
  if (!AppConfig.isFirebaseConfigured) {
    runApp(ConfigErrorApp(
      themeController: themeController,
      message: 'لم يتم ربط التطبيق بمشروع Firebase.\n'
          'ابنِ التطبيق باستخدام:\n'
          '--dart-define-from-file=firebase_config.json\n'
          'راجع ملف README للتفاصيل.',
    ));
    return;
  }

  try {
    await Firebase.initializeApp(options: AppConfig.firebaseOptions);
  } catch (e) {
    runApp(ConfigErrorApp(
      themeController: themeController,
      message: 'تعذّر الاتصال بـ Firebase.\nتأكد من صحة الإعدادات.\n\n$e',
    ));
    return;
  }

  final authService = AuthService();
  final dataService = DataService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeController),
        Provider.value(value: authService),
        Provider.value(value: dataService),
        ChangeNotifierProvider(
          create: (_) =>
              SessionController(auth: authService, data: dataService),
        ),
      ],
      child: const NajmApp(),
    ),
  );
}
