import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../state/session_controller.dart';
import '../owner/owner_shell.dart';
import '../student/student_shell.dart';
import '../welcome/welcome_screen.dart';

/// يقرر أي واجهة تظهر حسب حالة الجلسة (دخول تلقائي).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  SessionStatus? _previous;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();

    // عند انتهاء الجلسة (خروج أو سحب صلاحية) نغلق أي شاشة مفتوحة فوق الواجهة.
    final wasSignedIn = _previous == SessionStatus.student ||
        _previous == SessionStatus.owner;
    if (wasSignedIn && session.status == SessionStatus.signedOut) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      });
    }
    _previous = session.status;

    final Widget child;
    switch (session.status) {
      case SessionStatus.initializing:
        child = const _Splash(key: ValueKey('splash'));
      case SessionStatus.signedOut:
        child = const WelcomeScreen(key: ValueKey('welcome'));
      case SessionStatus.student:
        child = const StudentShell(key: ValueKey('student'));
      case SessionStatus.owner:
        child = const OwnerShell(key: ValueKey('owner'));
      case SessionStatus.error:
        child = Scaffold(
          key: const ValueKey('error'),
          body: ErrorView(
            message: session.errorMessage ?? 'حدث خطأ',
            onRetry: session.retry,
          ),
        );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: child,
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.heroGradient),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StarLogo(size: 110, useHero: false),
              SizedBox(height: 28),
              SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
