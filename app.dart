import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/common.dart';
import 'screens/gate/auth_gate.dart';
import 'state/theme_controller.dart';

const _locale = Locale('ar');
const _delegates = <LocalizationsDelegate<dynamic>>[
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

class NajmApp extends StatelessWidget {
  const NajmApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      // العربية فقط => اتجاه RTL تلقائيًا في كل الشاشات.
      locale: _locale,
      supportedLocales: const [_locale],
      localizationsDelegates: _delegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: theme.mode,
      home: const AuthGate(),
    );
  }
}

/// يظهر فقط إذا كانت إعدادات Firebase ناقصة أو غير صحيحة.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({
    super.key,
    required this.themeController,
    required this.message,
  });

  final ThemeController themeController;
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [_locale],
      localizationsDelegates: _delegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeController.mode,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  const StarLogo(size: 84),
                  const SizedBox(height: 24),
                  Text(
                    'إعداد غير مكتمل',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
