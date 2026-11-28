import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/auth_scaffold.dart';
import '../../../core/widgets/common.dart';
import 'student_login_screen.dart';
import 'student_register_screen.dart';

/// شاشة اختيار الطالب: تسجيل الدخول أو إنشاء حساب.
class StudentChoiceScreen extends StatelessWidget {
  const StudentChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AuthScaffold(
      title: 'حساب طالب',
      subtitle: 'مرحبًا بك! كيف تريد المتابعة؟',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          GradientButton(
            label: 'تسجيل الدخول',
            icon: Icons.login_rounded,
            onPressed: () => Navigator.of(context)
                .push(smoothRoute(const StudentLoginScreen())),
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: 'إنشاء حساب جديد',
            icon: Icons.person_add_alt_1_rounded,
            gradient: AppColors.goldGradient,
            foreground: AppColors.navyDeep,
            onPressed: () => Navigator.of(context)
                .push(smoothRoute(const StudentRegisterScreen())),
          ),
          const SizedBox(height: 28),
          Text(
            'لكل طالب حسابه الخاص، وتُحفظ بياناته وتقدّمه في الدروس بأمان.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
